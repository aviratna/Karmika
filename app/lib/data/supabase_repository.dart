import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/location.dart';
import 'errors.dart';
import 'models.dart';
import 'repository.dart';
import 'settings.dart';

/// The real backend. Every change goes through a server function
/// (supabase/migrations/*_server_rules.sql) so the rules in the settings
/// table always apply; reads use the screen functions in *_app_reads.sql.
class SupabaseRepository implements Repository {
  SupabaseRepository(this._db);

  final SupabaseClient _db;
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

  static DateTime? _time(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();
  static double _num(dynamic v, [double fallback = 0]) => v == null ? fallback : (v as num).toDouble();

  // ---- setup lists ----

  @override
  Future<Settings> loadSettings() async {
    final cached = _settings;
    if (cached != null) return cached;
    final loaded = await _run(() async {
      final rows = await _db.from('settings').select('key, value');
      return Settings({for (final r in rows) r['key'] as String: r['value']});
    });
    return _settings = loaded;
  }

  @override
  Future<List<WorkType>> loadWorkTypes() => _run(() async {
        final rows = await _db.from('work_types').select().order('sort');
        return rows.map(WorkType.fromJson).toList();
      });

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

  /// Looks up the names of villages not seen yet.
  Future<void> _lookUpVillages(Iterable<String?> ids) async {
    final missing = ids.whereType<String>().where((id) => !_knownVillages.contains(id)).toSet().toList();
    if (missing.isEmpty) return;
    try {
      final rows = await _db.from('villages').select(_villageCols).inFilter('id', missing);
      _seen(rows.map(_village).toList());
    } catch (_) {
      // Names are a nicety; the screens still work without them.
    }
  }

  // ---- login and profile ----

  @override
  Future<void> sendOtp(String phone) => _run(() => _db.auth.signInWithOtp(phone: phone));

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
    return _run(() async {
      final r = await _db
          .from('profiles')
          .select('phone, name, village_id, village_other, e_shram_uan')
          .eq('id', id)
          .maybeSingle();
      if (r == null) return null;
      await _lookUpVillages([r['village_id'] as String?]);
      return UserProfile(
        phone: r['phone'] as String,
        name: r['name'] as String? ?? '',
        villageId: r['village_id'] as String?,
        villageOther: r['village_other'] as String?,
        eShramUan: r['e_shram_uan'] as String?,
      );
    });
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
    await _db.auth.signOut();
  }

  @override
  Future<void> logout() => _run(() => _db.auth.signOut());

  // ---- worker ----

  @override
  Future<List<JobOffer>> loadJobOffers() async {
    final rows = await _rows('jobs_near_me');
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
  Future<String> acceptJob(String jobId) async => (await _rpc('accept_job', {'p_job': jobId})) as String;

  @override
  Future<void> declineJob(String jobId) => _rpc('decline_job', {'p_job': jobId});

  @override
  Future<MyWork?> myWork() async {
    final rows = await _rows('worker_current_job');
    if (rows.isEmpty) return null;
    final r = rows.first;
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
      receiptId: r['receipt_id'] as String?,
      receiptAnswer: _answer(r['receipt_answer']),
      ratedFarmer: r['rated_farmer'] == true,
      workTitle: r['work_title'] as String?,
      description: r['description'] as String?,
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
  Future<String> startCodeSecretFor(String jobId) async =>
      (await _rpc('job_start_code_secret', {'p_job': jobId})) as String;

  @override
  Future<CheckInResult> checkIn(String jobId, {required String code, required GpsReading reading}) async {
    final r = (await _rpc('check_in', {
      'p_job': jobId,
      'p_code': code,
      'p_lat': reading.lat,
      'p_lng': reading.lng,
      'p_accuracy_m': reading.accuracyM,
      'p_mock': reading.mocked,
    })) as Map<String, dynamic>;
    return CheckInResult(r['result'] as String, triesLeft: (r['tries_left'] as num?)?.toInt());
  }

  // ---- farmer ----

  @override
  Future<String> postJob(JobRequest request, {GpsReading? reading}) async {
    final s = await loadSettings();
    final placeId = (await _rpc('my_farm_place', {'p_lat': reading?.lat, 'p_lng': reading?.lng})) as String;
    final hm = s.text('default_start_time').split(':');
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day).add(Duration(days: request.dayOffset));
    final starts = DateTime(day.year, day.month, day.day, int.parse(hm[0]), int.parse(hm[1]));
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
    final rows = await _rows('farmer_current_job');
    if (rows.isEmpty) return null;
    final r = rows.first;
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
      startCodeSecret: '', // fetched by startWork
      status: r['status'] as String,
      pinLat: _num(r['place_lat']),
      pinLng: _num(r['place_lng']),
      radiusM: (r['radius_m'] as num).toInt(),
      workTitle: r['work_title'] as String?,
      description: r['description'] as String?,
    );
  }

  @override
  Future<String> startWork(String jobId, {GpsReading? reading}) async => (await _rpc('start_work', {
        'p_job': jobId,
        'p_lat': reading?.lat,
        'p_lng': reading?.lng,
        'p_accuracy_m': reading?.accuracyM,
      })) as String;

  Future<List<Map<String, dynamic>>> _workers(String jobId) => _rows('job_workers', {'p_job': jobId});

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
          ))
      .toList();

  @override
  Future<void> acceptBid(String jobId, String workerId) async =>
      throw KmError(KmProblem.other, 'bidding is not switched on');

  @override
  Future<void> rejectBid(String jobId, String workerId) async =>
      throw KmError(KmProblem.other, 'bidding is not switched on');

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
        );
      })
      .toList();

  @override
  Future<void> markManual(String jobId, String workerId, bool present) =>
      _rpc('mark_attendance', {'p_job': jobId, 'p_worker': workerId, 'p_present': present});

  @override
  Future<void> confirmAttendance(String jobId) => _rpc('confirm_attendance', {'p_job': jobId});

  @override
  Future<void> finishWork(String jobId) => _rpc('finish_work', {'p_job': jobId});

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
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId}) => _run(() =>
      _db.from('complaints').insert({'user_id': _uid, 'job_id': jobId, 'category': category.name}));
}
