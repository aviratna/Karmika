// Item 4: location never hangs a screen.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/location.dart';

void main() {
  test('a reading that never comes gives null after the limit', () async {
    final never = Completer<GpsReading?>();
    final r = await readWithin(() => never.future, limit: const Duration(milliseconds: 50));
    expect(r, isNull);
  });

  test('a reading that throws (permission refused) gives null', () async {
    final r = await readWithin(() async => throw StateError('no permission'));
    expect(r, isNull);
  });

  test('a reading in time is used', () async {
    final r = await readWithin(() async => GpsReading(lat: 1, lng: 2, accuracyM: 5, mocked: false));
    expect(r!.lat, 1);
  });

  test('the limit is about 10 seconds', () {
    expect(locationTimeout, const Duration(seconds: 10));
  });
}
