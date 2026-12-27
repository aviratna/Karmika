import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/settings.dart';
import 'location.dart';
import 'push.dart';
import 'voice.dart';

/// App-wide state: chosen language, rule settings and the list of work types.
/// The home screen's tabs.
/// Home tabs. [driver] shows only while vehicles are switched on.
enum HomeRole { worker, employer, contractor, driver }

class AppState extends ChangeNotifier {
  AppState(this.repo, {Locator? locator, Voice? voice, Push? push})
      : locator = locator ?? DemoLocator(),
        voice = voice ?? FakeVoice(),
        push = push ?? NoPush() {
    _tokenSub = this.push.tokenChanges.listen((t) {
      if (profile != null) unawaited(_savePushToken(t));
    });
    repo.onVillagesSeen = (found) {
      rememberVillages(found);
      notifyListeners();
    };
    repo.onPendingChanged = _pendingChanged;
  }

  // ---- actions kept on the phone without internet (step 7) ----

  Timer? _sendTimer;
  AppLifecycleListener? _lifecycle;

  /// How many work-day actions are waiting for a signal.
  int get pendingCount => repo.pendingCount;

  void _pendingChanged() {
    if (repo.pendingCount > 0) {
      // Try again every 30 seconds, and whenever the app comes back.
      _sendTimer ??= Timer.periodic(const Duration(seconds: 30), (_) => sendPending());
      _lifecycle ??= AppLifecycleListener(onResume: sendPending);
    } else {
      _sendTimer?.cancel();
      _sendTimer = null;
      _lifecycle?.dispose();
      _lifecycle = null;
    }
    notifyListeners();
  }

  Future<void> sendPending() async {
    await repo.sendPending();
  }

  @override
  void dispose() {
    _sendTimer?.cancel();
    _lifecycle?.dispose();
    _tokenSub?.cancel();
    super.dispose();
  }

  /// "Speak to type" for text boxes.
  final Voice voice;

  /// Phone alerts (step 8). [NoPush] on the web and in tests.
  final Push push;
  StreamSubscription<String>? _tokenSub;
  String? _pushToken;

  /// Registers this phone for alerts for the logged-in person. Never
  /// blocks or fails a screen: without signal it is tried at next start.
  Future<void> registerPush() async {
    if (profile == null) return;
    try {
      final t = await push.token().timeout(const Duration(seconds: 20));
      if (t != null) await _savePushToken(t);
    } catch (_) {}
  }

  Future<void> _savePushToken(String t) async {
    try {
      await repo.savePushToken(t);
      _pushToken = t;
    } catch (_) {}
  }

  final Repository repo;

  /// Reads the phone's GPS (only at check-in, start of work and posting).
  final Locator locator;

  static const supportedLanguages = ['mr', 'hi', 'en'];
  static const _langKey = 'language';
  static const _alertTypesKey = 'alert_work_types';

  /// Null when the device refuses local storage; choices then last only
  /// until the app is closed.
  SharedPreferences? _prefs;

  /// The person agreed (once) that speak-to-type sends their voice to the
  /// speech service.
  bool voiceAgreed = false;
  static const _voiceKey = 'voice_agreed';

  /// Set once the worker has seen the work-type step (picked or skipped).
  static const _workTypesAskedKey = 'work_types_asked';
  static const _homeRoleKey = 'home_role';

  /// Which tab home shows: worker, employer or contractor (मुकादम, who
  /// brings a group of workers). Remembered on the phone.
  HomeRole get homeRole => _homeRole ??=
      HomeRole.values.firstWhere((r) => r.name == _prefs?.getString(_homeRoleKey), orElse: () => HomeRole.worker);
  HomeRole? _homeRole;

  Future<void> setHomeRole(HomeRole role) async {
    _homeRole = role;
    notifyListeners();
    await _prefs?.setString(_homeRoleKey, role.name);
  }


  /// "I need work" asks for work types the first time only.
  bool get workTypesAsked => alertWorkTypes.isNotEmpty || (_prefs?.getBool(_workTypesAskedKey) ?? false);

  Future<void> markWorkTypesAsked() async {
    await _prefs?.setBool(_workTypesAskedKey, true);
    notifyListeners();
  }

  /// The kind of work this farmer asked for last time (post screen).
  static const _lastWorkKey = 'last_work_type';

  String? get lastWorkType => _prefs?.getString(_lastWorkKey);

  Future<void> rememberLastWorkType(String id) async {
    if (id == WorkType.otherId) return; // "Other work" is never pre-selected
    await _prefs?.setString(_lastWorkKey, id);
  }

  /// The work type the post screen starts with: the farmer's last one,
  /// else the first farm work. Never "Other work".
  String defaultPostWorkType() => pickDefaultWorkType(workTypes, lastWorkType);

  Future<void> agreeToVoice() async {
    voiceAgreed = true;
    await _prefs?.setBool(_voiceKey, true);
  }
  String? _language;
  late Settings settings;
  List<WorkType> workTypes = const [];
  List<Village> villages = const [];
  Set<String> alertWorkTypes = {};

  /// The logged-in person, or null before login.
  UserProfile? profile;
  bool get loggedIn => profile != null;
  bool get signedUp => (profile?.name ?? '').isNotEmpty && (profile?.hasVillage ?? false);

  /// Null until the person picks a language on screen 1.
  String? get language => _language;
  Locale get locale => Locale(_language ?? 'mr');
  String get lang => _language ?? 'mr';

