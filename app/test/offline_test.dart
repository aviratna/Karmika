// Step 7: work-day actions without internet are kept on the phone and
// sent later, in order, with the time they were made.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaam_mitra/core/location.dart';
import 'package:kaam_mitra/data/errors.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/offline_store.dart';
import 'package:kaam_mitra/data/supabase_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

/// A pretend server: answers server functions, or acts as if there is no
/// signal. Records what reached it.
class FakeServer {
  bool online = true;
  final calls = <(String, Map<String, dynamic>)>[];
  final answers = <String, Object?>{};

  late final client = MockClient((req) async {
    if (!online) throw http.ClientException('Failed host lookup: no signal');
    final fn = req.url.pathSegments.last;
    final decoded = req.body.isEmpty ? null : jsonDecode(req.body);
    final body = decoded is Map ? decoded.cast<String, dynamic>() : <String, dynamic>{};
    calls.add((fn, body));
    return http.Response(jsonEncode(answers[fn]), 200,
        request: req, headers: {'content-type': 'application/json'});
  });
}

final _gps = GpsReading(lat: 20.391, lng: 78.131, accuracyM: 10, mocked: false);

Map<String, dynamic> _workRow({String status = 'started', String? checkedIn}) => {
      'job_id': 'job1',
      'work_type_id': 'cotton',
      'starts_at': DateTime.now().toUtc().toIso8601String(),
      'rate': 400,
      'village_id': null,
      'status': status,
      'farmer_id': 'f1',
      'farmer_name': 'F',
      'farmer_rating': 4.5,
      'farmer_phone': '9800000000',
      'place_lat': 20.391,
      'place_lng': 78.131,
      'radius_m': 200,
      'checked_in_at': checkedIn,
    };

void main() {
  late FakeServer server;
  late OfflineStore store;
  late SupabaseRepository repo;
  var changes = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = OfflineStore(await SharedPreferences.getInstance());
    server = FakeServer();
    repo = SupabaseRepository(
        SupabaseClient('https://example.supabase.co', 'test-key', httpClient: server.client), store);
    changes = 0;
    repo.onPendingChanged = () => changes++;
  });

  test('a check-in with no signal is kept, then sent with the phone time', () async {
    server.answers['worker_current_job'] = [_workRow()];
    server.answers['job_start_code_secret'] = 'secret-1';
    expect((await repo.myWork())!.checkedInAt, isNull); // online: copy kept
    expect(store.read('secret.job1'), 'secret-1');

    server.online = false;
    final before = DateTime.now();
    final r = await repo.checkIn('job1', code: '1234', reading: _gps);
    expect(r.savedOnPhone, isTrue);
    expect(r.ok, isTrue);
    expect(repo.pendingCount, 1);
    expect(repo.waitingToSend('job1'), isTrue);
    expect(changes, 1);

    // Still offline: today's work comes from the copy and shows the check-in.
    final work = await repo.myWork();
    expect(work!.jobId, 'job1');
    expect(work.checkedInAt, isNotNull);
    expect(await repo.startCodeSecretFor('job1'), 'secret-1');

    // Signal back: sent once, with the time it was made.
    server.online = true;
    server.answers['check_in'] = {'ok': true, 'result': 'checked_in'};
    expect(await repo.sendPending(), 0);
    final sent = server.calls.where((c) => c.$1 == 'check_in').toList();
    expect(sent, hasLength(1));
    expect(sent.first.$2['p_code'], '1234');
    final at = DateTime.parse(sent.first.$2['p_device_time'] as String);
    expect(at.difference(before).inSeconds.abs(), lessThan(5));
    expect(repo.waitingToSend('job1'), isFalse);
    expect(repo.refusedCheckIn('job1'), isNull);
  });

  test('a kept check-in the server refuses is remembered for the screen', () async {
    server.online = false;
    await repo.checkIn('job1', code: '9999', reading: _gps);
    server.online = true;
    server.answers['check_in'] = {'ok': false, 'result': 'too_far'};
    await repo.sendPending();
    expect(repo.pendingCount, 0);
    expect(repo.refusedCheckIn('job1'), 'too_far');
  });

  test('farmer actions offline: start, mark, finish go in order', () async {
    server.answers['farmer_current_job'] = [
      {..._workRow(status: 'filled'), 'workers_needed': 2}
    ];
    server.answers['job_start_code_secret'] = 'secret-2';
    server.answers['job_workers'] = [
      {'worker_id': 'w1', 'name': 'A', 'status': 'accepted', 'check_in_at': null, 'absent': false, 'method': null},
    ];
    await repo.myCurrentJob();
    await repo.attendance('job1');

    server.online = false;
    expect(await repo.startWork('job1', reading: _gps), 'secret-2'); // code shows without internet
    expect((await repo.myCurrentJob())!.status, 'started');
    await repo.markManual('job1', 'w1', true);
    final rows = await repo.attendance('job1');
    expect(rows.single.present, isTrue); // the mark shows before it is sent
    await repo.finishWork('job1');
    expect((await repo.myCurrentJob())!.status, 'finished');
    expect(repo.pendingCount, 3);

    server.online = true;
    server.answers['start_work'] = 'secret-2';
    server.answers['mark_attendance'] = null;
    server.answers['finish_work'] = 1;
    expect(await repo.sendPending(), 0);
    final order = server.calls.map((c) => c.$1).where((f) => f.endsWith('_work') || f == 'mark_attendance');
    expect(order, ['start_work', 'mark_attendance', 'finish_work']);
    expect(server.calls.every((c) => !['start_work', 'finish_work'].contains(c.$1) || c.$2['p_device_time'] != null),
        isTrue);
  });

  test('without a kept code, starting work offline says no internet', () async {
    server.online = false;
    expect(() => repo.startWork('job9', reading: _gps), throwsA(isA<KmError>()));
    expect(repo.pendingCount, 0);
  });

  test('a new action waits behind older ones, so the server sees them in order', () async {
    server.online = false;
    await repo.markManual('job1', 'w1', true);
    server.online = true;
    server.answers['mark_attendance'] = null;
    server.answers['finish_work'] = 1;
    await repo.finishWork('job1'); // online: the older mark is sent first
    expect(server.calls.map((c) => c.$1).toList(), ['mark_attendance', 'finish_work']);
    expect(repo.pendingCount, 0);
  });

  test('settings and profile are kept so the app opens without internet', () async {
    server.answers['settings'] = [
      {'key': 'offline_sync_max_hours', 'value': 24}
    ];
    // PostgREST table reads go to /rest/v1/settings.
    expect((await repo.loadSettings()).integer('offline_sync_max_hours'), 24);
    server.online = false;
    final again = SupabaseRepository(
        SupabaseClient('https://example.supabase.co', 'test-key', httpClient: server.client), store);
    expect((await again.loadSettings()).integer('offline_sync_max_hours'), 24);
  });

  test('logging out clears what was kept on the phone', () async {
    server.online = false;
    await repo.checkIn('job1', code: '1234', reading: _gps);
    await store.write('secret.job1', 'x');
    await store.clear();
    expect(store.pending, isEmpty);
    expect(store.read('secret.job1'), isNull);
    expect(CheckInResult(CheckInResult.saved).ok, isTrue);
  });
}
