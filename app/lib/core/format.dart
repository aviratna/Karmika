import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Number and date helpers. Marathi shows times, dates and distances in
/// Marathi digits (१२३); money, codes and phone numbers stay 0-9 so they
/// match the number pad. Which digits a language uses is set in its
/// translation file (`localDigits`).
extension KmFormat on L {
  String digits(Object value) {
    final s = value.toString();
    if (localDigits.length != 10) return s;
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final d = int.tryParse(ch);
      b.write(d == null ? ch : localDigits[d]);
    }
    return b.toString();
  }

  /// Distance like 3 or 1.5 (no trailing .0).
  String km(double value) =>
      digits(value == value.roundToDouble() ? value.toInt() : value);

  String money(int rupees) => '₹${_groupIndian(rupees)}';

  String dayWord(int dayOffset) => switch (dayOffset) {
        0 => dayToday,
        1 => dayTomorrow,
        _ => dayAfter,
      };

  /// "उद्या, सकाळी ८ वाजता" style.
  String when(DateTime date, int hour, int minute) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final offset = DateTime(date.year, date.month, date.day).difference(today).inDays;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final clock = minute == 0 ? digits(h12) : digits('$h12:${minute.toString().padLeft(2, '0')}');
    final time = hour < 12
        ? timeMorning(clock)
        : hour < 17
            ? timeAfternoon(clock)
            : timeEvening(clock);
    final day = offset >= 0 && offset <= 2 ? dayWord(offset) : digits('${date.day}/${date.month}');
    return whenAt(day, time);
  }
}

String _groupIndian(int n) {
  final s = n.abs().toString();
  if (s.length <= 3) return n < 0 ? '-$s' : s;
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${n < 0 ? '-' : ''}${parts.join(',')},$last3';
}

/// English strings, used for the small English line under Marathi/Hindi text.
L english() => lookupL(const Locale('en'));
