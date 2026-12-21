import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// The farmer's start code (screen 20) and the worker's check (screen 21).
///
/// The code is worked out from a secret that belongs to the job and the
/// current time window, like the codes of a bank's security app. Both phones
/// get the same secret when the worker accepts the job, so the worker's phone
/// can check the code even with no internet. The server checks it again when
/// the check-in is sent.
///
/// Length, window and grace come from the settings table.
class StartCode {
  StartCode({
    required this.secret,
    required this.length,
    required this.windowMinutes,
    required this.graceWindows,
    required this.maxNew,
  });

  final String secret;
  final int length;
  final int windowMinutes;

  /// How many earlier windows still count, so a code read out just before it
  /// changes is not refused.
  final int graceWindows;

  /// How many times the farmer may press "New code" in one window.
  final int maxNew;

  int windowAt(DateTime t) =>
      t.toUtc().millisecondsSinceEpoch ~/ (windowMinutes * 60 * 1000);

  String codeForWindow(int window, {int salt = 0}) {
    // Two 64-bit big-endian numbers, written as 32-bit halves so the result
    // is the same on Android and in web browsers.
    const two32 = 4294967296;
    final msg = ByteData(16)
      ..setUint32(0, window ~/ two32)
      ..setUint32(4, window % two32)
      ..setUint32(8, salt ~/ two32)
      ..setUint32(12, salt % two32);
    final mac = Hmac(sha256, utf8.encode(secret)).convert(msg.buffer.asUint8List()).bytes;
    // Same truncation idea as standard one-time passwords (RFC 4226).
    final offset = mac.last & 0x0f;
    final bin = ((mac[offset] & 0x7f) << 24) |
        (mac[offset + 1] << 16) |
        (mac[offset + 2] << 8) |
        mac[offset + 3];
    var mod = 1;
    for (var i = 0; i < length; i++) {
      mod *= 10;
    }
    return (bin % mod).toString().padLeft(length, '0');
  }

  /// [salt] changes when the farmer taps "New code" inside one window.
  String codeAt(DateTime t, {int salt = 0}) => codeForWindow(windowAt(t), salt: salt);

  /// True if [code] is right now or in the grace window. Also accepts codes
  /// made with a "New code" salt up to [maxNew].
  bool check(String code, DateTime t) {
    final w = windowAt(t);
    for (var back = 0; back <= graceWindows; back++) {
      for (var s = 0; s <= maxNew; s++) {
        if (codeForWindow(w - back, salt: s) == code) return true;
      }
    }
    return false;
  }

  /// When the current code stops being shown.
  DateTime nextChange(DateTime t) => DateTime.fromMillisecondsSinceEpoch(
      (windowAt(t) + 1) * windowMinutes * 60 * 1000,
      isUtc: true).toLocal();
}
