import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A work-day action made without internet, kept on the phone until it can
/// be sent. [at] is when the person pressed the button; the server checks
/// it (BUILD_GUIDE.md section 2, rule 8: "save locally, sync later").
class PendingAction {
  PendingAction({required this.fn, required this.jobId, required this.at, required this.args});

  /// The server function: check_in, start_work, mark_attendance,
  /// confirm_attendance or finish_work.
  final String fn;
  final String jobId;
  final DateTime at;
  final Map<String, dynamic> args;

  Map<String, dynamic> toJson() => {'fn': fn, 'job': jobId, 'at': at.toUtc().toIso8601String(), 'args': args};

  factory PendingAction.fromJson(Map<String, dynamic> j) => PendingAction(
        fn: j['fn'] as String,
        jobId: j['job'] as String,
        at: DateTime.parse(j['at'] as String).toLocal(),
        args: (j['args'] as Map).cast<String, dynamic>(),
      );
}

/// What the phone keeps for working without internet: the last answers of
/// a few server calls (today's work, the start-code secret, settings) and
/// the actions waiting to be sent. Only work-day data; cleared on logout.
class OfflineStore {
  OfflineStore([this._prefs]);

  /// Null when the phone refuses local storage: then nothing survives a
  /// restart, but the app still works while it is open.
  final SharedPreferences? _prefs;
  final _memory = <String, String>{};

  static const _prefix = 'offline.';
  static const _pendingKey = 'offline.pending';
  static const _refusedKey = 'offline.refused';

  static Future<OfflineStore> open() async {
    try {
      return OfflineStore(await SharedPreferences.getInstance());
    } catch (_) {
      return OfflineStore();
    }
  }

  String? _get(String key) => _prefs?.getString(key) ?? _memory[key];

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      _memory.remove(key);
      await _prefs?.remove(key);
    } else {
      _memory[key] = value;
      await _prefs?.setString(key, value);
    }
  }

  /// The last answer saved under [key], or null.
  dynamic read(String key) {
    final s = _get('$_prefix$key');
    return s == null ? null : jsonDecode(s);
  }

  Future<void> write(String key, Object? json) => _set('$_prefix$key', json == null ? null : jsonEncode(json));

  // ---- actions waiting to be sent, oldest first ----

  List<PendingAction> get pending {
    final s = _get(_pendingKey);
    if (s == null) return [];
    return (jsonDecode(s) as List).map((e) => PendingAction.fromJson((e as Map).cast<String, dynamic>())).toList();
  }

  Future<void> _savePending(List<PendingAction> list) =>
      _set(_pendingKey, list.isEmpty ? null : jsonEncode(list.map((a) => a.toJson()).toList()));

  Future<void> add(PendingAction a) => _savePending([...pending, a]);

  Future<void> removeFirst() async {
    final list = pending;
    if (list.isNotEmpty) await _savePending(list.sublist(1));
  }

  PendingAction? pendingFor(String fn, String jobId) {
    for (final a in pending) {
      if (a.fn == fn && a.jobId == jobId) return a;
    }
    return null;
  }

  // ---- check-ins the server refused when they were finally sent ----

  Map<String, String> get _refused =>
      ((read(_refusedKey.substring(_prefix.length)) as Map?) ?? const {}).cast<String, String>();

  String? refusedCheckIn(String jobId) => _refused[jobId];

  Future<void> setRefusedCheckIn(String jobId, String? result) {
    final m = Map<String, String>.from(_refused);
    if (result == null) {
      m.remove(jobId);
    } else {
      m[jobId] = result;
    }
    return write(_refusedKey.substring(_prefix.length), m.isEmpty ? null : m);
  }

  /// On logout or account deletion: nothing of this person stays on the phone.
  Future<void> clear() async {
    final keys = {..._memory.keys, ...?_prefs?.getKeys()}.where((k) => k.startsWith(_prefix)).toList();
    for (final k in keys) {
      await _set(k, null);
    }
  }
}
