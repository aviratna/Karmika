/// The rule numbers from BUILD_GUIDE.md section 5. They come from the
/// `settings` table so admins can change them without a new app release.
/// Screens must read rules through this class, never write the numbers in code.
class Settings {
  Settings(this._values);

  final Map<String, dynamic> _values;

  /// All values (read-only copy), e.g. to start a changed copy in tests.
  Map<String, dynamic> get values => Map.unmodifiable(_values);

  int integer(String key) {
    final v = _values[key];
    if (v is num) return v.toInt();
    throw StateError('Setting "$key" is missing or not a number');
  }

  bool flag(String key) => _values[key] == true;

  String text(String key) {
    final v = _values[key];
    if (v == null) throw StateError('Setting "$key" is missing');
    return v.toString();
  }

  List<String> list(String key) =>
      (_values[key] as List? ?? const []).map((e) => e.toString()).toList();
}
