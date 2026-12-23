// Item 9: Help's Speak button really records into a text box, and the
// words (and, optionally, the job) go with the complaint.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/voice.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size, TextField;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends DemoRepository {
  ({ComplaintCategory cat, String? jobId, String? message})? sent;
  @override
  Future<void> sendComplaint(ComplaintCategory category, {String? jobId, String? message}) async =>
      sent = (cat: category, jobId: jobId, message: message);
}

Future<_Repo> _help(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en', 'flutter.voice_agreed': true});
  final repo = _Repo();
  final state = AppState(repo, voice: FakeVoice('the farmer paid 300, not 400'));
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1600));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.text('I need work'))).push('/help');
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('Speak fills the box; the words and the job go with the complaint', (tester) async {
    final repo = await _help(tester);
    await tester.tap(find.text('Speak'));
    await tester.pumpAndSettle();
    expect(find.text('the farmer paid 300, not 400'), findsOneWidget);
    expect(find.textContaining('About: '), findsOneWidget);
    await tester.tap(find.text('Not paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(repo.sent!.cat, ComplaintCategory.pay);
    expect(repo.sent!.message, 'the farmer paid 300, not 400');
    expect(repo.sent!.jobId, isNotNull);
  });

  testWidgets('the job link can be unticked; typing works without speaking', (tester) async {
    final repo = await _help(tester);
    await tester.enterText(find.byType(TextField), 'App closes');
    await tester.tap(find.textContaining('About: '));
    await tester.tap(find.text('App problem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(repo.sent!.message, 'App closes');
    expect(repo.sent!.jobId, isNull);
  });
}
