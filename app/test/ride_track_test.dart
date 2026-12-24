// Phase 2 step 6: track the vehicle (screen 12) and the driver sharing
// their position during a trip.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/data/settings.dart';
import 'package:kaam_mitra/main.dart';
import 'package:kaam_mitra/screens/s08_map.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(DemoRepository, GoRouter)> _app(WidgetTester tester, {String role = 'worker'}) async {
  MapScreen.liveMap = false;
  SharedPreferences.setMockInitialValues(
      {'flutter.language': 'en', 'flutter.work_types_asked': true, 'flutter.home_role': role});
  final repo = DemoRepository();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  state.settings = Settings({...state.settings.values, 'feature_vehicles': true});
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return (repo, GoRouter.of(tester.element(find.text('Worker'))));
}

JobRide _ride(String status) => JobRide(
    rideId: 'r1', status: status, pickupAt: DateTime.now().add(const Duration(minutes: 40)),
    pickupVillageId: 'v1', pickupLabel: 'Bus stand', seats: 6, driverName: 'Suresh', driverRating: 4.8,
    vehicleType: 'pickup', vehicleNumber: 'MH32AB1234');

void main() {
  testWidgets('worker tracks the vehicle and says "I\'m at pickup"', (tester) async {
    final (repo, router) = await _app(tester);
    repo.demoRides['j1'] = _ride('accepted');
    router.push('/ride-track?job=j1');
    await tester.pumpAndSettle();
    expect(find.text('Vehicle on the way'), findsOneWidget);
    expect(find.text('In 7 min'), findsOneWidget);
    expect(find.text('Suresh · ★ 4.8'), findsOneWidget);
    expect(find.text('6 of 10 seats taken'), findsOneWidget);
    expect(find.textContaining('Bus stand'), findsOneWidget);
    expect(find.bySemanticsLabel('Call driver'), findsOneWidget);

    await tester.tap(find.text("I'm at pickup"));
    await tester.pumpAndSettle();
    expect(find.text("I'm at pickup"), findsNothing);
    expect(find.text('The driver can see you are waiting.'), findsOneWidget);
    expect((await repo.rideTrack('j1'))!.iAmWaiting, isTrue);
  });

  testWidgets('nothing to track before the driver accepts', (tester) async {
    final (repo, router) = await _app(tester);
    repo.demoRides['j1'] = _ride('requested');
    router.push('/ride-track?job=j1');
    await tester.pumpAndSettle();
    expect(find.text('No vehicle is on the way for this work.'), findsOneWidget);
  });

  testWidgets('the farmer tracks without the pickup button', (tester) async {
    final (repo, router) = await _app(tester, role: 'employer');
    repo.demoRides['j1'] = _ride('accepted');
    router.push('/ride-track?job=j1&farmer=1');
    await tester.pumpAndSettle();
    expect(find.text('In 7 min'), findsOneWidget);
    expect(find.text("I'm at pickup"), findsNothing);
  });

  testWidgets('the driver shares the position only during a trip', (tester) async {
    final (repo, router) = await _app(tester);
    repo.demoVehicle = Vehicle(type: 'pickup', seats: 10, number: 'MH32AB1234', ratePerKm: 15);
    router.push('/driver');
    await tester.pumpAndSettle();
    expect(repo.demoPositionsSent, 0, reason: 'no trip: nothing sent');
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(repo.demoPositionsSent, 1, reason: 'trip accepted: sent');
    await tester.pump(const Duration(seconds: 21));
    await tester.pumpAndSettle();
    expect(repo.demoPositionsSent, 2, reason: 'then every ride_position_every_s seconds');
    for (final stop in ['Bus stop', 'Temple', 'Farm']) {
      await tester.tap(find.text(stop));
      await tester.pumpAndSettle();
    }
    await tester.pump(const Duration(seconds: 60));
    expect(repo.demoPositionsSent, 2, reason: 'trip done: stopped');
  });
}
