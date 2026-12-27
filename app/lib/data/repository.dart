import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/location.dart';
import 'models.dart';
import 'settings.dart';
import '../core/india_time.dart';

/// Everything the screens need from the server. [DemoRepository] answers
/// from sample files (web preview, tests); [SupabaseRepository] talks to the
/// real database, where the business rules run.
///
/// Methods throw [KmError] when the server refuses (blocked, job full, ...)
/// or the network is down.
abstract class Repository {
  // Setup lists
  Future<Settings> loadSettings();
  Future<List<WorkType>> loadWorkTypes();
  Future<List<Village>> loadVillages();

  /// Villages whose name (Marathi, Hindi or English) contains [query].
  Future<List<Village>> searchVillages(String query);

  /// Called with villages the repository looked up, so the app can show
  /// their names (the full list is too big to download).
  set onVillagesSeen(void Function(List<Village>)? f);

  // Login and profile
  Future<void> sendOtp(String phone);
  Future<bool> verifyOtp(String phone, String code);
  Future<UserProfile?> myProfile();
  Future<void> saveProfile(UserProfile profile);

  /// Keeps a record of what the person agreed to, and which wording.
  Future<void> recordConsent(String purpose, String textVersion);
  Future<void> deleteAccount();
  Future<void> logout();

  /// Phone alerts: this phone's token belongs to whoever is logged in.
  Future<void> savePushToken(String token);
  Future<void> forgetPushToken(String token);

