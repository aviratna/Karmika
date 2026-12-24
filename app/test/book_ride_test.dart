// Phase 2 step 5: book a vehicle (screen 11) and what each side sees.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/data/settings.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<DemoRepository> _farmer(WidgetTester tester, {bool vehicles = true}) async {
  SharedPreferences.setMockInitialValues(
      {'flutter.language': 'en', 'flutter.work_types_asked': true, 'flutter.home_role': 'employer'});
  final repo = DemoRepository();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  state.settings = Settings({...state.settings.values, 'feature_vehicles': vehicles});
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.text('Worker'))).push('/responses');
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no vehicle button while vehicles are off', (tester) async {
    await _farmer(tester, vehicles: false);
    expect(find.text('Book vehicle'), findsNothing);
  });

  testWidgets('farmer books the nearest driver, then can cancel', (tester) async {
    final repo = await _farmer(tester);
    await _tap(tester, 'Book vehicle');
    expect(find.text('Book a vehicle'), findsOneWidget);
    expect(find.text('Suresh'), findsOneWidget);
    expect(find.text('Book · ₹300'), findsOneWidget, reason: 'the nearest driver is chosen');

    await _tap(tester, 'Ganesh');
    expect(find.text('Book · ₹350'), findsOneWidget);
    await _tap(tester, 'Auto');
    expect(find.text('Book · ₹150'), findsOneWidget, reason: 'fares change with the vehicle');
    await _tap(tester, 'Pickup');
    await _tap(tester, 'Book · ₹300');

    final job = (await repo.myCurrentJob())!;
    expect(repo.demoRides[job.id]!.driverName, 'Suresh');
    expect(find.text('Waiting for Suresh to accept'), findsOneWidget);
    await _tap(tester, 'Cancel vehicle');
    expect(repo.demoRides, isEmpty);
    expect(find.text('Book vehicle'), findsOneWidget);
  });
}
