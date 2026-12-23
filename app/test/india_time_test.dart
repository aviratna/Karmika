// Item 5: job times are India time whatever the phone's time zone.
// CI also runs this file with TZ=America/New_York.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaam_mitra/core/india_time.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/offline_store.dart';
import 'package:kaam_mitra/data/supabase_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void main() {
  test('an instant shows as India wall time', () {
    final w = toIndia(DateTime.utc(2026, 12, 24, 2, 30));
    expect([w.year, w.month, w.day, w.hour, w.minute], [2026, 12, 24, 8, 0]);
    final late = toIndia(DateTime.utc(2026, 12, 24, 20, 0)); // 01:30 next day in India
    expect([late.day, late.hour, late.minute], [25, 1, 30]);
  });

  test('India 8 AM is 02:30 UTC', () {
    expect(fromIndia(2026, 12, 24, 8, 0), DateTime.utc(2026, 12, 24, 2, 30));
  });

  test('server times and posted times use India time', () async {
    SharedPreferences.setMockInitialValues({});
    final sent = <String, Map<String, dynamic>>{};
    final answers = <String, Object?>{
      'settings': [
        {'key': 'default_start_time', 'value': '08:00'}
      ],
      'my_farm_place': 'pl1',
      'post_job': 'job1',
      'job_start_code_secret': 's',
      'worker_current_job': [
        {
          'job_id': 'j', 'work_type_id': 'cotton', 'starts_at': '2026-12-24T02:30:00+00:00', 'rate': 400,
          'village_id': null, 'status': 'filled', 'farmer_id': 'f', 'farmer_name': 'F', 'farmer_rating': 4,
          'farmer_phone': '', 'place_lat': 20.0, 'place_lng': 78.0, 'radius_m': 200, 'checked_in_at': null,
        }
      ],
    };
    final client = MockClient((req) async {
      final fn = req.url.pathSegments.last;
      final body = req.body.isEmpty ? null : jsonDecode(req.body);
      if (body is Map) sent[fn] = body.cast<String, dynamic>();
      return http.Response(jsonEncode(answers[fn]), 200, request: req, headers: {'content-type': 'application/json'});
    });
    final repo = SupabaseRepository(SupabaseClient('https://example.supabase.co', 'k', httpClient: client),
        OfflineStore(await SharedPreferences.getInstance()));

    final work = await repo.myWork();
    expect([work!.startsAt.hour, work.startsAt.minute], [8, 0]);

    await repo.postJob(JobRequest(workTypeId: 'cotton', workersNeeded: 2, dayOffset: 1, rate: 400));
    final at = DateTime.parse(sent['post_job']!['p_starts_at'] as String);
    expect(at.isUtc, isTrue);
    expect([at.hour, at.minute], [2, 30], reason: '8:00 in India');
    final tomorrow = indiaToday().add(const Duration(days: 1));
    expect(toIndia(at).day, tomorrow.day);
  });
}
