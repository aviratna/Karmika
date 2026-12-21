import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/core/id_checks.dart';
import 'package:kaam_mitra/core/start_code.dart';

void main() {
  group('start code', () {
    final now = DateTime.utc(2026, 12, 21, 8, 3);
    StartCode make({int len = 4, int mins = 10}) =>
        StartCode(secret: 'job-secret', length: len, windowMinutes: mins, graceWindows: 1, maxNew: 3);

    test('has the length from settings', () {
      expect(make().codeAt(now), hasLength(4));
      expect(make(len: 6).codeAt(now), hasLength(6));
    });

    test('farmer and worker phones agree, offline', () {
      final farmer = make(), worker = make();
      expect(worker.check(farmer.codeAt(now), now), isTrue);
    });

    test('changes every window, old code still OK for one grace window', () {
      final c = make();
      final code = c.codeAt(now);
      final later = now.add(const Duration(minutes: 10));
      expect(c.codeAt(later), isNot(code));
      expect(c.check(code, later), isTrue);
      expect(c.check(code, now.add(const Duration(minutes: 25))), isFalse);
    });

    test('fixed example (server must give the same code)', () {
      // HMAC-SHA256("job-secret", window 2996400 | salt 0) -> "8477".
      // Checked with a separate Python version of the same formula.
      expect(make().windowAt(now), 2996400);
      expect(make().codeAt(now), '8477');
    });

    test('"New code" codes are accepted', () {
      final c = make();
      expect(c.check(c.codeAt(now, salt: 2), now), isTrue);
    });

    test('another job secret gives a different code', () {
      final other = StartCode(secret: 'other', length: 4, windowMinutes: 10, graceWindows: 1, maxNew: 3);
      expect(other.codeAt(now) == make().codeAt(now) && other.codeAt(now.add(const Duration(minutes: 10))) == make().codeAt(now.add(const Duration(minutes: 10))), isFalse);
    });
  });

  group('Aadhaar look-alike check for e-Shram UAN', () {
    test('Verhoeff known values', () {
      expect(verhoeffValid('2363'), isTrue); // classic example: 236 + check 3
      expect(verhoeffValid('2364'), isFalse);
    });

    test('12 digits starting 2-9 with valid check digit looks like Aadhaar', () {
      // Build one: find the check digit for 23412341234x.
      final base = '23412341234';
      final full = List.generate(10, (d) => '$base$d').firstWhere(verhoeffValid);
      expect(looksLikeAadhaar(full), isTrue);
    });

    test('numbers starting with 0 or 1 never look like Aadhaar', () {
      expect(looksLikeAadhaar('012345678901'), isFalse);
      expect(looksLikeAadhaar('112345678901'), isFalse);
    });

    test('wrong length is not 12 digits', () {
      expect(isTwelveDigits('12345'), isFalse);
      expect(isTwelveDigits('123456789012'), isTrue);
    });
  });
}
