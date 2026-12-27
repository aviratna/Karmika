// The December 2026 fix list (old jobs, refresh, drop-outs, ...).
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/india_time.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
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
}
