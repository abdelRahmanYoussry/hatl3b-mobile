/// Supabase connection settings, passed at build time:
///
/// ```
/// flutter run --dart-define-from-file=env/dev.json
/// ```
///
/// `env/*.json` is git-ignored; copy `env/example.json` to create one.
/// Only the public publishable (anon) key belongs here, never the service_role key.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// False when the app is built without an env file; the app then keeps
  /// running on the local offline repos.
  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
