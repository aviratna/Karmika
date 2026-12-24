// Phase 2 step 4: the driver's screen (13) and vehicle sign-up.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size, TextField;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<DemoRepository> _driver(WidgetTester tester, {bool withVehicle = true}) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en', 'flutter.work_types_asked': true});
  final repo = DemoRepository();
  if (withVehicle) repo.demoVehicle = Vehicle(type: 'pickup', seats: 10, number: 'MH32AB1234', ratePerKm: 15);
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.text('Worker'))).push('/driver');
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new driver signs up with their vehicle', (tester) async {
    final repo = await _driver(tester, withVehicle: false);
    expect(find.text('My vehicle'), findsOneWidget);
    await _tap(tester, 'Auto');
    expect(find.text('4'), findsOneWidget, reason: 'an auto seats 4');
    await tester.enterText(find.byType(TextField), '12');
    await _tap(tester, 'Save vehicle');
    expect(find.textContaining('Check the number'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'mh 32 ab 1234');
    await tester.tap(find.bySemanticsLabel('+₹1'));
    await tester.pumpAndSettle();
    expect(find.text('₹16 / km'), findsOneWidget);
    await _tap(tester, 'Save vehicle');
    expect(repo.demoVehicle!.type, 'auto');
    expect(repo.demoVehicle!.number, 'MH32AB1234');
    expect(repo.demoVehicle!.ratePerKm, 16);
    expect(find.text('Driver'), findsOneWidget, reason: 'then the driver screen opens');
  });

  testWidgets('go online, accept a booking, tick every stop', (tester) async {
    final repo = await _driver(tester);
    expect(find.text('Offline'), findsOneWidget);
    await _tap(tester, 'Offline');
    expect(find.text('Online'), findsOneWidget);
    expect((await repo.driverHome()).online, isTrue);

    expect(find.text('New booking'), findsOneWidget);
    expect(find.text('₹300'), findsOneWidget);
    await _tap(tester, 'Accept');
    expect(find.text('Current trip'), findsOneWidget);
    expect(find.text('0 / 3 stops'), findsOneWidget);
    expect(find.text('Show the road (GPS)'), findsOneWidget);

    await _tap(tester, 'Bus stop');
    expect(find.text('1 / 3 stops'), findsOneWidget);
    await _tap(tester, 'Bus stop'); // a mistake can be undone
    expect(find.text('0 / 3 stops'), findsOneWidget);
    await _tap(tester, 'Bus stop');
    await _tap(tester, 'Temple');
    await _tap(tester, 'Farm');
    expect(find.text('Current trip'), findsNothing);
    expect(find.text('₹300'), findsOneWidget, reason: "today's earnings");
  });

  testWidgets('saying No removes the booking', (tester) async {
    await _driver(tester);
    await _tap(tester, 'No');
    expect(find.text('New booking'), findsNothing);
    expect(find.text('No trip right now.'), findsOneWidget);
  });
}
