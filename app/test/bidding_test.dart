// Phase 2 step 2: screen 7 (pay, bids, time limit) and the worker's bid.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/india_time.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AppState, DemoRepository)> _app(WidgetTester tester, {String role = 'worker'}) async {
  SharedPreferences.setMockInitialValues(
      {'flutter.language': 'en', 'flutter.work_types_asked': true, 'flutter.home_role': role});
  final repo = DemoRepository();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return (state, repo);
}

Future<void> _go(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.text('Worker'))).push(route);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('farmer raises the pay and opens bids for 3 hours', (tester) async {
    final (_, repo) = await _app(tester, role: 'employer');
    await _go(tester, '/responses');
    await _tap(tester, 'Change price / time');
    expect(find.text('Price and time limit'), findsOneWidget);
    expect(find.text('₹400'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('+₹25'));
    await tester.pumpAndSettle();
    expect(find.text('₹425'), findsOneWidget);
    expect(find.text('Was ₹400'), findsOneWidget);
    expect(find.textContaining('first in workers'), findsOneWidget);

    await _tap(tester, '3 hours');
    await _tap(tester, 'Send changes');
    final job = (await repo.myCurrentJob())!;
    expect(job.rate, 425);
    expect(job.bidClosesAt!.difference(indiaNow()).inMinutes, closeTo(180, 2));
  });

  testWidgets('lowering the pay warns that workers will be asked again', (tester) async {
    await _app(tester, role: 'employer');
    await _go(tester, '/rate');
    await tester.tap(find.bySemanticsLabel('-₹25'));
    await tester.pumpAndSettle();
    expect(find.textContaining('will be asked again'), findsOneWidget);
  });

  testWidgets('farmer stops bids', (tester) async {
    final (_, repo) = await _app(tester, role: 'employer');
    await _go(tester, '/rate');
    await _tap(tester, 'No');
    await _tap(tester, 'Send changes');
    expect((await repo.myCurrentJob())!.bidsOpen, isFalse);
  });

  testWidgets('worker asks a different rate', (tester) async {
    final (_, repo) = await _app(tester);
    await _tap(tester, 'I need work');
    await _tap(tester, 'Ask a different rate');
    expect(find.text('What pay do you want per day?'), findsOneWidget);
    expect(find.text('₹425'), findsOneWidget, reason: 'starts one step above the posted pay');
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await _tap(tester, 'OK');
    expect(repo.demoBids['demo-job-1'], 450);
    expect(find.textContaining('You asked ₹450'), findsWidgets);
  });

  testWidgets('a job with raised pay shows the old and new pay', (tester) async {
    await _app(tester);
    await _tap(tester, 'I need work');
    await _tap(tester, 'Next work');
    expect(find.text('Pay raised ₹400 → ₹450'), findsOneWidget);
    expect(find.text('Ask a different rate'), findsNothing, reason: 'no bids on this job');
  });

  testWidgets('a contractor accepts for the group; no bids', (tester) async {
    await _app(tester, role: 'contractor');
    await _tap(tester, 'Work for my group');
    expect(find.text('Ask a different rate'), findsNothing);
  });
}