  // Worker side
  /// Work near the worker, of their work types ([allTypes]: of every type).
  Future<List<JobOffer>> loadJobOffers({bool allTypes = false});
  Future<Set<String>> loadAlertWorkTypes();
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds);

  /// Returns the start-code secret so the phone can check codes offline.
  /// [count] above 1: a contractor takes that many places for their group.
  Future<String> acceptJob(String jobId, {int count = 1});
  Future<void> declineJob(String jobId);

  /// Ask a different rate (bid) on a job whose bids are open.
  Future<void> placeBid(String jobId, int amount);

  /// The worker's accepted job, or null. With [focusJobId] set, that job.
  Future<MyWork?> myWork();

  /// The job picked in a "My work" list; the work-day screens then show it
  /// instead of the next one. Null: the next one.
  String? focusJobId;

  /// Work the worker accepted (coming first, then the last 30 days).
  Future<List<MyJobItem>> myAcceptedJobs();

  /// Work the farmer asked for (coming first, then the last 30 days).
  Future<List<MyJobItem>> myPostedJobs();
  Future<void> reconfirm(String jobId);
  Future<String> startCodeSecretFor(String jobId);
  /// [people]: for a contractor, how many of the group came.
  Future<CheckInResult> checkIn(String jobId, {required String code, required GpsReading reading, int? people});

  // Farmer side
  Future<String> postJob(JobRequest request, {GpsReading? reading});

  /// The farmer's current job, or null. With [focusJobId] set, that job.
  Future<PostedJob?> myCurrentJob();

  /// Starts work at the farm; the GPS reading becomes the farm pin.
  Future<String> startWork(String jobId, {GpsReading? reading});
  Future<List<Responder>> responses(String jobId);
  Future<List<Dropout>> dropouts(String jobId);
  Future<void> acceptBid(String jobId, String workerId);
  Future<void> rejectBid(String jobId, String workerId);

  /// Screen 7: a new daily rate. Raised: workers see the job first.
  /// Lowered: accepted workers are asked again.
  Future<void> changeJobRate(String jobId, int rate);

  /// New start time ("HH:MM" India time) on the job's day [date].
  Future<void> changeJobTime(String jobId, DateTime date, String time);

  /// Screen 7: allow bids until the time [limit] ('1h', '3h', '6h',
  /// 'next_morning'), or stop them. Returns when bids close (India time).
  Future<DateTime?> setBidding(String jobId, {required bool allow, String? limit});
  Future<List<AttendanceRow>> attendance(String jobId);

  // Map (screen 8): centred on my village, never on live GPS.
  Future<({double lat, double lng})?> mapCenter();
  Future<List<MapJob>> mapJobs(int km, {String? workTypeId});
  Future<List<MapVillage>> mapWorkers(int km, {String? workTypeId});
  Future<List<MapVehicles>> mapVehicles(int km, {String? type});

  // Driver (screen 13).
  Future<DriverHome> driverHome();
  Future<void> saveVehicle(Vehicle v);
  Future<void> setDriverOnline(bool online);
  Future<void> answerRide(String rideId, {required bool accept});

  /// Tick (or untick) a stop. Returns the trip status: accepted, started or done.
  Future<String> tickStop(String rideId, int seq, {bool ticked = true});

  // Book a vehicle (screen 11).
  Future<List<RideDriver>> rideDrivers(String jobId, String type, String pickupVillageId);
  Future<void> bookRide(String jobId, RideDriver driver, String type, String pickupVillageId);
  Future<void> cancelRide(String rideId);

  /// The latest vehicle booking for a job, or null.
  Future<JobRide?> jobRide(String jobId);

  // Track the vehicle (screen 12).
  Future<RideTrack?> rideTrack(String jobId);
  Future<void> atPickup(String rideId);

  /// The driver's phone during a trip. False: not sharing (yet or any more).
  Future<bool> ridePosition(String rideId, double lat, double lng, int accuracyM);
  Future<void> markManual(String jobId, String workerId, bool present);
  Future<void> confirmAttendance(String jobId);
  Future<void> finishWork(String jobId);

  // Both
  Future<CancelResult> cancel(String jobId, Side side, String reason);
  Future<StrikeStatus> myStrikes();

  /// The worker's receipt for their current job, or null.
  Future<WorkReceipt?> myReceipt();
  Future<void> answerReceipt(String receiptId, ReceiptAnswer answer, {String? reason});
  Future<void> rate(String jobId, String toUserId, Face face, Set<String> tags);
  Future<List<Complaint>> myComplaints();
  /// [message]: the person's words (typed or spoken); [jobId]: the job it
  /// is about, if they chose to link it.
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId, String? message});

  // Working without internet (step 7). Check-in, start, attendance and
  // finish made with no signal are kept on the phone and sent later.

  /// How many actions are waiting to be sent.
  int get pendingCount;

  /// True while an action for this job is waiting to be sent.
  bool waitingToSend(String jobId);

  /// Tries to send the waiting actions; returns how many are still waiting.
  Future<int> sendPending();

  /// Called when the number of waiting actions changes.
  set onPendingChanged(void Function()? f);

  /// The server's answer when a check-in kept on the phone was refused
  /// once it was sent (for example too far, or sent too late), or null.
  String? refusedCheckIn(String jobId);
}

class CancelResult {
  CancelResult({required this.strikeGiven, this.blockedUntil});
  final bool strikeGiven;
  final DateTime? blockedUntil;
}

class DemoRepository implements Repository {
  final _files = <String, dynamic>{};

  @override
  String? focusJobId;

  bool _workerCancelled = false;

  @override
  Future<List<MyJobItem>> myAcceptedJobs() async {
    final w = await myWork();
    if (w == null) return [];
    return [
      MyJobItem(
          cancelledByMe: _workerCancelled,
          jobId: w.jobId,
          workTypeId: w.workTypeId,
          workTitle: w.workTitle,
          startsAt: w.startsAt,
          rate: w.rate,
          status: w.status,
          villageId: w.villageId,
          farmerName: w.farmerName),
    ];
  }

  /// More jobs for the lists (tests add old ones here).
  final extraPostedJobs = <MyJobItem>[];

  @override
  Future<List<MyJobItem>> myPostedJobs() async {
    final j = await myCurrentJob();
    if (j == null) return [...extraPostedJobs];
    return [
      MyJobItem(
          jobId: j.id,
          workTypeId: j.workTypeId,
          workTitle: j.workTitle,
          startsAt: j.startsAt,
          rate: j.rate,
          status: j.status,
          workersNeeded: j.workersNeeded,
          accepted: _responders.where((r) => r.status == ResponseStatus.accepted).length),
      ...extraPostedJobs,
    ];
  }

