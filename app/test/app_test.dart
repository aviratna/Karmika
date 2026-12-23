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

  testWidgets('home: "My work" and "Work I gave" instead of vehicles (Phase 1)', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    expect(find.text('Book vehicle'), findsNothing);
    await tester.ensureVisible(find.text('My work'));
    await tester.tap(find.text('My work'));
    await tester.pumpAndSettle();
    expect(find.text('See new work near you'), findsOneWidget);
    expect(find.text('Work you accepted'), findsOneWidget);
    GoRouter.of(tester.element(find.text('Work you accepted'))).pop();
    await tester.pumpAndSettle();
    // "Work I gave" is on the Employer tab.
    expect(find.text('Work I gave'), findsNothing);
    await tester.ensureVisible(find.text('Employer'));
    await tester.tap(find.text('Employer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Work I gave'));
    await tester.tap(find.text('Work I gave'));
    await tester.pumpAndSettle();
    expect(find.text('Ask for workers'), findsOneWidget);
    expect(find.textContaining('confirmed'), findsWidgets); // each job shows how many are coming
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

  // Lets real async work (loading sample files) run until [f] shows up.
  Future<void> waitFor(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  testWidgets('village: speak to search, then pick from the list', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await open(tester, '/signup');
    await tester.tap(find.text('Change village'));
    await tester.pumpAndSettle();
    // The test microphone "hears" हिंगणघाट.
    await tester.tap(find.bySemanticsLabel('Speak to type').first);
    await tester.pumpAndSettle();
    // First use: the app says where the voice goes and asks.
    expect(find.textContaining('Sarvam AI'), findsOneWidget);
    await tester.tap(find.text('Yes, speak'));
    await waitFor(tester, find.text('Hinganghat'));
    expect(find.text('Hinganghat'), findsOneWidget);
    expect(find.text('Wadner'), findsOneWidget, reason: 'same taluka');
    await tester.tap(find.text('Hinganghat'));
    await tester.pumpAndSettle();
    expect(find.text('Hinganghat, Wardha'), findsOneWidget);
    expect(find.text('Change village'), findsOneWidget);
  });

  testWidgets('village not in the list can be typed', (tester) async {
    await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await open(tester, '/signup');
    await tester.tap(find.text('Change village'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Navagaon');
    await waitFor(tester, find.text('Use “Navagaon” as my village'));
    await tester.tap(find.text('Use “Navagaon” as my village'));
    await tester.pumpAndSettle();
    expect(find.text('Navagaon'), findsOneWidget);
  });

  testWidgets('farmer asks for "Other work" in their own words', (tester) async {
    final state = await _start(tester, {'flutter.language': 'en'}, signedIn: true);
    await open(tester, '/post');
    await tester.tap(find.text('More work'));
    await tester.pumpAndSettle();
    expect(find.text('Driving'), findsOneWidget);
    expect(find.text('Truck driver'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'fence');
    await tester.pumpAndSettle();
    expect(find.textContaining('No work type found'), findsOneWidget);
    await tester.tap(find.text('Other work'));
    await tester.pumpAndSettle();
    expect(find.text('What work?'), findsOneWidget);
    expect(find.text('Type or say what work it is'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Fence repair');
    await tester.enterText(find.byType(TextField).last, 'Bring a hammer');
    await tester.pumpAndSettle();
    expect(find.text('Type or say what work it is'), findsNothing);
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    final job = await tester.runAsync(() async {
      for (var i = 0; i < 40; i++) {
        final j = await state.repo.myCurrentJob();
        if (j != null && j.workTypeId == 'other') return j;
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      return null;
    });
    expect(job?.workTitle, 'Fence repair');
    expect(job?.description, 'Bring a hammer');
    expect(state.workName('other', job?.workTitle), 'Fence repair');
  });

  test('every work type has an icon and is in one of the five groups', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final types = await DemoRepository().loadWorkTypes();
    expect(types.length, 29);
    expect(types.map((w) => w.group).toSet(), {'farm', 'driving', 'building', 'home_shop', 'other'});
    expect(types.last.id, WorkType.otherId);
  });
}
