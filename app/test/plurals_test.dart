import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/l10n/app_localizations_en.dart';
import 'package:kaam_mitra/l10n/app_localizations_mr.dart';

void main() {
  test('1 worker, 1 place: singular in English', () {
    final t = LEn();
    expect(t.placesLeft('1', 1), '1 place left');
    expect(t.placesLeft('3', 3), '3 places left');
    expect(t.stopWorkers('1', 1), '1 worker');
    expect(t.stopWorkers('4', 4), '4 workers');
    expect(t.jobWorkSub('Cotton', '1', 1), contains('1 worker needed'));
    expect(t.vehicleSeatsUpTo('1', 1), 'up to 1 person');
  });

  test('Marathi English line is singular too', () {
    expect(LMr().jobWorkSub('Cotton', '१', 1), contains('१ worker needed'));
  });
}