  // Sample data is on the phone: nothing ever waits to be sent.
  @override
  int get pendingCount => 0;
  @override
  bool waitingToSend(String jobId) => false;
  @override
  Future<int> sendPending() async => 0;
  @override
  set onPendingChanged(void Function()? f) {}
  @override
  String? refusedCheckIn(String jobId) => null;

  /// Sample files, read once per repository.
  Future<dynamic> _json(String name) async =>
      _files[name] ??= jsonDecode(await rootBundle.loadString('assets/demo/$name.json', cache: false));

  Settings? _settings;
  UserProfile? _profile;
  final _complaints = <Complaint>[];
  final _responders = <Responder>[];
  final _attendance = <AttendanceRow>[];
  WorkReceipt? _receipt;
  PostedJob? _job;
  static const _demoSecret = 'demo-job-secret';

  DateTime get _today => indiaToday();

  @override
  Future<Settings> loadSettings() async =>
      _settings ??= Settings(Map<String, dynamic>.from(await _json('settings') as Map));

  @override
  Future<List<WorkType>> loadWorkTypes() async {
    final list = (await _json('work_types') as List)
        .map((e) => WorkType.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.sort.compareTo(b.sort));
    return list;
  }

  @override
  Future<List<Village>> loadVillages() async => (await _json('villages') as List).map((e) {
        final r = e as Map<String, dynamic>;
        return Village(
          r['id'] as String,
          {'mr': r['name_mr'] as String, 'hi': r['name_hi'] as String, 'en': r['name_en'] as String},
          taluka: {'mr': (r['taluka_mr'] ?? '') as String, 'en': (r['taluka'] ?? '') as String},
          district: {'mr': (r['district_mr'] ?? '') as String, 'en': (r['district'] ?? '') as String},
        );
      }).toList();

  @override
  void Function(List<Village>)? onVillagesSeen;

  /// Same matching as the server's search_villages(): any part of a name,
  /// or the start of the taluka; names starting with the text first.
  @override
  Future<List<Village>> searchVillages(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    bool starts(Village v) => v.names.values.any((n) => n.toLowerCase().startsWith(q));
    final found = (await loadVillages())
        .where((v) =>
            v.names.values.any((n) => n.toLowerCase().contains(q)) ||
            v.taluka.values.any((n) => n.toLowerCase().startsWith(q)))
        .toList()
      ..sort((a, b) => (starts(b) ? 1 : 0) - (starts(a) ? 1 : 0));
    return found.take(30).toList();
  }

  // ---- login and profile (demo: any code is accepted) ----
  @override
  Future<void> sendOtp(String phone) async {}

  @override
  Future<bool> verifyOtp(String phone, String code) async {
    _profile ??= UserProfile(phone: phone);
    return true;
  }

  @override
  Future<UserProfile?> myProfile() async => _profile;

  @override
  Future<void> saveProfile(UserProfile profile) async => _profile = profile;

  @override
  Future<void> recordConsent(String purpose, String textVersion) async {}

  @override
  Future<void> deleteAccount() async => _profile = null;

  @override
  Future<void> logout() async => _profile = null;

  /// Tokens "registered" with the sample data (tests read this).
  final pushTokens = <String>{};
  @override
  Future<void> savePushToken(String token) async => pushTokens.add(token);
  @override
  Future<void> forgetPushToken(String token) async => pushTokens.remove(token);

  // ---- worker ----
  @override
  Future<List<JobOffer>> loadJobOffers({bool allTypes = false}) async {
    return (await _json('jobs') as List)
        .map((e) => JobOffer.fromDemoJson(e as Map<String, dynamic>, _today))
        .toList();
  }

  final _alertTypes = <String>{};

  @override
  Future<Set<String>> loadAlertWorkTypes() async => {..._alertTypes};

