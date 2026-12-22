import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/start_code.dart';
import 'package:kaam_mitra/data/errors.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _start(WidgetTester tester, Map<String, Object> prefs, {bool signedIn = false}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState(DemoRepository());
  await tester.runAsync(() async {
    if (signedIn) {
      await state.repo.verifyOtp('+919800000000', '000000');
      await state.repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    }
    await state.load();
  });
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('first launch shows the language screen', (tester) async {
    await _start(tester, {});
    expect(find.text('तुमची भाषा निवडा'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing Hindi opens login in Hindi', (tester) async {
    final state = await _start(tester, {});
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(state.language, 'hi');
    expect(find.text('आपका मोबाइल नंबर'), findsOneWidget);
  });

  testWidgets('signed-in user lands on home; rules come from settings', (tester) async {
    final state = await _start(tester, {'flutter.language': 'mr'}, signedIn: true);
    expect(find.text('मला काम पाहिजे'), findsOneWidget);
    expect(state.settings.integer('workers_max'), 50);
    expect(state.settings.integer('post_rate_step'), 50);
  });

  testWidgets('profile has no Aadhaar field, only optional e-Shram UAN', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await tester.tap(find.bySemanticsLabel('My profile'));
    await tester.pumpAndSettle();
    expect(find.text('e-Shram card number (UAN)'), findsOneWidget);
    expect(find.text('Not added'), findsOneWidget);
    expect(find.textContaining('Aadhaar number'), findsNothing);
  });

  // Texts with several numbers: each number must land in the right place.
  Future<void> open(WidgetTester tester, String route) async {
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
    await tester.pumpAndSettle();
  }

  testWidgets('no-show warning puts strike numbers in the right places', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await open(tester, '/no-show');
    // Demo user has 2 strikes; settings: block at 3, block lasts 3 days.
    expect(find.text('2 / 3 strikes'), findsOneWidget);
    expect(find.textContaining('You did not come to 2 jobs'), findsOneWidget);
    expect(find.textContaining('Cancel 6+ hours before'), findsWidgets);
  });

  testWidgets('cancel screen shows rate before place', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await open(tester, '/cancel?side=worker');
    expect(find.textContaining('₹400/day'), findsOneWidget);
  });

  testWidgets('worker checks in with the farmer\'s code', (tester) async {
    final state = await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    // Load the sample job file once outside the test clock (it is then cached).
    final work = await tester.runAsync(() => state.repo.myWork());
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/check-in');
    // The screen loads the job and reads GPS (real async work), so let it run.
    for (var i = 0; i < 20 && find.text('You are near the farm ✓').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('You are near the farm ✓'), findsOneWidget);
    final s = state.settings;
    final secret = await tester.runAsync(() => state.repo.startCodeSecretFor(work!.jobId));
    final code = StartCode(
      secret: secret!,
      length: s.integer('start_code_length'),
      windowMinutes: s.integer('start_code_rotate_minutes'),
      graceWindows: s.integer('start_code_grace_windows'),
      maxNew: s.integer('start_code_max_new'),
    ).codeAt(DateTime.now());
    for (final d in code.split('')) {
      await tester.tap(find.text(d).last);
      await tester.pump();
    }
    for (var i = 0; i < 20 && find.text('Checked in!').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Checked in!'), findsOneWidget);
  });

  test('server refusals become the right message type', () {
    expect(KmError.fromCode('KM002', 'blocked'), KmProblem.blocked);
    expect(KmError.fromCode('KM004', 'job full'), KmProblem.notOpen);
    expect(KmError.fromCode('KM003', 'need a location for the farm'), KmProblem.needLocation);
    expect(KmError.fromCode('KM003', 'unknown work type'), KmProblem.limits);
    expect(KmError.fromCode('KM010', 'too early'), KmProblem.wrongTime);
    expect(KmError.fromCode('23505', 'duplicate'), KmProblem.other);
  });
}
