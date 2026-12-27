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
import 'package:material_ui/material_ui.dart' show Size, Scaffold;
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
}
