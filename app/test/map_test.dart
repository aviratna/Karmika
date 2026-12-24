// Phase 2 step 3: the map (screen 8), shown as a list in tests.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:kaam_mitra/screens/s08_map.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _app(WidgetTester tester, {String role = 'worker'}) async {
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
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('worker opens the map from home and sees nearby work', (tester) async {
    await _app(tester);
    await _tap(tester, 'Map');
    expect(find.text('Map nearby'), findsOneWidget);
    expect(find.text('2 jobs within 5 km'), findsOneWidget);
    // Tap a job, then View: the job list opens on that job.
    await tester.tap(find.textContaining('₹450').first);
    await tester.pumpAndSettle();
    await _tap(tester, 'View');
    expect(find.text('Work 2 of 2'), findsOneWidget);
  });

  testWidgets('a smaller distance shows fewer pins', (tester) async {
    await _app(tester);
    await _tap(tester, 'Map');
    await _tap(tester, '2 km');
    expect(find.textContaining('within 2 km'), findsOneWidget);
  });

  testWidgets('employer sees workers as counts per village', (tester) async {
    await _app(tester, role: 'employer');
    await _tap(tester, 'Map');
    await _tap(tester, 'Workers');
    expect(find.text('9 workers within 5 km'), findsOneWidget);
    await tester.tap(find.textContaining('6 workers').first);
    await tester.pumpAndSettle();
    await _tap(tester, 'Ask for workers');
    expect(find.text('Need workers'), findsWidgets);
  });

  testWidgets('online vehicles show as counts, with Book', (tester) async {
    await _app(tester, role: 'employer');
    await _tap(tester, 'Map');
    await _tap(tester, 'Vehicles');
    expect(find.text('3 vehicles online within 5 km'), findsOneWidget);
    await _tap(tester, 'Auto');
    expect(find.text('1 vehicles online within 5 km'), findsOneWidget);
    await tester.tap(find.textContaining('1 Auto online').first);
    await tester.pumpAndSettle();
    await _tap(tester, 'Book');
    expect(find.text('Book a vehicle'), findsOneWidget);
  });
}
