import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';
import 'settings.dart';

/// Everything the screens need from the server. For now [DemoRepository]
/// answers from sample files and keeps changes in memory; the backend step
/// adds a Supabase version where the business rules run on the server.
abstract class Repository {
  // Setup lists
  Future<Settings> loadSettings();
  Future<List<WorkType>> loadWorkTypes();
  Future<List<Village>> loadVillages();

  // Login and profile
  Future<void> sendOtp(String phone);
  Future<bool> verifyOtp(String phone, String code);
  Future<UserProfile?> myProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> deleteAccount();
  Future<void> logout();

  // Worker side
  Future<List<JobOffer>> loadJobOffers();
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds);
  Future<void> acceptJob(String jobId);
  Future<void> declineJob(String jobId);
  Future<String> startCodeSecretFor(String jobId);
  Future<void> checkIn(String jobId, {required String code, required FarmFix fix});

  // Farmer side
  Future<String> postJob(JobRequest request);
  Future<PostedJob> myCurrentJob();
  Future<List<Responder>> responses(String jobId);
  Future<void> acceptBid(String jobId, String workerId);
  Future<void> rejectBid(String jobId, String workerId);
  Future<List<AttendanceRow>> attendance(String jobId);
  Future<void> markManual(String jobId, String workerId, bool present);
  Future<void> confirmAttendance(String jobId);
  Future<void> finishWork(String jobId);

  // Both
  Future<FarmFix> farmFix(String jobId);
  Future<CancelResult> cancel(String jobId, Side side, String reason);
  Future<StrikeStatus> myStrikes();
  Future<WorkReceipt> receipt(String jobId);
  Future<void> answerReceipt(String receiptId, ReceiptAnswer answer, {String? reason});
  Future<void> rate(String jobId, Side from, Face face, Set<String> tags);
  Future<List<Complaint>> myComplaints();
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId});
}

class CancelResult {
  CancelResult({required this.strikeGiven});
  final bool strikeGiven;
}

class DemoRepository implements Repository {
  Future<dynamic> _json(String name) async =>
      jsonDecode(await rootBundle.loadString('assets/demo/$name.json'));

  Settings? _settings;
  UserProfile? _profile;
  final _complaints = <Complaint>[];
  final _responders = <Responder>[];
  final _attendance = <AttendanceRow>[];
  WorkReceipt? _receipt;
  PostedJob? _job;
  static const _demoSecret = 'demo-job-secret';

  DateTime get _today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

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
  Future<List<Village>> loadVillages() async => (await _json('villages') as List)
      .map((e) => Village(e['id'] as String, e['name'] as String))
      .toList();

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
  Future<void> deleteAccount() async => _profile = null;

  @override
  Future<void> logout() async => _profile = null;

  // ---- worker ----
  @override
  Future<List<JobOffer>> loadJobOffers() async {
    return (await _json('jobs') as List)
        .map((e) => JobOffer.fromDemoJson(e as Map<String, dynamic>, _today))
        .toList();
  }

  @override
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds) async {}

  @override
  Future<void> acceptJob(String jobId) async {}

  @override
  Future<void> declineJob(String jobId) async {}

  @override
  Future<String> startCodeSecretFor(String jobId) async => _demoSecret;

  @override
  Future<void> checkIn(String jobId, {required String code, required FarmFix fix}) async {}

  // ---- farmer ----
  @override
  Future<String> postJob(JobRequest request) async {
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
    );
    _responders.clear();
    _attendance.clear();
    return _job!.id;
  }

  @override
  Future<PostedJob> myCurrentJob() async => _job ??= PostedJob(
        id: 'demo-posted-job',
        workTypeId: 'cotton',
        workersNeeded: 5,
        date: _today.add(const Duration(days: 1)),
        startHour: 8,
        startMinute: 0,
        rate: 400,
        village: '[गाव]',
        startCodeSecret: _demoSecret,
        bidClosesAt: DateTime.now().add(const Duration(hours: 1, minutes: 45)),
      );

  @override
  Future<List<Responder>> responses(String jobId) async {
    if (_responders.isEmpty) {
      Responder r(String id, String n, double rating, double km, int jobs,
              ResponseStatus st, [int? bid]) =>
          Responder(
              workerId: id, name: n, rating: rating, distanceKm: km, jobsDone: jobs,
              phone: '+910000000000', status: st, bidAmount: bid);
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
    row.time = present ? DateTime.now() : null;
  }

  @override
  Future<void> confirmAttendance(String jobId) async {}

  @override
  Future<void> finishWork(String jobId) async {}

  // ---- both ----
  @override
  Future<FarmFix> farmFix(String jobId) async => FarmFix(distanceM: 60, mocked: false);

  @override
  Future<CancelResult> cancel(String jobId, Side side, String reason) async {
    // Demo copy of the server rule: a worker cancelling less than
    // `free_cancel_hours` before the start gets a strike.
    final s = await loadSettings();
    final job = await myCurrentJob();
    final hoursLeft = job.startsAt.difference(DateTime.now()).inMinutes / 60;
    return CancelResult(
        strikeGiven: side == Side.worker && hoursLeft < s.integer('free_cancel_hours'));
  }

  @override
  Future<StrikeStatus> myStrikes() async => StrikeStatus(strikes: 2);

  @override
  Future<WorkReceipt> receipt(String jobId) async => _receipt ??= WorkReceipt(
        id: 'demo-receipt',
        jobId: jobId,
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
  Future<void> rate(String jobId, Side from, Face face, Set<String> tags) async {}

  @override
  Future<List<Complaint>> myComplaints() async {
    if (_complaints.isEmpty) {
      _complaints.add(Complaint(
          id: '1024',
          category: ComplaintCategory.pay,
          status: ComplaintStatus.checking,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          note: 'Team called the farmer'));
    }
    return List.of(_complaints);
  }

  @override
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId}) async {
    _complaints.insert(
        0,
        Complaint(
            id: '${1025 + _complaints.length}',
            category: category,
            status: ComplaintStatus.received,
            createdAt: DateTime.now()));
  }
}
