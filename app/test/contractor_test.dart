// Home tabs (worker / employer / contractor) and the contractor's group.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/start_code.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AppState, DemoRepository)> _home(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en', 'flutter.work_types_asked': true, ...prefs});
  final repo = DemoRepository();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return (state, repo);
}

Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home tabs show only that side, and the choice is kept', (tester) async {
    final (state, _) = await _home(tester, {});
    expect(find.text('I need work'), findsOneWidget);
    expect(find.text('I need workers'), findsNothing);

    await _tapTab(tester, 'Employer');
    expect(find.text('I need workers'), findsOneWidget);
    expect(find.text('Work I gave'), findsOneWidget);
    expect(find.text('I need work'), findsNothing);

    await _tapTab(tester, 'Contractor');
    expect(find.text('Work for my group'), findsOneWidget);
    expect(state.homeRole, HomeRole.contractor);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('home_role'), 'contractor');

    await tester.runAsync(state.logout);
    expect(state.homeRole, HomeRole.worker, reason: 'the next person on a shared phone starts on Worker');
    expect(prefs.getString('home_role'), isNull);
  });

  testWidgets('a contractor says how many people they will bring', (tester) async {
    final (_, repo) = await _home(tester, {'flutter.home_role': 'contractor'});
    await tester.tap(find.text('Work for my group'));
    await tester.pumpAndSettle();
    expect(find.text('3 places left'), findsOneWidget);
    await tester.ensureVisible(find.text('I will come'));
    await tester.tap(find.text('I will come'));
    await tester.pumpAndSettle();
    expect(find.text('How many people will you bring?'), findsOneWidget);
    expect(find.text('3'), findsOneWidget, reason: 'starts at all the places left');
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget, reason: 'cannot bring more than the places left');
    await tester.tap(find.bySemanticsLabel('Fewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(repo.demoGroupSize, 2);
  });

  testWidgets('a worker accepts for one, with no question', (tester) async {
    final (_, repo) = await _home(tester, {});
    await tester.tap(find.text('I need work'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('I will come'));
    await tester.tap(find.text('I will come'));
    await tester.pumpAndSettle();
    expect(find.text('How many people will you bring?'), findsNothing);
    expect(repo.demoGroupSize, 1);
  });

  testWidgets('a contractor checks the group in and says how many came', (tester) async {
    final (state, repo) = await _home(tester, {'flutter.home_role': 'contractor'});
    repo.demoGroupSize = 4;
    final work = await tester.runAsync(() => state.repo.myWork());
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/check-in');
    for (var i = 0; i < 20 && find.text('You are near the farm ✓').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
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
    await tester.pumpAndSettle();
    expect(find.text('How many people came?'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Fewer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    for (var i = 0; i < 20 && find.text('Checked in!').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Checked in!'), findsOneWidget);
    expect(repo.demoPeopleCame, 3, reason: '3 of the 4 came');
  });
}
