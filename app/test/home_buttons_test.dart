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

Future<void> _home(WidgetTester tester, {required bool vehicles}) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en'});
  final repo = _Repo(vehicles);
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('vehicles off: no Book vehicle / I am a driver', (tester) async {
    await _home(tester, vehicles: false);
    expect(find.text('Book vehicle'), findsNothing);
    expect(find.text("I'm a driver"), findsNothing);
  });

  testWidgets('vehicles on: the buttons come back', (tester) async {
    await _home(tester, vehicles: true);
    expect(find.text('Book vehicle'), findsOneWidget);
  });

  testWidgets('"Complaint" opens Help, where Speak records', (tester) async {
    await _home(tester, vehicles: false);
    await tester.tap(find.text('Complaint'));
    await tester.pumpAndSettle();
    expect(find.text('Help and complaints'), findsOneWidget);
    expect(find.text('Speak'), findsOneWidget);
  });
}