  Future<void> load() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
    _language = _prefs?.getString(_langKey);
    alertWorkTypes = (_prefs?.getStringList(_alertTypesKey) ?? const []).toSet();
    voiceAgreed = _prefs?.getBool(_voiceKey) ?? false;
    settings = await repo.loadSettings();
    workTypes = await repo.loadWorkTypes();
    // Keep names already looked up (a profile loaded before this).
    rememberVillages(await repo.loadVillages());
    try {
      profile = await repo.myProfile();
      if (profile != null) {
        await _loadAlertTypes();
        unawaited(registerPush());
      }
    } catch (_) {
      // No internet at start-up: the saved login still works; screens retry.
    }
    // Actions kept from last time (the phone was switched off offline).
    _pendingChanged();
    unawaited(sendPending());
  }

  Future<void> _loadAlertTypes() async {
    final server = await repo.loadAlertWorkTypes();
    if (server.isNotEmpty) {
      alertWorkTypes = server;
      await _prefs?.setStringList(_alertTypesKey, server.toList());
    }
  }

  /// Where the app opens: language → login → sign-up → home.
  String get startRoute => language == null
      ? '/language'
      : !loggedIn
          ? '/login'
          : (profile?.villageGone ?? false) && (profile?.name ?? '').isNotEmpty
              ? '/signup?edit=1'
              : !signedUp
                  ? '/signup'
                  : '/home';

  Future<bool> verifyOtp(String phone, String code) async {
    final ok = await repo.verifyOtp(phone, code);
    if (ok) {
      profile = await repo.myProfile();
      await _loadAlertTypes();
      unawaited(registerPush());
    }
    notifyListeners();
    return ok;
  }

  Future<void> saveProfile(UserProfile p) async {
    final first = profile == null;
    await repo.saveProfile(p);
    profile = p;
    if (first) unawaited(registerPush());
    notifyListeners();
  }

  /// Logs out. Phones are often shared in a family, so everything about
  /// this person kept on the phone goes too (work types, last work asked
  /// for, voice consent, cached profile and jobs); the next person starts
  /// clean. Only the language stays.
  Future<void> logout() async {
    try {
      await _forgetPush();
      await repo.logout();
    } finally {
      await _forgetPerson();
    }
  }

  /// Deletes the account on the server and everything kept on this phone.
  Future<void> deleteAccount() async {
    await _forgetPush();
    await repo.deleteAccount();
    await _forgetPerson();
  }

  /// A shared phone: the next person must not get this person's alerts.
  Future<void> _forgetPush() async {
    final t = _pushToken;
    _pushToken = null;
    try {
      if (t != null) await repo.forgetPushToken(t).timeout(const Duration(seconds: 5));
    } catch (_) {}
    try {
      await push.deleteToken().timeout(const Duration(seconds: 5));
    } catch (_) {}
  }

  Future<void> _forgetPerson() async {
    profile = null;
    alertWorkTypes = {};
    voiceAgreed = false;
    _homeRole = null;
    repo.focusJobId = null;
    for (final k in [_alertTypesKey, _workTypesAskedKey, _lastWorkKey, _voiceKey, _homeRoleKey]) {
      await _prefs?.remove(k);
    }
    notifyListeners();
  }

  /// Village name in the chosen language. Sample data passes a ready
  /// name instead of an id; that is shown as it is.
  String villageName(String? id) {
    if (id == null) return '';
    for (final v in villages) {
      if (v.id == id) return v.name(lang);
    }
    return ''; // never show the id; the name comes once it is looked up
  }

  Future<void> setLanguage(String code) async {
    assert(supportedLanguages.contains(code));
    _language = code;
    await _prefs?.setString(_langKey, code);
    notifyListeners();
  }

  Future<void> setAlertWorkTypes(Set<String> ids) async {
    alertWorkTypes = {...ids};
    await _prefs?.setBool(_workTypesAskedKey, true);
    await _prefs?.setStringList(_alertTypesKey, alertWorkTypes.toList());
    await repo.saveAlertWorkTypes(alertWorkTypes);
    notifyListeners();
  }

  /// The work's name in the chosen language; for "Other work" the
  /// farmer's own words.
  String workName(String id, [String? title, bool short = false]) {
    if ((title ?? '').trim().isNotEmpty) return title!.trim();
    final w = workType(id);
    if (w == null) return '';
    return short ? w.shortName(lang) : w.name(lang);
  }

  /// Remembers villages seen in searches so their names show later.
  void rememberVillages(Iterable<Village> found) {
    final known = {for (final v in villages) v.id};
    final extra = found.where((v) => !known.contains(v.id)).toList();
    if (extra.isNotEmpty) villages = [...villages, ...extra];
  }

  WorkType? workType(String id) {
    for (final w in workTypes) {
      if (w.id == id) return w;
    }
    return null;
  }
}

/// See [AppState.defaultPostWorkType].
String pickDefaultWorkType(List<WorkType> types, String? last) {
  bool usable(WorkType w) => !w.isOther && w.category == 'daily';
  for (final w in types) {
    if (w.id == last && usable(w)) return w.id;
  }
  for (final w in types) {
    if (usable(w) && w.group == 'farm') return w.id;
  }
  for (final w in types) {
    if (usable(w)) return w.id;
  }
  return types.isEmpty ? WorkType.otherId : types.first.id;
}
