import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _start(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final state = AppState(DemoRepository());
  await tester.runAsync(state.load);
  await tester.pumpWidget(ChangeNotifierProvider.value(
      value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('first launch shows the language screen', (tester) async {
    await _start(tester, {});
    expect(find.text('तुमची भाषा निवडा'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing Hindi opens home in Hindi', (tester) async {
    final state = await _start(tester, {});
    await tester.tap(find.text('हिंदी'));
    await tester.pumpAndSettle();
    expect(state.language, 'hi');
    expect(find.text('मुझे काम चाहिए'), findsOneWidget);
  });

  testWidgets('rule numbers come from settings', (tester) async {
    final state = await _start(tester, {'flutter.language': 'mr'});
    expect(state.settings.integer('workers_max'), 50);
    expect(state.settings.integer('post_rate_step'), 50);
    expect(find.text('मला काम पाहिजे'), findsOneWidget);
  });
}
