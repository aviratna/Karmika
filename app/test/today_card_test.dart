// Item 2: the "Your next work" card on home.
import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/app_state.dart';
import 'package:kaam_mitra/data/models.dart';
import 'package:kaam_mitra/data/repository.dart';
import 'package:kaam_mitra/data/settings.dart';
import 'package:kaam_mitra/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sample data with a chosen worker job and farmer job.
class _Repo extends DemoRepository {
  _Repo({this.work, this.job});
  MyWork? work;
  PostedJob? job;
  @override
  Future<MyWork?> myWork() async => work;
  @override
  Future<PostedJob?> myCurrentJob() async => job;
  @override
  Future<List<Responder>> responses(String jobId) async => [
        Responder(workerId: 'a', name: 'A', rating: 4, distanceKm: 1, jobsDone: 2, phone: '', status: ResponseStatus.accepted),
        Responder(workerId: 'b', name: 'B', rating: 4, distanceKm: 1, jobsDone: 2, phone: '', status: ResponseStatus.accepted),
      ];
}

MyWork _work({String status = 'filled', DateTime? checkedIn, ReceiptAnswer? answer}) => MyWork(
      jobId: 'j1',
      workTypeId: 'cotton',
      startsAt: DateTime.now().add(const Duration(hours: 2)),
      rate: 400,
      villageId: null,
      status: status,
      farmerId: 'f',
      farmerName: 'Ramesh',
      farmerRating: 4.5,
      farmerPhone: '9800000000',
      pinLat: 20.39,
      pinLng: 78.13,
      radiusM: 200,
      checkedInAt: checkedIn,
      receiptId: 'r1',
      receiptAnswer: answer,
    );

PostedJob _job() {
  final at = DateTime.now().add(const Duration(days: 1));
  return PostedJob(
      id: 'p1', workTypeId: 'cotton', workersNeeded: 5, date: DateTime(at.year, at.month, at.day),
      startHour: 8, startMinute: 0, rate: 400, village: '', startCodeSecret: '', status: 'open');
}

Future<void> _home(WidgetTester tester, _Repo repo, {bool vehicles = false}) async {
  SharedPreferences.setMockInitialValues({'flutter.language': 'en'});
  final state = AppState(repo);
  await tester.runAsync(() async {
    await repo.verifyOtp('+919800000000', '000000');
    await repo.saveProfile(UserProfile(phone: '+919800000000', name: 'Test', villageId: 'v1'));
    await state.load();
  });
  if (vehicles) state.settings = Settings({...state.settings.values, 'feature_vehicles': true});
  await tester.pumpWidget(ChangeNotifierProvider.value(value: state, child: KaamMitraApp(state: state)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('worker with a job: next work card with Check in and Call farmer', (tester) async {
    await _home(tester, _Repo(work: _work()));
    expect(find.textContaining('Your next work'), findsOneWidget);
    expect(find.text('Check in'), findsOneWidget);
    expect(find.bySemanticsLabel('Call farmer'), findsOneWidget);
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(find.text('Ask the farmer for the code'), findsNothing); // opened the check-in screen
    expect(find.textContaining('Check in'), findsWidgets);
  });

  testWidgets('after the farmer finishes: Confirm pay', (tester) async {
    await _home(tester, _Repo(work: _work(status: 'finished', checkedIn: DateTime.now())));
    expect(find.text('Confirm pay'), findsOneWidget);
    expect(find.text('Check in'), findsNothing);
  });

  testWidgets('pay confirmed: no card', (tester) async {
    await _home(tester, _Repo(work: _work(status: 'finished', answer: ReceiptAnswer.correct)));
    expect(find.textContaining('Your next work'), findsNothing);
  });

  testWidgets('farmer with a job: how many are coming and Who is coming', (tester) async {
    await _home(tester, _Repo(job: _job()));
    expect(find.text('2 of 5 coming'), findsOneWidget);
    expect(find.text('Who is coming?'), findsOneWidget);
  });

  testWidgets('no job: no card', (tester) async {
    await _home(tester, _Repo());
    expect(find.textContaining('Your next work'), findsNothing);
  });

  testWidgets('worker sees the pickup time once the driver accepted', (tester) async {
    final repo = _Repo(work: _work());
    final at = DateTime.now().add(const Duration(hours: 1));
    repo.demoRides['j1'] = JobRide(
        rideId: 'r', status: 'accepted', pickupAt: at, pickupVillageId: 'v1', pickupLabel: 'Bus stand',
        seats: 6, driverName: 'Suresh', vehicleType: 'pickup', vehicleNumber: 'MH32AB1234');
    await _home(tester, repo, vehicles: true);
    expect(find.textContaining('Vehicle: pickup'), findsOneWidget);
    expect(find.textContaining('Bus stand'), findsOneWidget);
    expect(find.textContaining('MH32AB1234'), findsOneWidget);
  });

  testWidgets('no pickup strip while the driver has not accepted', (tester) async {
    final repo = _Repo(work: _work());
    repo.demoRides['j1'] = JobRide(
        rideId: 'r', status: 'requested', pickupAt: DateTime.now(), seats: 6, driverName: 'Suresh',
        vehicleType: 'pickup', vehicleNumber: 'MH32AB1234');
    await _home(tester, repo, vehicles: true);
    expect(find.textContaining('Vehicle: pickup'), findsNothing);
  });
}
