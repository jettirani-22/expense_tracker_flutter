/// Supabase configuration file.
///
/// Supports:
/// 1. Environment variables at build time (for Netlify/Vercel/CI deployments):
///    `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`
/// 2. Safe local defaults.
///
/// Notice: Never commit secret or service_role keys to this repository.
class SupabaseConfig {
  SupabaseConfig._();

  // 1. Compile-time environment variables passed via --dart-define
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  // 2. Safe local defaults (fallbacks when --dart-define is not provided)
  static const String _defaultUrl = 'zqzhiwseqoknwairrvrm';
  static const String _defaultPublishableKey = 'sb_publishable_FtGln0FzSwKTJC4NKy6HAg_CyXC34M_';

  /// Resolved Supabase Project URL
  static String get supabaseUrl {
    final raw = _envUrl.trim().isNotEmpty ? _envUrl.trim() : _defaultUrl.trim();
    if (raw.isEmpty ||
        raw == 'YOUR_SUPABASE_PROJECT_URL' ||
        raw == 'YOUR_SUPABASE_PROJECT_URL_HERE') {
      return '';
    }
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return raw;
    }
    return 'https://$raw.supabase.co';
  }

  /// Resolved Supabase Publishable / Anon Client Key
  static String get supabasePublishableKey {
    if (_envPublishableKey.trim().isNotEmpty) {
      return _envPublishableKey.trim();
    }
    return _defaultPublishableKey.trim();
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
