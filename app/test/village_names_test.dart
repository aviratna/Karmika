// Item 8: screens show the village name, never its id.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/offline_store.dart';
import 'package:kaam_mitra/data/supabase_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the profile village name is looked up, kept, and shown offline', () async {
    SharedPreferences.setMockInitialValues({});
    final store = OfflineStore(await SharedPreferences.getInstance());
    var online = true;
    final client = MockClient((req) async {
      if (!online) throw http.ClientException('Failed host lookup');
      final table = req.url.pathSegments.last;
      final body = switch (table) {
        'villages' => [
            {'id': 'mh-123', 'name_mr': 'हिंगणघाट', 'name_hi': 'हिंगनघाट', 'name_en': 'Hinganghat',
             'taluka': 'Hinganghat', 'taluka_mr': 'हिंगणघाट', 'district': 'Wardha', 'district_mr': 'वर्धा'}
          ],
        _ => null,
      };
      return http.Response(jsonEncode(body), 200, request: req, headers: {'content-type': 'application/json'});
    });

    Future<AppState> app() async {
      final repo = SupabaseRepository(SupabaseClient('https://example.supabase.co', 'k', httpClient: client), store);
      final st = AppState(repo);
      // Same path myProfile uses: look up the profile's village.
      await repo.lookUpVillagesForTest(['mh-123']);
      return st;
    }

    final st = await app();
    expect(st.villageName('mh-123'), 'हिंगणघाट');

    online = false;
    final again = await app();
    expect(again.villageName('mh-123'), 'हिंगणघाट', reason: 'kept on the phone for offline use');
  });

  test('an unknown village shows nothing, not its id', () async {
    SharedPreferences.setMockInitialValues({});
    final client = MockClient((req) async => http.Response('[]', 200, request: req, headers: {'content-type': 'application/json'}));
    final repo = SupabaseRepository(SupabaseClient('https://example.supabase.co', 'k', httpClient: client),
        OfflineStore(await SharedPreferences.getInstance()));
    final st = AppState(repo);
    expect(st.villageName('mh-999'), '');
  });
}
