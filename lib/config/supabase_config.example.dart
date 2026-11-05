/// Example Supabase Configuration Template
///
/// Supports:
/// 1. Environment variables at build time (for Netlify/Vercel/CI deployments):
///    `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`
/// 2. Local fallback credentials for offline/local development without build flags.
///
/// NOTICE: `supabase_config.dart` is ignored by Git in `.gitignore` to keep
/// your local credentials private and out of public repositories.
class SupabaseConfig {
  SupabaseConfig._();

  // 1. Build-time environment variable overrides (--dart-define)
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  // 2. Local fallback credentials
  static const String _localUrl = 'YOUR_SUPABASE_PROJECT_URL';
  static const String _localPublishableKey = 'YOUR_SUPABASE_ANON_KEY';

  /// Raw URL from build environment or local file
  static String get _rawUrl =>
      _envUrl.trim().isNotEmpty ? _envUrl : _localUrl;

  /// Normalized Supabase Project URL ensuring valid HTTPS format
  static String get supabaseUrl {
    final trimmed = _rawUrl.trim();
    if (trimmed.isEmpty ||
        trimmed == 'YOUR_SUPABASE_PROJECT_URL' ||
        trimmed == 'YOUR_SUPABASE_PROJECT_URL_HERE') {
      return '';
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed.supabase.co';
  }

  /// Supabase Publishable / Anon Client Key
  static String get supabasePublishableKey {
    if (_envPublishableKey.trim().isNotEmpty) {
      return _envPublishableKey.trim();
    }
    return _localPublishableKey.trim();
  }

  /// Backward-compatible alias for anonKey
  static String get supabaseAnonKey => supabasePublishableKey;

  /// Whether valid credentials are configured
  static bool get isConfigured {
    final url = supabaseUrl;
    final key = supabasePublishableKey;
    return url.isNotEmpty &&
        key.isNotEmpty &&
        !url.contains('YOUR_SUPABASE') &&
        !key.contains('YOUR_SUPABASE');
  }
}
