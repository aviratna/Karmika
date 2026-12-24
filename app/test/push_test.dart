// Step 8: phone alerts on the phone side.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/core/push.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePush implements Push {
  final foregroundC = StreamController<PushMessage>.broadcast();
  final openedC = StreamController<String>.broadcast();
  bool deleted = false;
  @override
  Future<String?> token() async => 'phone-token-1';
  @override
  Stream<String> get tokenChanges => const Stream.empty();
  @override
  Stream<PushMessage> get foreground => foregroundC.stream;
  @override
  Stream<String> get opened => openedC.stream;
  @override
  Future<String?> initialRoute() async => null;
  @override
  Future<void> deleteToken() async => deleted = true;
}

Future<(DemoRepository, AppState, _FakePush)> _app(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(
      {'flutter.language': 'en', 'flutter.work_types_asked': true, 'flutter.home_role': 'worker'});
  final repo = DemoRepository();
  final push = _FakePush();
  final state = AppState(repo, push: push);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.binding.setSurfaceSize(const Size(400, 900));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return (repo, state, push);
}

void main() {
  testWidgets('the phone registers at login and is forgotten at log-out', (tester) async {
    final (repo, state, push) = await _app(tester);
    expect(repo.pushTokens, {'phone-token-1'});
    await tester.runAsync(state.logout);
    expect(repo.pushTokens, isEmpty, reason: 'the next person on a shared phone gets no alerts');
    expect(push.deleted, isTrue);
  });

  testWidgets('tapping an alert opens its screen', (tester) async {
    final (_, _, push) = await _app(tester);
    push.openedC.add('/my-work');
    await tester.pumpAndSettle();
    expect(find.text('My work'), findsWidgets);
  });

  testWidgets('an alert while the app is open shows at the top with Open', (tester) async {
    final (_, _, push) = await _app(tester);
    push.foregroundC.add(const PushMessage(title: 'New work: Cotton', body: '₹400 a day', route: '/my-work'));
    await tester.pumpAndSettle();
    expect(find.text('New work: Cotton'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('My work'), findsWidgets);
  });

  test('only the app\'s own screens open from an alert', () {
    expect(safeRoute('/alert?job=abc'), '/alert?job=abc');
    expect(safeRoute('/ride-track?job=1'), '/ride-track?job=1');
    expect(safeRoute('https://example.com'), isNull);
    expect(safeRoute('//example.com/alert'), isNull);
    expect(safeRoute('/eshram'), isNull);
    expect(safeRoute(42), isNull);
  });

  test('the send-push function has the same alert texts as the app', () {
    final copy = jsonDecode(File('../supabase/functions/send-push/texts.json').readAsStringSync()) as Map;
    for (final lang in ['mr', 'hi', 'en']) {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map;
      for (final e in arb.entries.where((e) => (e.key as String).startsWith('push'))) {
        expect((copy[lang] as Map)[e.key], e.value,
            reason: '$lang ${e.key}: run python3 supabase/tools/make_push_texts.py');
      }
    }
  });
}
