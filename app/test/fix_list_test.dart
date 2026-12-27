// The December 2026 fix list (old jobs, refresh, drop-outs, ...).
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/india_time.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/data/settings.dart';
import 'package:kaam_mitra/widgets/parts.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size, Scaffold, TextField, Semantics;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(DemoRepository, AppState)> _app(WidgetTester tester,
    {String role = 'worker', DemoRepository? repo, Size size = const Size(400, 1000)}) async {
  SharedPreferences.setMockInitialValues(
      {'flutter.language': 'en', 'flutter.work_types_asked': true, 'flutter.home_role': role});
  final r = repo ?? DemoRepository();
  final state = AppState(r);
  await tester.runAsync(() async {
    await r.verifyOtp('+919800000000', '000000');
    await r.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return (r, state);
}

Future<void> _go(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);
  await tester.pumpAndSettle();
}

/// Sample data where cancelling is always free (no strike screen).
class _FreeCancel extends DemoRepository {
  @override
  Future<Settings> loadSettings() async {
    final s = await super.loadSettings();
    return Settings({...s.values, 'free_cancel_hours': 0});
  }
}

/// Open work exists, but none of the worker's work types.
class _OnlyOtherTypes extends DemoRepository {
  @override
  Future<List<JobOffer>> loadJobOffers({bool allTypes = false}) async =>
      allTypes ? super.loadJobOffers() : <JobOffer>[];
}

/// The saved village was switched off by the admins.
class _VillageGone extends DemoRepository {
  @override
  Future<UserProfile?> myProfile() async {
    final p = await super.myProfile();
    if (p == null) return null;
    return UserProfile(phone: p.phone, name: p.name, villageGone: true);
  }
}

/// The farmer's job starts in 3 days; GPS is never answered.
class _FarAhead extends DemoRepository {
  @override
  Future<PostedJob?> myCurrentJob() async {
    final j = (await super.myCurrentJob())!;
    return PostedJob(
        id: j.id,
        workTypeId: j.workTypeId,
        workersNeeded: j.workersNeeded,
        date: indiaToday().add(const Duration(days: 3)),
        startHour: j.startHour,
        startMinute: j.startMinute,
        rate: j.rate,
        village: j.village,
        startCodeSecret: j.startCodeSecret);
  }
}

void main() {
  testWidgets('1. an old job never started reads "Missed / over" in Work I gave', (tester) async {
    final repo = DemoRepository();
    repo.extraPostedJobs.add(MyJobItem(
        jobId: 'old1',
        workTypeId: 'cotton',
        startsAt: indiaNow().subtract(const Duration(days: 1)),
        rate: 400,
        status: 'expired',
        workersNeeded: 3));
    await _app(tester, role: 'employer', repo: repo);
    await _go(tester, '/my-posts');
    expect(find.text('Missed / over'), findsOneWidget);
  });

  testWidgets('2. after cancelling, My work reloads and shows "Cancelled by you"', (tester) async {
    await _app(tester, repo: _FreeCancel());
    await _go(tester, '/my-work');
    expect(find.text('Cancelled by you'), findsNothing);
    await tester.tap(find.text('You are going').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel work'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OptionTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled by you'), findsOneWidget, reason: 'the list reloaded after Cancel');
  });

  testWidgets('3. Who is coming lists who dropped out, with when and why', (tester) async {
    final repo = DemoRepository();
    repo.demoDropouts.add(Dropout(workerId: 'w9', name: 'Ramesh', at: indiaNow(), reason: 'other_work'));
    await _app(tester, role: 'employer', repo: repo);
    await _go(tester, '/responses');
    await tester.scrollUntilVisible(find.text('Dropped out'), 200);
    expect(find.text('Ramesh'), findsOneWidget);
    expect(find.textContaining('Got other work'), findsOneWidget);
  });

  testWidgets('4. "See new work near you" opens the job list', (tester) async {
    await _app(tester);
    await _go(tester, '/my-work');
    await tester.tap(find.text('See new work near you'));
    await tester.pumpAndSettle();
    expect(find.text('Which work?'), findsNothing, reason: 'not the work-type screen');
    expect(find.text('I will come'), findsWidgets);
  });

  testWidgets('5. nothing of my work types: "No new work" and "See all work"', (tester) async {
    await _app(tester, repo: _OnlyOtherTypes());
    await _go(tester, '/alert');
    expect(find.text('No new work'), findsOneWidget);
    expect(find.text('New work!'), findsNothing);
    expect(find.text('Showing only your work types'), findsOneWidget);
    await tester.tap(find.text('See all work'));
    await tester.pumpAndSettle();
    expect(find.text('I will come'), findsWidgets, reason: 'other work types now show');
  });

  testWidgets('6a. the profile can change the name', (tester) async {
    final (_, state) = await _app(tester);
    await _go(tester, '/profile');
    await tester.tap(find.text('Change name or village'));
    await tester.pumpAndSettle();
    expect(find.text('Name and village'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Sita');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(state.profile!.name, 'Sita');
    expect(find.text('Sita'), findsOneWidget, reason: 'back on the profile, with the new name');
  });

  testWidgets('6b. a village no longer in the list is asked again on open', (tester) async {
    await _app(tester, repo: _VillageGone());
    expect(find.text('Name and village'), findsOneWidget);
    expect(find.textContaining('no longer in the list'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('7. Change price / time: Rs 50 steps and a new start time', (tester) async {
    final (repo, state) = await _app(tester, role: 'employer');
    await _go(tester, '/rate');
    await tester.tap(find.bySemanticsLabel('+₹50'));
    await tester.pumpAndSettle();
    expect(find.text('₹450'), findsOneWidget, reason: 'the same step as the post screen');
    await tester.scrollUntilVisible(find.textContaining('9'), 100);
    await tester.tap(find.textContaining('9').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('asked if they are still coming'), findsOneWidget);
    await tester.tap(find.text('Send changes'));
    await tester.pumpAndSettle();
    final job = (await repo.myCurrentJob())!;
    expect(job.startHour, 9);
    expect(job.rate, 450);
  });

  testWidgets('8. after Send the farmer is on Who is coming, not the form', (tester) async {
    await _app(tester, role: 'employer');
    await _go(tester, '/post');
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.text('Send'), findsNothing, reason: 'the form is gone, so it cannot be sent twice');
    expect(find.text('Who is coming?'), findsWidgets);
  });

  testWidgets('9. Start work too early says so without waiting for GPS', (tester) async {
    await _app(tester, role: 'employer', repo: _FarAhead());
    await _go(tester, '/start-code');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(NoteBox), findsOneWidget, reason: 'the time message shows at once');
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('10a. logout puts the home tab back to the first one', (tester) async {
    final (_, state) = await _app(tester, role: 'employer');
    expect(state.homeRole, HomeRole.employer);
    await state.logout();
    expect(state.homeRole, HomeRole.worker);
  });

  testWidgets('10b. Help has one microphone and a tick on the job link', (tester) async {
    await _app(tester);
    await _go(tester, '/help');
    expect(find.bySemanticsLabel('Speak to type'), findsNothing, reason: 'no second mic beside the box');
    expect(find.byWidgetPredicate((w) => w is OptionTile && w.tick), findsOneWidget,
        reason: 'the worker has a current job, so it can be linked');
  });

  testWidgets('10c. work tiles and home tabs say which is selected', (tester) async {
    await _app(tester, role: 'employer');
    final h = tester.ensureSemantics();
    final tabs = find.byWidgetPredicate((w) => w is Semantics && w.properties.selected == true);
    expect(tabs, findsWidgets, reason: 'the chosen home tab');
    await _go(tester, '/post');
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.selected == true), findsWidgets,
        reason: 'the chosen work tile');
    h.dispose();
  });

  testWidgets('10d. "Fewer" at its least is a disabled button', (tester) async {
    await _app(tester, role: 'employer');
    await _go(tester, '/post');
    final fewer = find.byWidgetPredicate((w) =>
        w is Semantics && w.properties.label == 'Fewer' && w.properties.button == true);
    expect(fewer, findsOneWidget);
    for (var i = 0; i < 30; i++) {
      final e = tester.widget<Semantics>(fewer);
      if (e.properties.enabled == false) break;
      await tester.tap(fewer);
      await tester.pump();
    }
    expect(tester.widget<Semantics>(fewer).properties.enabled, false);
  });

  testWidgets('10e. the whole home card opens its screen', (tester) async {
    await _app(tester);
    await tester.pumpAndSettle();
    final label = find.textContaining('Your next work');
    expect(label, findsOneWidget);
    await tester.ensureVisible(label);
    await tester.pumpAndSettle();
    await tester.tap(label);
    await tester.pumpAndSettle();
    expect(find.text('Enter the code the farmer tells you'), findsOneWidget,
        reason: "the sample person's next work is a worker's: the card opens Check in");
  });
}
