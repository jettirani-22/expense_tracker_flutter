/// Example Supabase Configuration Template
///
/// Copy or rename this file to `supabase_config.dart` and populate it with
/// your own Supabase project credentials.
///
/// NOTICE: `supabase_config.dart` is ignored by Git in `.gitignore` to keep
/// your local credentials private and out of public repositories.
class SupabaseConfig {
  SupabaseConfig._();

  /// Your Supabase Project URL or Project Reference ID
  /// Example: 'https://xyzcompany.supabase.co' or 'xyzcompany'
  static const String supabaseUrl = 'YOUR_SUPABASE_PROJECT_URL';

  /// Your Supabase Anonymous / Publishable Key
  /// Found under: Project Settings -> API -> Project API keys -> anon / public
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  /// Check whether credentials have been configured
  static bool get isConfigured =>
      supabaseUrl != 'YOUR_SUPABASE_PROJECT_URL' &&
      supabaseAnonKey != 'YOUR_SUPABASE_ANON_KEY' &&
      supabaseUrl.isNotEmpty &&
      supabaseAnonKey.isNotEmpty;
}
