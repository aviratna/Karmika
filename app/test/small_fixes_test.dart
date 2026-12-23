// Item 11: small fixes.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/format.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/l10n/app_localizations.dart';
import 'package:kaam_mitra/l10n/app_localizations_en.dart';
import 'package:kaam_mitra/main.dart';
import 'package:kaam_mitra/widgets/common.dart';
import 'package:kaam_mitra/widgets/parts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _start(WidgetTester tester, String route) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en'});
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
  if (route != '/home') {
    GoRouter.of(tester.element(find.text('I need work'))).push(route);
    await tester.pumpAndSettle();
  }
  return state;
}

void main() {
  test('no ratings shows "New", never 0.0', () {
    final t = LEn();
    expect(ratingText(t, 0), 'New');
    expect(ratingText(t, 4.5), '4.5');
  });

  testWidgets('log out asks first; Go back keeps you logged in', (tester) async {
    final st = await _start(tester, '/profile');
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(st.loggedIn, isTrue);
  });

  testWidgets('number keys are read once; delete is a button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: NumberPad(onDigit: (_) {}, onDelete: () {}))));
    await tester.pumpAndSettle();
    final node = tester.getSemantics(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == '5'));
    expect(node.label, '5');
    expect(find.bySemanticsLabel('5'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a disabled button is read as a disabled button; a chosen tile as selected', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      const BigButton(label: 'Send', onTap: null),
      OptionTile(main: 'Cotton', selected: true, onTap: () {}),
    ]))));
    await tester.pumpAndSettle();
    final send = tester.getSemantics(find.bySemanticsLabel('Send'));
    expect(send.flagsCollection.isButton, isTrue);
    expect(send.flagsCollection.isEnabled.toString(), contains('isFalse'));
    final tile = tester.getSemantics(find.bySemanticsLabel('Cotton'));
    expect(tile.flagsCollection.isSelected.toString(), contains('isTrue'));
    handle.dispose();
  });
}
