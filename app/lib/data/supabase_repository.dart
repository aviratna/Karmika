import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../core/india_time.dart';
import '../core/location.dart';
import 'errors.dart';
import 'models.dart';
import 'offline_store.dart';
import 'repository.dart';
import 'settings.dart';

/// The real backend. Every change goes through a server function
/// (supabase/migrations/*_server_rules.sql) so the rules in the settings
/// table always apply; reads use the screen functions in *_app_reads.sql.
class SupabaseRepository implements Repository {
  SupabaseRepository(this._db, [OfflineStore? store]) : _store = store ?? OfflineStore();

  final SupabaseClient _db;

  /// Copies of today's work and actions waiting for a signal (step 7).
  final OfflineStore _store;
  Settings? _settings;
  final _knownVillages = <String>{};

  @override
  void Function(List<Village>)? onVillagesSeen;

  String? get _uid => _db.auth.currentUser?.id;

  // ---- helpers ----

  /// Runs a call and turns server refusals and network trouble into [KmError].
  Future<T> _run<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      throw KmError(KmError.fromCode(e.code, e.message), e.message);
    } on AuthException catch (e) {
      throw KmError(_looksOffline(e) ? KmProblem.network : KmProblem.notSignedIn, e.message);
    } on KmError {
      rethrow;
    } catch (e) {
      throw KmError(_looksOffline(e) ? KmProblem.network : KmProblem.other, e.toString());
    }
  }

  static bool _looksOffline(Object e) {
    final s = e.toString();
    return s.contains('SocketException') ||
        s.contains('Failed host lookup') ||
        s.contains('ClientException') ||
        s.contains('Connection') ||
        s.contains('Failed to fetch') ||
        s.contains('AuthRetryableFetchException');
  }

  Future<dynamic> _rpc(String fn, [Map<String, dynamic>? params]) =>
      _run(() => _db.rpc(fn, params: params));

  Future<List<Map<String, dynamic>>> _rows(String fn, [Map<String, dynamic>? params]) async =>
      ((await _rpc(fn, params)) as List).cast<Map<String, dynamic>>();

  /// Like [_rows], but keeps a copy on the phone under [key] and answers
  /// from that copy when there is no internet.
  Future<List<Map<String, dynamic>>> _rowsKept(String key, String fn, [Map<String, dynamic>? params]) async {
    try {
      final rows = await _rows(fn, params);
      await _store.write(key, rows);
      return rows;
    } on KmError catch (e) {
      final kept = _store.read(key);
      if (e.problem != KmProblem.network || kept == null) rethrow;
      return (kept as List).map((r) => (r as Map).cast<String, dynamic>()).toList();
    }
  }

  static bool _offline(KmError e) => e.problem == KmProblem.network;

  /// Server times are shown in India time, whatever the phone's zone.
  static DateTime? _time(dynamic v) => v == null ? null : toIndia(DateTime.parse(v as String));
  static double _num(dynamic v, [double fallback = 0]) => v == null ? fallback : (v as num).toDouble();

  // ---- setup lists ----

  @override
  Future<Settings> loadSettings() async {
    final cached = _settings;
    if (cached != null) return cached;
    List rows;
    try {
      rows = await _run(() => _db.from('settings').select('key, value'));
      await _store.write('settings', rows);
    } on KmError catch (e) {
      // No internet at start-up: the rules as they were last time.
      rows = (_offline(e) ? _store.read('settings') as List? : null) ?? (throw e);
    }
    return _settings = Settings({for (final r in rows) r['key'] as String: r['value']});
  }

  @override
  Future<List<WorkType>> loadWorkTypes() async {
    List rows;
    try {
      rows = await _run(() => _db.from('work_types').select().order('sort', ascending: true));
      await _store.write('work_types', rows);
    } on KmError catch (e) {
      rows = (_offline(e) ? _store.read('work_types') as List? : null) ?? (throw e);
    }
    return rows.map((r) => WorkType.fromJson((r as Map).cast<String, dynamic>())).toList();
  }

  static Village _village(Map<String, dynamic> r) => Village(
        r['id'] as String,
        {'mr': r['name_mr'] as String, 'hi': r['name_hi'] as String, 'en': r['name_en'] as String},
        taluka: {'mr': (r['taluka_mr'] ?? '') as String, 'en': (r['taluka'] ?? '') as String},
        district: {'mr': (r['district_mr'] ?? '') as String, 'en': (r['district'] ?? '') as String},
      );

  static const _villageCols = 'id, name_mr, name_hi, name_en, taluka, taluka_mr, district, district_mr';

  /// The full list has thousands of villages: start empty and look up
  /// names as jobs and profiles need them.
  @override
  Future<List<Village>> loadVillages() async => [];

  @override
  Future<List<Village>> searchVillages(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];
    final found = (await _rows('search_villages', {'p_q': q, 'p_limit': 30})).map(_village).toList();
    _seen(found);
    return found;
  }

  void _seen(List<Village> vs) {
    _knownVillages.addAll(vs.map((v) => v.id));
    if (vs.isNotEmpty) onVillagesSeen?.call(vs);
  }

  @visibleForTesting
  Future<void> lookUpVillagesForTest(Iterable<String?> ids) => _lookUpVillages(ids);

  /// Looks up the names of villages not seen yet.
  Future<void> _lookUpVillages(Iterable<String?> ids) async {
    final missing = ids.whereType<String>().where((id) => !_knownVillages.contains(id)).toSet().toList();
    if (missing.isEmpty) return;
    // Names found before are kept on the phone (cleared at log-out), so the
    // profile and jobs show the village name even without internet.
    final kept = ((_store.read('villages') as Map?) ?? const {}).cast<String, dynamic>();
    try {
      final rows = await _db.from('villages').select(_villageCols).inFilter('id', missing);
      await _store.write('villages', {...kept, for (final r in rows) r['id'] as String: r});
      _seen(rows.map(_village).toList());
    } catch (_) {
      // No internet: use the kept names; the screens work without them.
      _seen([
        for (final id in missing)
          if (kept[id] is Map) _village((kept[id] as Map).cast<String, dynamic>())
      ]);
    }
  }

  // ---- login and profile ----

  @override
  Future<void> sendOtp(String phone) async {
    try {
      await _db.auth.signInWithOtp(phone: phone);
    } on AuthException catch (e) {
      // No answer from the server at all: no internet. A server answer
      // (even an error such as 500) means the SMS itself could not go out.
      if (e.statusCode == null && _looksOffline(e)) throw KmError(KmProblem.network, e.message);
      final tooMany = e.statusCode == '429' || e.message.toLowerCase().contains('rate limit');
      // Any other refusal here means the SMS could not go out: until real
      // SMS is set up (step 8) only the test numbers in Supabase get in.
      throw KmError(tooMany ? KmProblem.tooManyCodes : KmProblem.smsNotReady, e.message);
    } catch (e) {
      throw KmError(_looksOffline(e) ? KmProblem.network : KmProblem.smsNotReady, e.toString());
    }
  }

  @override
  Future<bool> verifyOtp(String phone, String code) async {
    try {
      final r = await _db.auth.verifyOTP(type: OtpType.sms, phone: phone, token: code);
      return r.session != null;
    } on AuthException catch (e) {
      if (_looksOffline(e)) throw KmError(KmProblem.network, e.message);
      return false; // wrong or expired code
    }
  }

  @override
  Future<UserProfile?> myProfile() async {
    final id = _uid;
    if (id == null) return null;
    Map<String, dynamic>? r;
    try {
      r = await _run(() => _db
          .from('profiles')
          .select('phone, name, village_id, village_other, e_shram_uan')
          .eq('id', id)
          .maybeSingle());
      // Kept so the app opens without internet; the e-Shram number is not kept.
      await _store.write('profile', r == null ? null : {...r, 'e_shram_uan': null});
      // Only villages in use can be read: a village switched off or removed
      // reads as nothing.
      final vid = r?['village_id'] as String?;
      if (vid != null) {
        final v = await _run(() => _db.from('villages').select('id').eq('id', vid).maybeSingle());
        if (v == null) r = {...r!, 'village_id': null, 'village_gone': true};
      }
    } on KmError catch (e) {
      final kept = _store.read('profile');
      if (!_offline(e) || kept == null) rethrow;
      r = (kept as Map).cast<String, dynamic>();
    }
    {
      if (r == null) return null;
      await _lookUpVillages([r['village_id'] as String?]);
      return UserProfile(
        phone: r['phone'] as String,
        name: r['name'] as String? ?? '',
        villageId: r['village_id'] as String?,
        villageOther: r['village_other'] as String?,
        eShramUan: r['e_shram_uan'] as String?,
        villageGone: r['village_gone'] == true,
      );
    }
  }

  @override
  Future<void> saveProfile(UserProfile p) => _run(() => _db.from('profiles').update({
        'name': p.name.trim(),
        'village_id': p.villageId,
        'village_other': p.villageId == null ? (p.villageOther ?? '').trim() : null,
        'e_shram_uan': p.eShramUan,
      }).eq('id', _uid!));

  @override
  Future<void> recordConsent(String purpose, String textVersion) => _run(() =>
      _db.from('consents').insert({'user_id': _uid, 'purpose': purpose, 'text_version': textVersion}));

  @override
  Future<void> deleteAccount() async {
    await _rpc('delete_my_account');
    await _store.clear();
    await _db.auth.signOut();
  }

  @override
  @override
  Future<void> savePushToken(String token) => _rpc('save_push_token', {'p_token': token, 'p_platform': 'android'});

  @override
  Future<void> forgetPushToken(String token) => _rpc('forget_push_token', {'p_token': token});

  @override
  Future<void> logout() async {
    try {
      await _run(() => _db.auth.signOut());
    } finally {
      // Even with no signal: the next person on this phone sees nothing.
      await _store.clear();
      onPendingChanged?.call();
    }
  }

  // ---- worker ----

  @override
  Future<List<JobOffer>> loadJobOffers({bool allTypes = false}) async {
    final rows = await _rows('jobs_near_me', {'p_all_types': allTypes});
    await _lookUpVillages(rows.map((r) => r['village_id'] as String?));
    return rows.map((r) {
      final starts = _time(r['starts_at'])!;
      return JobOffer(
        id: r['job_id'] as String,
        workTypeId: r['work_type_id'] as String,
        workersNeeded: (r['workers_needed'] as num).toInt(),
        date: DateTime(starts.year, starts.month, starts.day),
        startHour: starts.hour,
        startMinute: starts.minute,
        rate: (r['rate'] as num).toInt(),
        village: r['village_id'] as String? ?? '',
        distanceKm: _num(r['distance_m']) / 1000,
        farmerName: r['employer_name'] as String? ?? '',
        farmerRating: _num(r['employer_rating']),
        farmerPhone: '', // given only after accepting
        workTitle: r['work_title'] as String?,
        description: r['description'] as String?,
        workersTaken: (r['workers_taken'] as num?)?.toInt() ?? 0,
        previousRate: (r['previous_rate'] as num?)?.toInt(),
        bidClosesAt: _time(r['bid_closes_at']),
        myBid: r['my_bid_status'] == 'bid' || r['my_bid_status'] == 'rejected'
            ? (r['my_bid'] as num?)?.toInt()
            : null,
        myBidRejected: r['my_bid_status'] == 'rejected',
      );
    }).toList();
  }

  @override
  Future<Set<String>> loadAlertWorkTypes() async {
    final id = _uid;
    if (id == null) return {};
    return _run(() async {
      final rows = await _db.from('worker_work_types').select('work_type_id').eq('user_id', id);
      return {for (final r in rows) r['work_type_id'] as String};
    });
  }

  @override
  Future<void> saveAlertWorkTypes(Set<String> ids) =>
      _rpc('set_alert_work_types', {'p_ids': ids.toList()});

  @override
  Future<String> acceptJob(String jobId, {int count = 1}) async {
    final secret = (await _rpc('accept_job', {'p_job': jobId, 'p_count': count})) as String;
    await _store.write('secret.$jobId', secret);
    return secret;
  }

  @override
  Future<void> declineJob(String jobId) => _rpc('decline_job', {'p_job': jobId});

  @override
  Future<MyWork?> myWork() async {
    final rows = await _rowsKept('my_work.${focusJobId ?? 'next'}', 'worker_current_job', {'p_job': focusJobId});
    if (rows.isEmpty) return null;
    final r = rows.first;
    final jobId = r['job_id'] as String;
    final waiting = _store.pendingFor('check_in', jobId);
    if (waiting != null) r['checked_in_at'] ??= waiting.at.toUtc().toIso8601String();
    await _keepSecret(jobId, r['status'] as String?);
    await _lookUpVillages([r['village_id'] as String?]);
    return MyWork(
      jobId: r['job_id'] as String,
      workTypeId: r['work_type_id'] as String,
      startsAt: _time(r['starts_at'])!,
      rate: (r['rate'] as num).toInt(),
      villageId: r['village_id'] as String?,
      status: r['status'] as String,
      farmerId: r['farmer_id'] as String,
      farmerName: r['farmer_name'] as String? ?? '',
      farmerRating: _num(r['farmer_rating']),
      farmerPhone: r['farmer_phone'] as String? ?? '',
      pinLat: _num(r['place_lat']),
      pinLng: _num(r['place_lng']),
      radiusM: (r['radius_m'] as num).toInt(),
      checkedInAt: _time(r['checked_in_at']),
      needsReconfirm: r['needs_reconfirm'] == true,
      reconfirmReason: r['reconfirm_reason'] as String?,
      receiptId: r['receipt_id'] as String?,
      receiptAnswer: _answer(r['receipt_answer']),
      ratedFarmer: r['rated_farmer'] == true,
      workTitle: r['work_title'] as String?,
      description: r['description'] as String?,
      groupSize: (r['group_size'] as num?)?.toInt() ?? 1,
    );
  }

  static ReceiptAnswer? _answer(dynamic v) => switch (v) {
        'correct' => ReceiptAnswer.correct,
        'wrong' => ReceiptAnswer.wrong,
        'auto' => ReceiptAnswer.auto,
        _ => null,
      };

  @override
  Future<void> reconfirm(String jobId) => _rpc('reconfirm_job', {'p_job': jobId});

  @override
  Future<String> startCodeSecretFor(String jobId) async {
    try {
      final secret = (await _rpc('job_start_code_secret', {'p_job': jobId})) as String;
      await _store.write('secret.$jobId', secret);
      return secret;
    } on KmError catch (e) {
      final kept = _store.read('secret.$jobId');
      if (!_offline(e) || kept == null) rethrow;
      return kept as String;
    }
  }

  /// Keeps the start-code secret of today's job, so both phones can make
  /// and check the code without internet.
  Future<void> _keepSecret(String jobId, String? status) async {
    if (status == 'finished' || status == 'cancelled' || _store.read('secret.$jobId') != null) return;
    try {
      await startCodeSecretFor(jobId);
    } on KmError {
      // Tried again next time.
    }
  }

  @override
  Future<CheckInResult> checkIn(String jobId, {required String code, required GpsReading reading, int? people}) async {
    final args = {
      'p_job': jobId,
      'p_code': code,
      'p_lat': reading.lat,
      'p_lng': reading.lng,
      'p_accuracy_m': reading.accuracyM,
      'p_mock': reading.mocked,
      'p_people': ?people,
    };
    await _store.setRefusedCheckIn(jobId, null);
    final sent = await _sendOrKeep('check_in', jobId, args);
    if (sent == null) return CheckInResult(CheckInResult.saved);
    final r = sent as Map<String, dynamic>;
    return CheckInResult(r['result'] as String, triesLeft: (r['tries_left'] as num?)?.toInt());
  }

  // ---- farmer ----

  @override
  Future<String> postJob(JobRequest request, {GpsReading? reading}) async {
    final s = await loadSettings();
    final placeId = (await _rpc('my_farm_place', {'p_lat': reading?.lat, 'p_lng': reading?.lng})) as String;
    final hm = (request.startTime ?? s.text('default_start_time')).split(':');
    final day = indiaToday().add(Duration(days: request.dayOffset));
    final starts = fromIndia(day.year, day.month, day.day, int.parse(hm[0]), int.parse(hm[1]));
    return (await _rpc('post_job', {
      'p_work_type_id': request.workTypeId,
      'p_workers_needed': request.workersNeeded,
      'p_starts_at': starts.toUtc().toIso8601String(),
      'p_rate': request.rate,
      'p_place_id': placeId,
      'p_work_title': request.workTitle,
      'p_description': request.description,
    })) as String;
  }

  @override
  Future<PostedJob?> myCurrentJob() async {
    final rows = await _rowsKept('my_job.${focusJobId ?? 'next'}', 'farmer_current_job', {'p_job': focusJobId});
    if (rows.isEmpty) return null;
    final r = rows.first;
    final jobId = r['job_id'] as String;
    if (_store.pendingFor('finish_work', jobId) != null) {
      r['status'] = 'finished';
    } else if (_store.pendingFor('start_work', jobId) != null) {
      r['status'] = 'started';
    }
    await _keepSecret(jobId, r['status'] as String?);
    await _lookUpVillages([r['village_id'] as String?]);
    final starts = _time(r['starts_at'])!;
    return PostedJob(
      id: r['job_id'] as String,
      workTypeId: r['work_type_id'] as String,
      workersNeeded: (r['workers_needed'] as num).toInt(),
      date: DateTime(starts.year, starts.month, starts.day),
      startHour: starts.hour,
      startMinute: starts.minute,
      rate: (r['rate'] as num).toInt(),
      village: r['village_id'] as String? ?? '',
      startCodeSecret: '', // from startWork / startCodeSecretFor
      status: r['status'] as String,
      pinLat: _num(r['place_lat']),
      pinLng: _num(r['place_lng']),
      radiusM: (r['radius_m'] as num).toInt(),
      workTitle: r['work_title'] as String?,
      description: r['description'] as String?,
      biddingAllowed: r['bidding_allowed'] == true,
      bidClosesAt: _time(r['bid_closes_at']),
    );
  }

  @override
  Future<String> startWork(String jobId, {GpsReading? reading}) async {
    final sent = await _sendOrKeep('start_work', jobId, {
      'p_job': jobId,
      'p_lat': reading?.lat,
      'p_lng': reading?.lng,
      'p_accuracy_m': reading?.accuracyM,
    }, needs: 'secret.$jobId');
    if (sent == null) return _store.read('secret.$jobId') as String;
    await _store.write('secret.$jobId', sent as String);
    return sent;
  }

  /// The job's workers, with attendance marks still waiting to be sent
  /// shown as already made.
  Future<List<Map<String, dynamic>>> _workers(String jobId) async {
    final rows = await _rowsKept('workers.$jobId', 'job_workers', {'p_job': jobId});
    for (final a in _store.pending.where((a) => a.fn == 'mark_attendance' && a.jobId == jobId)) {
      for (final r in rows.where((r) => r['worker_id'] == a.args['p_worker'])) {
        final present = a.args['p_present'] == true;
        r['method'] = 'manual';
        r['absent'] = !present;
        r['check_in_at'] = present ? (r['check_in_at'] ?? a.at.toUtc().toIso8601String()) : null;
      }
    }
    return rows;
  }

  @override
  Future<List<Responder>> responses(String jobId) async => (await _workers(jobId))
      .map((r) => Responder(
            workerId: r['worker_id'] as String,
            name: r['name'] as String? ?? '',
            rating: _num(r['rating']),
            distanceKm: _num(r['distance_m']) / 1000,
            jobsDone: (r['jobs_done'] as num?)?.toInt() ?? 0,
            phone: r['phone'] as String? ?? '',
            status: r['status'] == 'bid' ? ResponseStatus.bid : ResponseStatus.accepted,
            bidAmount: (r['bid_amount'] as num?)?.toInt(),
            rated: r['rated'] == true,
            hasReceipt: r['receipt_id'] != null,
            groupSize: (r['group_size'] as num?)?.toInt() ?? 1,
          ))
      .toList();

  @override
  Future<List<Dropout>> dropouts(String jobId) async => [
        for (final r in await _rows('job_dropouts', {'p_job': jobId}))
          Dropout(
            workerId: r['worker_id'] as String,
            name: r['name'] as String? ?? '',
            at: _time(r['cancelled_at'])!,
            reason: r['reason'] as String? ?? '',
            groupSize: (r['group_size'] as num?)?.toInt() ?? 1,
          ),
      ];

  @override
  Future<void> acceptBid(String jobId, String workerId) =>
      _rpc('accept_bid', {'p_job': jobId, 'p_worker': workerId});

  @override
  Future<void> rejectBid(String jobId, String workerId) =>
      _rpc('reject_bid', {'p_job': jobId, 'p_worker': workerId});

  // ---- driver ----
  @override
  Future<DriverHome> driverHome() async {
    final d = (await _rpc('driver_home') as Map).cast<String, dynamic>();
    final v = d['vehicle'] as Map?;
    final trip = d['trip'] as Map?;
    final offers = (d['offers'] as List? ?? const []).cast<Map>();
    final stops = (trip?['stops'] as List? ?? const []).cast<Map>();
    await _lookUpVillages([
      ...offers.map((o) => o['from_village'] as String?),
      ...stops.map((s) => s['village_id'] as String?),
    ]);
    return DriverHome(
      online: d['online'] == true,
      vehicle: v == null
          ? null
          : Vehicle(
              type: v['type'] as String,
              seats: (v['seats'] as num).toInt(),
              number: v['number'] as String,
              ratePerKm: (v['rate_per_km'] as num).toInt()),
      offers: [
        for (final o in offers)
          RideOffer(
            rideId: o['ride_id'] as String,
            workers: (o['workers'] as num).toInt(),
            fare: (o['fare'] as num).toInt(),
            distanceKm: _num(o['distance_m']) / 1000,
            pickupAt: _time(o['pickup_at'])!,
            fromLabel: o['from_label'] as String? ?? '',
            fromVillageId: o['from_village'] as String?,
            fromMeKm: o['from_me_m'] == null ? null : _num(o['from_me_m']) / 1000,
          ),
      ],
      trip: trip == null
          ? null
          : Trip(
              rideId: trip['ride_id'] as String,
              status: trip['status'] as String,
              fare: (trip['fare'] as num).toInt(),
              pickupAt: _time(trip['pickup_at'])!,
              bookerName: trip['booker_name'] as String? ?? '',
              bookerPhone: trip['booker_phone'] as String? ?? '',
              stops: [
                for (final s in stops)
                  TripStop(
                    seq: (s['seq'] as num).toInt(),
                    label: s['label'] as String? ?? '',
                    villageId: s['village_id'] as String?,
                    workers: (s['workers'] as num).toInt(),
                    isDrop: s['is_drop'] == true,
                    ticked: s['ticked'] == true,
                    lat: _num(s['lat']),
                    lng: _num(s['lng']),
                    at: _time(s['stop_at']),
                    waiting: (s['waiting'] as num? ?? 0).toInt(),
                  ),
              ],
            ),
      earnedToday: (d['earned_today'] as num? ?? 0).toInt(),
      tripsToday: (d['trips_today'] as num? ?? 0).toInt(),
    );
  }

  @override
  Future<void> saveVehicle(Vehicle v) => _rpc('save_vehicle',
      {'p_type': v.type, 'p_seats': v.seats, 'p_number': v.number, 'p_rate': v.ratePerKm});

  @override
  Future<void> setDriverOnline(bool online) => _rpc('set_driver_online', {'p_online': online});

  @override
  Future<void> answerRide(String rideId, {required bool accept}) =>
      _rpc('answer_ride', {'p_ride': rideId, 'p_accept': accept});

  @override
  Future<String> tickStop(String rideId, int seq, {bool ticked = true}) async =>
      await _rpc('tick_stop', {'p_ride': rideId, 'p_seq': seq, 'p_ticked': ticked}) as String;

  // ---- book a vehicle ----
  @override
  Future<List<RideDriver>> rideDrivers(String jobId, String type, String pickupVillageId) async {
    final rows = await _rows('ride_drivers', {'p_job': jobId, 'p_type': type, 'p_pickup_village': pickupVillageId});
    return [
      for (final r in rows)
        RideDriver(
          driverId: r['driver_id'] as String,
          name: r['name'] as String? ?? '',
          rating: r['rating'] == null ? null : _num(r['rating']),
          seats: (r['seats'] as num).toInt(),
          distanceKm: _num(r['distance_m']) / 1000,
          minutesAway: (r['minutes_away'] as num).toInt(),
          tripKm: _num(r['trip_m']) / 1000,
          fare: (r['fare'] as num).toInt(),
        ),
    ];
  }

  @override
  Future<void> bookRide(String jobId, RideDriver driver, String type, String pickupVillageId) =>
      _rpc('book_ride', {
        'p_job': jobId,
        'p_driver': driver.driverId,
        'p_type': type,
        'p_pickup_village': pickupVillageId,
      });

  @override
  Future<void> cancelRide(String rideId) => _rpc('cancel_ride', {'p_ride': rideId});

  @override
  Future<JobRide?> jobRide(String jobId) async {
    final rows = await _rows('job_ride', {'p_job': jobId});
    if (rows.isEmpty) return null;
    final r = rows.first;
    await _lookUpVillages([r['pickup_village'] as String?]);
    return JobRide(
      rideId: r['ride_id'] as String,
      status: r['status'] as String,
      pickupAt: _time(r['pickup_at'])!,
      pickupVillageId: r['pickup_village'] as String?,
      pickupLabel: r['pickup_label'] as String? ?? '',
      seats: (r['seats'] as num).toInt(),
      fare: (r['fare'] as num?)?.toInt(),
      driverName: r['driver_name'] as String? ?? '',
      driverRating: r['driver_rating'] == null ? null : _num(r['driver_rating']),
      driverPhone: r['driver_phone'] as String?,
      vehicleType: r['vehicle_type'] as String,
      vehicleNumber: r['vehicle_number'] as String,
    );
  }

  // ---- track the vehicle ----
  @override
  Future<RideTrack?> rideTrack(String jobId) async {
    final d = await _rpc('ride_track', {'p_job': jobId});
    if (d == null) return null;
    final m = (d as Map).cast<String, dynamic>();
    await _lookUpVillages([m['pickup_village'] as String?]);
    return RideTrack(
      rideId: m['ride_id'] as String,
      status: m['status'] as String,
      pickupAt: _time(m['pickup_at'])!,
      pickupLabel: m['pickup_label'] as String? ?? '',
      pickupVillageId: m['pickup_village'] as String?,
      pickedUp: m['picked_up'] == true,
      pickupLat: _num(m['pickup_lat']),
      pickupLng: _num(m['pickup_lng']),
      farmLat: _num(m['farm_lat']),
      farmLng: _num(m['farm_lng']),
      vehicleLat: m['vehicle_lat'] == null ? null : _num(m['vehicle_lat']),
      vehicleLng: m['vehicle_lng'] == null ? null : _num(m['vehicle_lng']),
      distanceKm: m['distance_m'] == null ? null : _num(m['distance_m']) / 1000,
      minutes: (m['minutes'] as num?)?.toInt(),
      driverName: m['driver_name'] as String? ?? '',
      driverRating: m['driver_rating'] == null ? null : _num(m['driver_rating']),
      driverPhone: m['driver_phone'] as String? ?? '',
      vehicleType: m['vehicle_type'] as String,
      vehicleNumber: m['vehicle_number'] as String,
      vehicleSeats: (m['vehicle_seats'] as num).toInt(),
      seats: (m['seats'] as num).toInt(),
      iAmWaiting: m['i_am_waiting'] == true,
    );
  }

  @override
  Future<void> atPickup(String rideId) => _rpc('at_pickup', {'p_ride': rideId});

  @override
  Future<bool> ridePosition(String rideId, double lat, double lng, int accuracyM) async =>
      await _rpc('ride_position', {'p_ride': rideId, 'p_lat': lat, 'p_lng': lng, 'p_accuracy_m': accuracyM}) == true;

  // ---- map ----
  @override
  Future<List<MapVehicles>> mapVehicles(int km, {String? type}) async {
    final rows = await _rows('map_vehicles', {'p_km': km, 'p_type': type});
    await _lookUpVillages(rows.map((r) => r['village_id'] as String?));
    return [
      for (final r in rows)
        MapVehicles(
          villageId: r['village_id'] as String,
          type: r['vehicle_type'] as String,
          vehicles: (r['vehicles'] as num).toInt(),
          lat: _num(r['lat']),
          lng: _num(r['lng']),
          distanceKm: _num(r['distance_m']) / 1000,
        ),
    ];
  }

  @override
  Future<({double lat, double lng})?> mapCenter() async {
    final rows = await _rows('map_center');
    if (rows.isEmpty) return null;
    return (lat: _num(rows.first['lat']), lng: _num(rows.first['lng']));
  }

  @override
  Future<List<MapJob>> mapJobs(int km, {String? workTypeId}) async {
    final rows = await _rows('map_jobs', {'p_km': km, 'p_work_type': workTypeId});
    return rows
        .map((r) => MapJob(
              jobId: r['job_id'] as String,
              workTypeId: r['work_type_id'] as String,
              workTitle: r['work_title'] as String?,
              rate: (r['rate'] as num).toInt(),
              startsAt: _time(r['starts_at'])!,
              placesLeft: (r['places_left'] as num).toInt(),
              lat: _num(r['lat']),
              lng: _num(r['lng']),
              distanceKm: _num(r['distance_m']) / 1000,
            ))
        .toList();
  }

  @override
  Future<List<MapVillage>> mapWorkers(int km, {String? workTypeId}) async {
    final rows = await _rows('map_workers', {'p_km': km, 'p_work_type': workTypeId});
    await _lookUpVillages(rows.map((r) => r['village_id'] as String?));
    return rows
        .map((r) => MapVillage(
              villageId: r['village_id'] as String,
              workers: (r['workers'] as num).toInt(),
              lat: _num(r['lat']),
              lng: _num(r['lng']),
              distanceKm: _num(r['distance_m']) / 1000,
            ))
        .toList();
  }

  @override
  Future<void> changeJobTime(String jobId, DateTime date, String time) {
    final hm = time.split(':');
    final starts = fromIndia(date.year, date.month, date.day, int.parse(hm[0]), int.parse(hm[1]));
    return _rpc('change_job_time', {'p_job': jobId, 'p_starts': starts.toUtc().toIso8601String()});
  }

  @override
  Future<void> changeJobRate(String jobId, int rate) =>
      _rpc('change_job_rate', {'p_job': jobId, 'p_rate': rate});

  @override
  Future<DateTime?> setBidding(String jobId, {required bool allow, String? limit}) async =>
      _time(await _rpc('set_job_bidding', {'p_job': jobId, 'p_allow': allow, 'p_limit': limit}));

  @override
  Future<void> placeBid(String jobId, int amount) =>
      _rpc('place_bid', {'p_job': jobId, 'p_amount': amount});

  @override
  Future<List<AttendanceRow>> attendance(String jobId) async => (await _workers(jobId))
      .where((r) => r['status'] == 'accepted')
      .map((r) {
        final at = _time(r['check_in_at']);
        final absent = r['absent'] == true || at == null;
        return AttendanceRow(
          workerId: r['worker_id'] as String,
          name: r['name'] as String? ?? '',
          method: absent
              ? AttendMethod.absent
              : r['method'] == 'code'
                  ? AttendMethod.code
                  : AttendMethod.manual,
          time: absent ? null : at,
          groupSize: (r['group_size'] as num?)?.toInt() ?? 1,
          people: (r['people'] as num?)?.toInt() ?? 0,
        );
      })
      .toList();

  @override
  Future<void> markManual(String jobId, String workerId, bool present) =>
      _sendOrKeep('mark_attendance', jobId, {'p_job': jobId, 'p_worker': workerId, 'p_present': present});

  @override
  Future<void> confirmAttendance(String jobId) =>
      _sendOrKeep('confirm_attendance', jobId, {'p_job': jobId}, withTime: false);

  @override
  Future<void> finishWork(String jobId) => _sendOrKeep('finish_work', jobId, {'p_job': jobId});

  // ---- "My work" lists ----

  @override
  String? focusJobId;

  @override
  Future<List<MyJobItem>> myAcceptedJobs() async {
    final rows = await _rowsKept('accepted_list', 'worker_my_jobs');
    await _lookUpVillages(rows.map((r) => r['village_id'] as String?));
    return rows
        .map((r) => MyJobItem(
              jobId: r['job_id'] as String,
              workTypeId: r['work_type_id'] as String,
              workTitle: r['work_title'] as String?,
              startsAt: _time(r['starts_at'])!,
              rate: (r['rate'] as num).toInt(),
              status: r['status'] as String,
              villageId: r['village_id'] as String?,
              farmerName: r['farmer_name'] as String? ?? '',
              checkedIn: r['checked_in'] == true || _store.pendingFor('check_in', r['job_id'] as String) != null,
              receiptAnswer: _answer(r['receipt_answer']),
              groupSize: (r['group_size'] as num?)?.toInt() ?? 1,
              cancelledByMe: r['cancelled_by_me'] == true,
            ))
        .toList();
  }

  @override
  Future<List<MyJobItem>> myPostedJobs() async {
    final rows = await _rowsKept('posted_list', 'farmer_my_jobs');
    await _lookUpVillages(rows.map((r) => r['village_id'] as String?));
    return rows
        .map((r) => MyJobItem(
              jobId: r['job_id'] as String,
              workTypeId: r['work_type_id'] as String,
              workTitle: r['work_title'] as String?,
              startsAt: _time(r['starts_at'])!,
              rate: (r['rate'] as num).toInt(),
              status: r['status'] as String,
              villageId: r['village_id'] as String?,
              workersNeeded: (r['workers_needed'] as num).toInt(),
              accepted: (r['accepted'] as num).toInt(),
            ))
        .toList();
  }

  // ---- working without internet ----

  void Function()? _onPendingChanged;

  @override
  set onPendingChanged(void Function()? f) => _onPendingChanged = f;
  void Function()? get onPendingChanged => _onPendingChanged;

  @override
  int get pendingCount => _store.pending.length;

  @override
  bool waitingToSend(String jobId) => _store.pending.any((a) => a.jobId == jobId);

  @override
  String? refusedCheckIn(String jobId) => _store.refusedCheckIn(jobId);

  /// Sends a work-day action now, or keeps it on the phone when there is no
  /// internet (then returns null). Older waiting actions go first, so the
  /// server sees them in the order they were made. [needs]: a kept copy
  /// without which the action cannot be done offline.
  Future<dynamic> _sendOrKeep(String fn, String jobId, Map<String, dynamic> args,
      {bool withTime = true, String? needs}) async {
    final at = DateTime.now();
    if (await sendPending() == 0) {
      try {
        return await _rpc(fn, args);
      } on KmError catch (e) {
        if (!_offline(e)) rethrow;
      }
    }
    if (needs != null && _store.read(needs) == null) throw KmError(KmProblem.network, 'nothing kept for $fn');
    await _store.add(PendingAction(
      fn: fn,
      jobId: jobId,
      at: at,
      args: {...args, if (withTime) 'p_device_time': at.toUtc().toIso8601String()},
    ));
    _onPendingChanged?.call();
    return null;
  }

  bool _sending = false;

  @override
  Future<int> sendPending() async {
    if (_sending || _store.pending.isEmpty) return pendingCount;
    _sending = true;
    try {
      while (true) {
        final waiting = _store.pending;
        if (waiting.isEmpty) break;
        final a = waiting.first;
        try {
          final r = await _rpc(a.fn, a.args);
          if (a.fn == 'check_in') {
            final result = (r as Map)['result'] as String;
            if (!CheckInResult(result).ok) await _store.setRefusedCheckIn(a.jobId, result);
          }
        } on KmError catch (e) {
          // No signal yet, or the login needs renewing: keep it for later.
          if (_offline(e) || e.problem == KmProblem.notSignedIn) break;
          // Refused for good (for example the job was cancelled meanwhile).
          if (a.fn == 'check_in') await _store.setRefusedCheckIn(a.jobId, 'other');
        }
        await _store.removeFirst();
        _onPendingChanged?.call();
      }
    } finally {
      _sending = false;
    }
    return pendingCount;
  }

  // ---- both ----

  @override
  Future<CancelResult> cancel(String jobId, Side side, String reason) async {
    final r = (await _rpc(side == Side.worker ? 'cancel_my_place' : 'cancel_job',
        {'p_job': jobId, 'p_reason': reason})) as Map<String, dynamic>;
    return CancelResult(strikeGiven: r['strike_given'] == true, blockedUntil: _time(r['blocked_until']));
  }

  @override
  Future<StrikeStatus> myStrikes() => _run(() async {
        final r = await _db.from('profiles').select('strikes, blocked_until').eq('id', _uid!).single();
        return StrikeStatus(strikes: (r['strikes'] as num).toInt(), blockedUntil: _time(r['blocked_until']));
      });

  @override
  Future<WorkReceipt?> myReceipt() async {
    final work = await myWork();
    if (work?.receiptId == null) return null;
    return _run(() async {
      final r = await _db.from('receipts').select().eq('id', work!.receiptId!).single();
      final me = await myProfile();
      return WorkReceipt(
        id: r['id'] as String,
        jobId: r['job_id'] as String,
        workerName: me?.name ?? '',
        workTypeId: work.workTypeId,
        startAt: _time(r['start_at'])!,
        endAt: _time(r['end_at'])!,
        amount: (r['amount'] as num).toInt(),
        place: work.villageId ?? '',
        answer: _answer(r['worker_response']) ?? ReceiptAnswer.pending,
        workTitle: work.workTitle,
      );
    });
  }

  @override
  Future<void> answerReceipt(String receiptId, ReceiptAnswer answer, {String? reason}) => _rpc('answer_receipt',
      {'p_receipt': receiptId, 'p_correct': answer == ReceiptAnswer.correct, 'p_reason': reason});

  @override
  Future<void> rate(String jobId, String toUserId, Face face, Set<String> tags) =>
      _rpc('rate', {'p_job': jobId, 'p_to': toUserId, 'p_face': face.name, 'p_tags': tags.toList()});

  @override
  Future<List<Complaint>> myComplaints() async {
    final id = _uid;
    if (id == null) return [];
    return _run(() async {
      final rows = await _db
          .from('complaints')
          .select('number, category, status, created_at')
          .eq('user_id', id)
          .order('created_at', ascending: false)
          .limit(10);
      return rows
          .map((r) => Complaint(
                id: '${r['number']}',
                category: ComplaintCategory.values.byName(r['category'] as String),
                status: ComplaintStatus.values.byName(r['status'] as String),
                createdAt: _time(r['created_at'])!,
              ))
          .toList();
    });
  }

  @override
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId, String? message}) => _run(() =>
      _db.from('complaints').insert({
        'user_id': _uid,
        'job_id': jobId,
        'category': category.name,
        if ((message ?? '').trim().isNotEmpty) 'message': message!.trim(),
      }));
}
