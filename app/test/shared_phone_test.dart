// Item 7: after logging out, the next person on the phone starts clean.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('logout clears work types, last work, voice consent and the profile; keeps the language', () async {
    SharedPreferences.setMockInitialValues({'language': 'hi'});
    final repo = DemoRepository();
    final st = AppState(repo);
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'A', villageId: 'v1'));
    await st.load();
    await st.setAlertWorkTypes({'cotton'});
    await st.rememberLastWorkType('spray');
    await st.agreeToVoice();
    repo.focusJobId = 'job-1';

    await st.logout();

    final prefs = await SharedPreferences.getInstance();
    expect(st.profile, isNull);
    expect(st.alertWorkTypes, isEmpty);
    expect(st.workTypesAsked, isFalse);
    expect(st.lastWorkType, isNull);
    expect(st.voiceAgreed, isFalse);
    expect(repo.focusJobId, isNull);
    for (final k in ['alert_work_types', 'work_types_asked', 'last_work_type', 'voice_agreed']) {
      expect(prefs.containsKey(k), isFalse, reason: k);
    }
    expect(prefs.getString('language'), 'hi');
  });

  test('logout still clears the phone when the server cannot be reached', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = _OfflineRepo();
    final st = AppState(repo);
    await st.load();
    await st.setAlertWorkTypes({'cotton'});
    await expectLater(st.logout(), throwsA(anything));
    expect(st.alertWorkTypes, isEmpty);
    expect(st.profile, isNull);
  });
}

class _OfflineRepo extends DemoRepository {
  @override
  Future<void> logout() async => throw Exception('no signal');
}
