// Item 10: until alerts and SMS exist, no text says a message was sent.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final promise = RegExp(r'has been told|have been told|been told|is told at once|workers told|alert right away|'
      r'We will send you|We will tell you|sent by SMS|कळवले|बता दिया|बताया जाएगा|SMS ने पाठवली|SMS से भेजी',
      caseSensitive: false);

  for (final lang in ['en', 'mr', 'hi']) {
    test('$lang: no text promises a message was sent', () {
      final arb = jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map<String, dynamic>;
      final bad = {
        for (final e in arb.entries)
          if (!e.key.startsWith('@') && e.value is String && promise.hasMatch(e.value as String)) e.key: e.value
      };
      expect(bad, isEmpty);
    });
  }

  test('the new wording is used', () {
    final en = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map<String, dynamic>;
    expect(en['acceptedTitle'], 'Saved. The farmer will see it in the app.');
    expect(en['cancelledToldFarmer'], 'Cancelled. The farmer sees it on Who is coming.');
  });
}
