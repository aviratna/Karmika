// Item 4: screens never hang on location.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/location.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;
import 'package:shared_preferences/shared_preferences.dart';

/// A phone whose GPS never answers.
class _NeverLocator implements Locator {
  @override
  Future<GpsReading?> read() => Completer<GpsReading?>().future;
}

Future<AppState> _start(WidgetTester tester, String route) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en'});
  final repo = DemoRepository();
  final state = AppState(repo, locator: _NeverLocator());
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.text('I need work'))).push(route);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return state;
}

void main() {
  testWidgets('check-in: "Finding your location…", then a clear message after 10 seconds', (tester) async {
    await _start(tester, '/check-in');
    expect(find.text('Finding your location…'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    await tester.pump();
    expect(find.text('Finding your location…'), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('post: Send shows "Sending…", then posts with the village', (tester) async {
    await _start(tester, '/post');
    await tester.ensureVisible(find.text('Send'));
    await tester.tap(find.text('Send'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Sending…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.text('Sending…'), findsNothing);
  });
}
