/// Kaam Mitra works in India time (IST, UTC+05:30, no summer time),
/// whatever time zone the phone is set to. A phone set to another zone (a
/// second-hand phone, a wrong setting) must still show "tomorrow 8 AM" as
/// 8 AM in Vidarbha, and post work for 8 AM in Vidarbha.
///
/// Times on screen are "India wall-clock" DateTimes: their year, month,
/// day, hour and minute are India's. Only use them for showing and for
/// comparing with [indiaNow]; send the server [fromIndia] instants.
library;

const indiaOffset = Duration(hours: 5, minutes: 30);

/// An instant (from the server or the phone clock) as India wall time.
DateTime toIndia(DateTime instant) {
  final u = instant.toUtc().add(indiaOffset);
  return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second, u.millisecond);
}

/// India wall time now.
DateTime indiaNow() => toIndia(DateTime.now());

/// India's date today (midnight).
DateTime indiaToday() {
  final n = indiaNow();
  return DateTime(n.year, n.month, n.day);
}

/// The instant (UTC) of an India wall-clock date and time.
DateTime fromIndia(int year, int month, int day, [int hour = 0, int minute = 0]) =>
    DateTime.utc(year, month, day, hour, minute).subtract(indiaOffset);
