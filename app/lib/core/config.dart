/// Which backend the app talks to.
///
/// The Supabase address and its publishable (public) key are given when the
/// app is built:
///
///     flutter build apk --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///                       --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
///
/// The publishable key is meant to be inside apps; the database access rules
/// decide what each person can see. Without these two values the app runs
/// on built-in sample data (the web preview and tests use this).
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static bool get useSupabase => supabaseUrl.isNotEmpty && supabaseKey.isNotEmpty;
}
