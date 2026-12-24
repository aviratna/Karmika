// Item 12: vehicle buttons only with feature_vehicles; a clear Complaint button.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/data/settings.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends DemoRepository {
  _Repo(this.vehicles);
  final bool vehicles;
  @override
  Future<Settings> loadSettings() async {
    final s = await super.loadSettings();
    return Settings({...s.values, 'feature_vehicles': vehicles});
  }
}

Future<void> _home(WidgetTester tester,
    {required bool vehicles, Size size = const Size(400, 1400), String lang = 'en', String? role}) async {
  SharedPreferences.setMockInitialValues({'flutter.language': lang, 'flutter.home_role': ?role});
  final repo = _Repo(vehicles);
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('vehicles off: no Book vehicle / I am a driver', (tester) async {
    await _home(tester, vehicles: false);
    expect(find.text('Book vehicle'), findsNothing);
    expect(find.text("I'm a driver"), findsNothing);
  });

  testWidgets('vehicles on: a Driver tab, and Book vehicle for employers', (tester) async {
    await _home(tester, vehicles: true);
    expect(find.text('Driver'), findsOneWidget);
    expect(find.text('Book vehicle'), findsNothing, reason: 'not on the Worker tab');
    await tester.tap(find.text('Employer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Book vehicle'));
    await tester.tap(find.text('Book vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('Book a vehicle'), findsOneWidget);
  });

  testWidgets('the Driver tab opens the driver screen', (tester) async {
    await _home(tester, vehicles: true);
    await tester.tap(find.text('Driver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Driver screen'));
    await tester.pumpAndSettle();
    expect(find.text('My vehicle'), findsOneWidget, reason: 'a new driver first adds the vehicle');
  });

  testWidgets('four tabs fit a small 360-wide phone in Marathi', (tester) async {
    await _home(tester, vehicles: true, size: const Size(360, 760), lang: 'mr');
    expect(find.text('चालक'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vehicles off: a saved Driver tab falls back to Worker', (tester) async {
    await _home(tester, vehicles: false, role: 'driver');
    expect(find.text('Driver'), findsNothing);
    expect(find.text('I need work'), findsOneWidget);
  });

  testWidgets('"Complaint" opens Help, where Speak records', (tester) async {
    await _home(tester, vehicles: false);
    await tester.tap(find.text('Complaint'));
    await tester.pumpAndSettle();
    expect(find.text('Help and complaints'), findsOneWidget);
    expect(find.text('Speak'), findsOneWidget);
  });
}
