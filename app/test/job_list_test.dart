// Item 3: "I need work" shows every job near the worker, one at a time.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _home(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en', ...prefs});
  final repo = DemoRepository();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  test('places left = needed - taken', () {
    final j = JobOffer(
        id: 'x', workTypeId: 'cotton', workersNeeded: 5, workersTaken: 2, date: DateTime(2026), startHour: 8,
        startMinute: 0, rate: 400, village: '', distanceKm: 1, farmerName: '', farmerRating: 0, farmerPhone: '');
    expect(j.placesLeft, 3);
  });

  testWidgets('first time: work-type step, "Show all work" opens the job list', (tester) async {
    final state = await _home(tester, {});
    expect(state.workTypesAsked, isFalse);
    await tester.tap(find.text('I need work'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Show all work'));
    await tester.tap(find.text('Show all work'));
    await tester.pumpAndSettle();
    expect(state.workTypesAsked, isTrue);
    expect(find.text('Work 1 of 2'), findsOneWidget);
  });

  testWidgets('job list: places left, Next, and No moves on', (tester) async {
    await _home(tester, {'flutter.work_types_asked': true});
    await tester.tap(find.text('I need work'));
    await tester.pumpAndSettle();
    expect(find.text('Work 1 of 2'), findsOneWidget);
    expect(find.text('3 places left'), findsOneWidget);
    await tester.ensureVisible(find.text('Next work'));
    await tester.tap(find.text('Next work'));
    await tester.pumpAndSettle();
    expect(find.text('Work 2 of 2'), findsOneWidget);
    expect(find.text('2 places left'), findsOneWidget);
    await tester.ensureVisible(find.text('No'));
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    // One job left: no counter, no Next, still on the list screen.
    expect(find.text('3 places left'), findsOneWidget);
    expect(find.text('Next work'), findsNothing);
  });
}
