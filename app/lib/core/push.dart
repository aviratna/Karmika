import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// An alert that arrived while the app was open.
class PushMessage {
  const PushMessage({required this.title, required this.body, required this.route});
  final String title;
  final String body;
  final String route;
}

/// Phone alerts (push notifications). The server sends them (send-push);
/// the phone only gives its token and opens the right screen on a tap.
abstract class Push {
  /// The phone's alert token, asking the person once for permission.
  /// Null when alerts are off or not allowed.
  Future<String?> token();

  /// A new token (Firebase changes them now and then).
  Stream<String> get tokenChanges;

  /// Alerts that arrive while the app is open.
  Stream<PushMessage> get foreground;

  /// Screens to open when an alert is tapped while the app runs.
  Stream<String> get opened;

  /// The screen to open when the app was started by tapping an alert.
  Future<String?> initialRoute();

  /// Forgets this phone's token (log-out on a shared phone).
  Future<void> deleteToken();
}

/// Only screens of this app open from an alert, whatever an alert says.
String? safeRoute(Object? route) {
  if (route is! String || !route.startsWith('/') || route.startsWith('//')) return null;
  const allowed = ['/alert', '/my-work', '/my-posts', '/responses', '/check-in', '/driver', '/ride-track', '/home'];
  final path = Uri.tryParse(route)?.path;
  return allowed.contains(path) ? route : null;
}

/// No alerts: the web preview, tests, and builds without Firebase.
class NoPush implements Push {
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get tokenChanges => const Stream.empty();
  @override
  Stream<PushMessage> get foreground => const Stream.empty();
  @override
  Stream<String> get opened => const Stream.empty();
  @override
  Future<String?> initialRoute() async => null;
  @override
  Future<void> deleteToken() async {}
}

/// Firebase Cloud Messaging. The Firebase app's public values are given
/// when the app is built (see docs/ALERTS.md):
///
///     --dart-define=FIREBASE_API_KEY=... --dart-define=FIREBASE_APP_ID=...
///     --dart-define=FIREBASE_SENDER_ID=... --dart-define=FIREBASE_PROJECT_ID=...
class FirebasePush implements Push {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _senderId = String.fromEnvironment('FIREBASE_SENDER_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');

  static bool get configured =>
      !kIsWeb && _apiKey.isNotEmpty && _appId.isNotEmpty && _senderId.isNotEmpty && _projectId.isNotEmpty;

  Future<void>? _ready;
  Future<void> _init() => _ready ??= Firebase.initializeApp(
        options: const FirebaseOptions(
            apiKey: _apiKey, appId: _appId, messagingSenderId: _senderId, projectId: _projectId),
      );

  FirebaseMessaging get _fm => FirebaseMessaging.instance;

  @override
  Future<String?> token() async {
    await _init();
    final s = await _fm.requestPermission();
    if (s.authorizationStatus == AuthorizationStatus.denied) return null;
    // The token API is the default; the newer register() needs registration
    // by Firebase Installation ID switched on in the app, which we don't use.
    // ignore: deprecated_member_use
    return _fm.getToken();
  }

  @override
  Stream<String> get tokenChanges =>
      // ignore: deprecated_member_use
      Stream.fromFuture(_init()).asyncExpand((_) => _fm.onTokenRefresh);

  @override
  Stream<PushMessage> get foreground => Stream.fromFuture(_init()).asyncExpand((_) => FirebaseMessaging.onMessage
      .map((m) => (m, safeRoute(m.data['route'])))
      .where((x) => x.$2 != null && x.$1.notification != null)
      .map((x) => PushMessage(
          title: x.$1.notification!.title ?? '', body: x.$1.notification!.body ?? '', route: x.$2!)));

  @override
  Stream<String> get opened => Stream.fromFuture(_init()).asyncExpand((_) => FirebaseMessaging.onMessageOpenedApp
      .map((m) => safeRoute(m.data['route']))
      .where((r) => r != null)
      .cast<String>());

  @override
  Future<String?> initialRoute() async {
    await _init();
    return safeRoute((await _fm.getInitialMessage())?.data['route']);
  }

  @override
  Future<void> deleteToken() async {
    await _init();
    // The token API is the default; the newer register() needs registration
    // by Firebase Installation ID switched on in the app, which we don't use.
    // ignore: deprecated_member_use
    await _fm.deleteToken();
  }
}
