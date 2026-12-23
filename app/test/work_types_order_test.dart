// Item 1: work types come in the admin's order, and the post screen never
// starts on "Other work".
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/offline_store.dart';
import 'package:kaam_mitra/data/supabase_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

WorkType _w(String id, int sort, {String group = 'farm', String category = 'daily'}) => WorkType(
    id: id, names: {'en': id}, shortNames: {'en': id}, icon: 'briefcase', category: category, sort: sort, group: group);

void main() {
  test('work types are asked for in ascending sort order', () async {
    Uri? asked;
    final repo = SupabaseRepository(
        SupabaseClient('https://example.supabase.co', 'k', httpClient: MockClient((req) async {
          asked = req.url;
          return http.Response(jsonEncode([]), 200, request: req, headers: {'content-type': 'application/json'});
        })),
        OfflineStore());
    await repo.loadWorkTypes();
    expect(asked!.queryParameters['order'], startsWith('sort.asc'));
  });

  test('default work type: never "other", the last used, else first farm work', () {
    final types = [_w('other', 99, group: 'other'), _w('truck', 1, group: 'driving'), _w('cotton', 2), _w('dairy', 3, category: 'permanent')];
    expect(pickDefaultWorkType(types, null), 'cotton');
    expect(pickDefaultWorkType(types, 'truck'), 'truck');
    expect(pickDefaultWorkType(types, 'other'), 'cotton');
    expect(pickDefaultWorkType(types, 'dairy'), 'cotton');
    expect(pickDefaultWorkType([_w('other', 1, group: 'other'), _w('truck', 2, group: 'driving')], null), 'truck');
  });
}