  @override
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds) async =>
      _alertTypes
        ..clear()
        ..addAll(workTypeIds);

  @override
  Future<String> acceptJob(String jobId, {int count = 1}) async {
    demoGroupSize = count;
    return _demoSecret;
  }

  /// Places the last demo accept took (a contractor's group).
  int demoGroupSize = 1;

  /// How many people the last demo check-in said came.
  int? demoPeopleCame;

  /// Demo farm pin, about 60 m from where [DemoLocator] says the phone is.
  static const demoPinLat = 20.39096;
  static const demoPinLng = 78.1310;

  @override
  Future<MyWork?> myWork() async {
    final j = (await loadJobOffers(allTypes: true)).first;
    return MyWork(
      jobId: j.id,
      workTypeId: j.workTypeId,
      startsAt: DateTime(j.date.year, j.date.month, j.date.day, j.startHour, j.startMinute),
      rate: j.rate,
      villageId: null,
      status: 'filled',
      farmerId: 'demo-farmer',
      farmerName: j.farmerName,
      farmerRating: j.farmerRating,
      farmerPhone: j.farmerPhone,
      pinLat: demoPinLat,
      pinLng: demoPinLng,
      radiusM: (await loadSettings()).integer('checkin_radius_m'),
      receiptId: 'demo-receipt',
      groupSize: demoGroupSize,
    );
  }

  @override
  Future<void> reconfirm(String jobId) async {}

  @override
  Future<void> declineJob(String jobId) async {}

  /// The last demo bid: job id -> asked rate.
  final demoBids = <String, int>{};

  @override
  Future<void> placeBid(String jobId, int amount) async => demoBids[jobId] = amount;

  @override
  Future<String> startCodeSecretFor(String jobId) async => _demoSecret;

  @override
  Future<CheckInResult> checkIn(String jobId, {required String code, required GpsReading reading, int? people}) async {
    demoPeopleCame = people;
    return CheckInResult('checked_in');
  }

  // ---- farmer ----
  @override
  Future<String> postJob(JobRequest request, {GpsReading? reading}) async {
    _job = PostedJob(
      id: 'demo-posted-job',
      workTypeId: request.workTypeId,
      workersNeeded: request.workersNeeded,
      date: _today.add(Duration(days: request.dayOffset)),
      startHour: 8,
      startMinute: 0,
      rate: request.rate,
      village: '[गाव]',
      startCodeSecret: _demoSecret,
      pinLat: demoPinLat,
      pinLng: demoPinLng,
      workTitle: request.workTitle,
      description: request.description,
    );
    _responders.clear();
    _attendance.clear();
    return _job!.id;
  }

  @override
  Future<String> startWork(String jobId, {GpsReading? reading}) async => _demoSecret;

  @override
  Future<PostedJob?> myCurrentJob() async => _job ??= PostedJob(
        id: 'demo-posted-job',
        workTypeId: 'cotton',
        workersNeeded: 5,
        date: _today.add(const Duration(days: 1)),
        startHour: 8,
        startMinute: 0,
        rate: 400,
        village: '[गाव]',
        startCodeSecret: _demoSecret,
        biddingAllowed: true,
        bidClosesAt: indiaNow().add(const Duration(hours: 1, minutes: 45)),
        pinLat: demoPinLat,
        pinLng: demoPinLng,
      );

  /// Workers who dropped out (tests add them here).
  final demoDropouts = <Dropout>[];
  @override
  Future<List<Dropout>> dropouts(String jobId) async => [...demoDropouts];

  @override
  Future<List<Responder>> responses(String jobId) async {
    if (_responders.isEmpty) {
      Responder r(String id, String n, double rating, double km, int jobs,
              ResponseStatus st, [int? bid]) =>
          Responder(
              workerId: id, name: n, rating: rating, distanceKm: km, jobsDone: jobs,
              phone: '+910000000000', status: st, bidAmount: bid,
              hasReceipt: st == ResponseStatus.accepted);
      _responders.addAll([
        r('w1', '1', 4.8, 1.5, 24, ResponseStatus.accepted),
        r('w2', '2', 4.5, 2, 11, ResponseStatus.accepted),
        r('w3', '3', 4.2, 3, 6, ResponseStatus.accepted),
        r('w4', '4', 4.9, 4, 30, ResponseStatus.bid, 450),
        r('w5', '5', 4.4, 5, 9, ResponseStatus.bid, 420),
      ]);
    }
    return List.of(_responders);
  }

  @override
  Future<void> acceptBid(String jobId, String workerId) async =>
      _responders.firstWhere((r) => r.workerId == workerId).status = ResponseStatus.accepted;

  @override
  Future<void> rejectBid(String jobId, String workerId) async =>
      _responders.removeWhere((r) => r.workerId == workerId);

  @override
  Future<void> changeJobRate(String jobId, int rate) async => (await myCurrentJob())!.rate = rate;

  @override
  Future<void> changeJobTime(String jobId, DateTime date, String time) async {
    final j = (await myCurrentJob())!;
    final hm = time.split(':');
    j.startHour = int.parse(hm[0]);
    j.startMinute = int.parse(hm[1]);
  }

  // ---- driver ----
  Vehicle? demoVehicle;
  bool _driverOnline = false;
  int _earned = 0;
  int _trips = 0;
  Trip? _trip;
  late final List<RideOffer> _offers = [
    RideOffer(
      rideId: 'demo-ride-1',
      workers: 6,
      fare: 300,
      distanceKm: 4,
      pickupAt: DateTime(indiaToday().year, indiaToday().month, indiaToday().day + 1, 7, 30),
      fromVillageId: 'v1',
      fromLabel: 'Bus stop',
      fromMeKm: 2,
    ),
  ];

  @override
  Future<DriverHome> driverHome() async => DriverHome(
        online: _driverOnline,
        vehicle: demoVehicle,
        offers: List.of(_offers),
        trip: _trip,
        earnedToday: _earned,
        tripsToday: _trips,
      );

  @override
  Future<void> saveVehicle(Vehicle v) async => demoVehicle = v;

  @override
  Future<void> setDriverOnline(bool online) async => _driverOnline = online;

  @override
  Future<void> answerRide(String rideId, {required bool accept}) async {
    final o = _offers.firstWhere((o) => o.rideId == rideId);
    _offers.remove(o);
    if (!accept) return;
    final at = o.pickupAt;
    _trip = Trip(
      rideId: o.rideId,
      status: 'accepted',
      fare: o.fare,
      pickupAt: at,
      bookerName: 'Ramesh Patil',
      bookerPhone: '+919800000001',
      stops: [
        TripStop(seq: 1, label: o.fromLabel, villageId: 'v1', workers: 4, isDrop: false, ticked: false,
            lat: demoPinLat, lng: demoPinLng, at: at),
        TripStop(seq: 2, label: 'Temple', villageId: 'v1', workers: 2, isDrop: false, ticked: false,
            lat: demoPinLat + 0.004, lng: demoPinLng, at: at.add(const Duration(minutes: 8))),
        TripStop(seq: 3, label: 'Farm', workers: 0, isDrop: true, ticked: false,
            lat: demoPinLat + 0.02, lng: demoPinLng + 0.01, at: at.add(const Duration(minutes: 20))),
      ],
    );
  }

  @override
  Future<String> tickStop(String rideId, int seq, {bool ticked = true}) async {
    final trip = _trip!;
    trip.stops.firstWhere((s) => s.seq == seq).ticked = ticked;
    if (trip.stops.every((s) => s.ticked)) {
      _earned += trip.fare;
      _trips++;
      _trip = null;
      return 'done';
    }
    return trip.status = trip.stops.any((s) => s.ticked) ? 'started' : 'accepted';
  }

  // ---- book a vehicle ----
  final demoRides = <String, JobRide>{};

  @override
  Future<List<RideDriver>> rideDrivers(String jobId, String type, String pickupVillageId) async => [
        RideDriver(driverId: 'demo-driver-1', name: 'Suresh', rating: 4.8, seats: 10,
            distanceKm: 2, minutesAway: 6, tripKm: 4, fare: type == 'auto' ? 150 : 300),
        RideDriver(driverId: 'demo-driver-2', name: 'Ganesh', rating: 4.5, seats: 10,
            distanceKm: 4.5, minutesAway: 12, tripKm: 4, fare: type == 'auto' ? 180 : 350),
      ];

  @override
  Future<void> bookRide(String jobId, RideDriver driver, String type, String pickupVillageId) async {
    final job = (await myCurrentJob())!;
    final starts = DateTime(job.date.year, job.date.month, job.date.day, job.startHour, job.startMinute);
    demoRides[jobId] = JobRide(
      rideId: 'demo-ride-$jobId',
      status: 'requested',
      pickupAt: starts.subtract(const Duration(minutes: 30)),
      pickupVillageId: pickupVillageId,
      seats: job.workersNeeded,
      fare: driver.fare,
      driverName: driver.name,
      driverRating: driver.rating,
      vehicleType: type,
      vehicleNumber: 'MH32AB1234',
    );
  }

  @override
  Future<void> cancelRide(String rideId) async =>
      demoRides.removeWhere((_, r) => r.rideId == rideId);

  @override
  Future<JobRide?> jobRide(String jobId) async => demoRides[jobId];

  final _waiting = <String>{};
  int demoPositionsSent = 0;

  @override
  Future<RideTrack?> rideTrack(String jobId) async {
    final r = demoRides[jobId];
    if (r == null || !r.confirmed) return null;
    return RideTrack(
      rideId: r.rideId,
      status: r.status,
      pickupAt: r.pickupAt,
      pickupLabel: r.pickupLabel,
      pickupVillageId: r.pickupVillageId,
      pickupLat: demoPinLat,
      pickupLng: demoPinLng,
      farmLat: demoPinLat + 0.02,
      farmLng: demoPinLng + 0.01,
      vehicleLat: demoPinLat - 0.012,
      vehicleLng: demoPinLng - 0.012,
      distanceKm: 2.1,
      minutes: 7,
      driverName: r.driverName,
      driverRating: r.driverRating,
      driverPhone: '+919800000003',
      vehicleType: r.vehicleType,
      vehicleNumber: r.vehicleNumber,
      vehicleSeats: 10,
      seats: r.seats,
      iAmWaiting: _waiting.contains(r.rideId),
    );
  }

  @override
  Future<void> atPickup(String rideId) async => _waiting.add(rideId);

  @override
  Future<bool> ridePosition(String rideId, double lat, double lng, int accuracyM) async {
    demoPositionsSent++;
    return true;
  }

  // ---- map ----
  @override
  Future<List<MapVehicles>> mapVehicles(int km, {String? type}) async => [
        if (type == null || type == 'pickup')
          MapVehicles(villageId: 'v1', type: 'pickup', vehicles: 2, lat: demoPinLat, lng: demoPinLng, distanceKm: 0),
        if (km >= 5 && (type == null || type == 'auto'))
          MapVehicles(villageId: 'v2', type: 'auto', vehicles: 1, lat: demoPinLat + 0.03, lng: demoPinLng, distanceKm: 3.3),
      ];

  @override
  Future<({double lat, double lng})?> mapCenter() async => (lat: demoPinLat, lng: demoPinLng);

  @override
  Future<List<MapJob>> mapJobs(int km, {String? workTypeId}) async {
    final offers = await loadJobOffers();
    return [
      for (final (i, j) in offers.indexed)
        if ((workTypeId == null || j.workTypeId == workTypeId) && j.distanceKm <= km)
          MapJob(
            jobId: j.id,
            workTypeId: j.workTypeId,
            workTitle: j.workTitle,
            rate: j.rate,
            startsAt: DateTime(j.date.year, j.date.month, j.date.day, j.startHour, j.startMinute),
            placesLeft: j.placesLeft,
            lat: demoPinLat + 0.01 * (i + 1),
            lng: demoPinLng - 0.008 * (i + 1),
            distanceKm: j.distanceKm,
          ),
    ];
  }

  @override
  Future<List<MapVillage>> mapWorkers(int km, {String? workTypeId}) async => [
        MapVillage(villageId: 'v1', workers: 6, lat: demoPinLat, lng: demoPinLng, distanceKm: 0),
        if (km >= 5) MapVillage(villageId: 'v2', workers: 3, lat: demoPinLat + 0.03, lng: demoPinLng, distanceKm: 3.3),
      ];

  @override
  Future<DateTime?> setBidding(String jobId, {required bool allow, String? limit}) async {
    final job = (await myCurrentJob())!;
    job.biddingAllowed = allow;
    job.bidClosesAt = !allow
        ? null
        : switch (limit) {
            '1h' => indiaNow().add(const Duration(hours: 1)),
            '3h' => indiaNow().add(const Duration(hours: 3)),
            '6h' => indiaNow().add(const Duration(hours: 6)),
            _ => DateTime(indiaToday().year, indiaToday().month, indiaToday().day + 1, 7),
          };
    if (!allow) _responders.removeWhere((r) => r.status == ResponseStatus.bid);
    return job.bidClosesAt;
  }

  @override
  Future<List<AttendanceRow>> attendance(String jobId) async {
    if (_attendance.isEmpty) {
      final d = _today;
      _attendance.addAll([
        AttendanceRow(workerId: 'w1', name: '1', method: AttendMethod.code,
            time: d.add(const Duration(hours: 7, minutes: 58))),
        AttendanceRow(workerId: 'w2', name: '2', method: AttendMethod.code,
            time: d.add(const Duration(hours: 8, minutes: 2))),
        AttendanceRow(workerId: 'w3', name: '3', method: AttendMethod.code,
            time: d.add(const Duration(hours: 7, minutes: 50))),
        AttendanceRow(workerId: 'w4', name: '4', method: AttendMethod.absent),
        AttendanceRow(workerId: 'w5', name: '5', method: AttendMethod.absent),
      ]);
    }
    return List.of(_attendance);
  }

  @override
  Future<void> markManual(String jobId, String workerId, bool present) async {
    final row = _attendance.firstWhere((r) => r.workerId == workerId);
    row.method = present ? AttendMethod.manual : AttendMethod.absent;
    row.time = present ? indiaNow() : null;
  }

  @override
  Future<void> confirmAttendance(String jobId) async {}

  @override
  Future<void> finishWork(String jobId) async {}

  // ---- both ----
  @override
  Future<CancelResult> cancel(String jobId, Side side, String reason) async {
    // Demo copy of the server rule: a worker cancelling less than
    // `free_cancel_hours` before the start gets a strike.
    final s = await loadSettings();
    final job = (await myCurrentJob())!;
    final hoursLeft = job.startsAt.difference(indiaNow()).inMinutes / 60;
    if (side == Side.worker) _workerCancelled = true;
    return CancelResult(
        strikeGiven: side == Side.worker && hoursLeft < s.integer('free_cancel_hours'));
  }

  @override
  Future<StrikeStatus> myStrikes() async => StrikeStatus(strikes: 2);

  @override
  Future<WorkReceipt?> myReceipt() async => _receipt ??= WorkReceipt(
        id: 'demo-receipt',
        jobId: 'demo-job-1',
        workerName: '1',
        workTypeId: 'cotton',
        startAt: _today.add(const Duration(hours: 7, minutes: 58)),
        endAt: _today.add(const Duration(hours: 17, minutes: 10)),
        amount: 400,
        place: '[गाव]',
      );

  @override
  Future<void> answerReceipt(String receiptId, ReceiptAnswer answer, {String? reason}) async =>
      _receipt?.answer = answer;

  @override
  Future<void> rate(String jobId, String toUserId, Face face, Set<String> tags) async {}

  @override
  Future<List<Complaint>> myComplaints() async {
    if (_complaints.isEmpty) {
      _complaints.add(Complaint(
          id: '1024',
          category: ComplaintCategory.pay,
          status: ComplaintStatus.checking,
          createdAt: indiaNow().subtract(const Duration(days: 2)),
          note: 'Team called the farmer'));
    }
    return List.of(_complaints);
  }

  @override
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId, String? message}) async {
    _complaints.insert(
        0,
        Complaint(
            id: '${1025 + _complaints.length}',
            category: category,
            status: ComplaintStatus.received,
            createdAt: indiaNow(),
            message: message ?? '',
            jobId: jobId));
  }
}
