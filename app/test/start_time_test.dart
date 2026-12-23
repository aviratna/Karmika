// Item 6: start-time choice on the post screen.
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/errors.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/main.dart';
import 'package:kaam_mitra/screens/s05_post_need.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends DemoRepository {
  JobRequest? posted;
  bool refuse = false;
  @override
  Future<String> postJob(JobRequest request, {reading}) async {
    if (refuse) throw KmError(KmProblem.wrongTime, 'start time must be in the future');
    posted = request;
    return 'job-new';
  }
}

Future<_Repo> _post(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en'});
  final repo = _Repo();
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  await tester.binding.setSurfaceSize(const Size(400, 1400));
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.text('I need work'))).push('/post');
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  test('times come from the setting, earliest first; bad entries ignored', () {
    expect(startTimes(['14:00', '07:00', 'x', '09:00'], '08:00'), ['07:00', '09:00', '14:00']);
    expect(startTimes([], '08:00'), ['08:00']);
  });

  test('today: only times not yet passed', () {
    final times = ['07:00', '08:00', '09:00', '14:00'];
    expect(timesStillOpen(times, DateTime(2026, 1, 1, 8, 30)), ['09:00', '14:00']);
    expect(timesStillOpen(times, DateTime(2026, 1, 1, 15, 0)), isEmpty);
  });

  testWidgets('the farmer picks a start time and it is sent', (tester) async {
    final repo = await _post(tester);
    expect(find.text('Start time'), findsOneWidget);
    await tester.tap(find.text('2 in the afternoon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(repo.posted!.startTime, '14:00');
  });

  testWidgets('a time the server refuses shows a clear message', (tester) async {
    final repo = await _post(tester);
    repo.refuse = true;
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('That time has passed. Choose a later time or another day.'), findsOneWidget);
  });
}
