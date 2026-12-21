import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/repository.dart';
import '../data/settings.dart';

/// App-wide state: chosen language, rule settings and the list of work types.
class AppState extends ChangeNotifier {
  AppState(this.repo);

  final Repository repo;

  static const supportedLanguages = ['mr', 'hi', 'en'];
  static const _langKey = 'language';
  static const _alertTypesKey = 'alert_work_types';

  /// Null when the device refuses local storage; choices then last only
  /// until the app is closed.
  SharedPreferences? _prefs;
  String? _language;
  late Settings settings;
  List<WorkType> workTypes = const [];
  List<Village> villages = const [];
  Set<String> alertWorkTypes = {};

  /// The logged-in person, or null before login.
  UserProfile? profile;
  bool get loggedIn => profile != null;
  bool get signedUp => (profile?.name ?? '').isNotEmpty && profile?.villageId != null;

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
    settings = await repo.loadSettings();
    workTypes = await repo.loadWorkTypes();
    villages = await repo.loadVillages();
    profile = await repo.myProfile();
  }

  /// Where the app opens: language → login → sign-up → home.
  String get startRoute => language == null
      ? '/language'
      : !loggedIn
          ? '/login'
          : !signedUp
              ? '/signup'
              : '/home';

  Future<bool> verifyOtp(String phone, String code) async {
    final ok = await repo.verifyOtp(phone, code);
    if (ok) profile = await repo.myProfile();
    notifyListeners();
    return ok;
  }

  Future<void> saveProfile(UserProfile p) async {
    await repo.saveProfile(p);
    profile = p;
    notifyListeners();
  }

  Future<void> logout() async {
    await repo.logout();
    profile = null;
    notifyListeners();
  }

  /// Deletes the account on the server and everything kept on this phone.
  Future<void> deleteAccount() async {
    await repo.deleteAccount();
    profile = null;
    alertWorkTypes = {};
    await _prefs?.remove(_alertTypesKey);
    notifyListeners();
  }

  String villageName(String? id) {
    for (final v in villages) {
      if (v.id == id) return v.name;
    }
    return '';
  }

  Future<void> setLanguage(String code) async {
    assert(supportedLanguages.contains(code));
    _language = code;
    await _prefs?.setString(_langKey, code);
    notifyListeners();
  }

  Future<void> setAlertWorkTypes(Set<String> ids) async {
    alertWorkTypes = {...ids};
    await _prefs?.setStringList(_alertTypesKey, alertWorkTypes.toList());
    await repo.saveAlertWorkTypes(alertWorkTypes);
    notifyListeners();
  }

  WorkType? workType(String id) {
    for (final w in workTypes) {
      if (w.id == id) return w;
    }
    return null;
  }
}
