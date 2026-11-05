/// Example Supabase Configuration Template
///
/// Priority order for resolution:
/// 1. Compile-time environment variables passed via `--dart-define`:
///    `--dart-define=SUPABASE_URL=...`
///    `--dart-define=SUPABASE_PUBLISHABLE_KEY=...` (or `SUPABASE_ANON_KEY`)
/// 2. Embedded fallback credentials for development/testing.
///
/// NOTE: Never expose or use secret/service_role keys on client applications.
class SupabaseConfig {
  SupabaseConfig._();

  // 1. Compile-time environment variables (must be `const`)
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envPublishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const String _envAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  // 2. Placeholder fallback credentials
  static const String _fallbackUrl = 'YOUR_SUPABASE_PROJECT_URL';
  static const String _fallbackKey = 'YOUR_SUPABASE_ANON_KEY';

  /// Resolved, normalized Supabase Project URL
  static String get supabaseUrl {
    String url = _cleanString(_envUrl);
    if (url.isEmpty || _isPlaceholder(url)) {
      url = _fallbackUrl;
    }

    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    }
    return 'https://$url.supabase.co';
  }

  /// Resolved Supabase Publishable / Anon Client Key
  static String get supabasePublishableKey {
    String key = _cleanString(_envPublishableKey);
    if (key.isEmpty || _isPlaceholder(key)) {
      key = _cleanString(_envAnonKey);
    }
    if (key.isEmpty || _isPlaceholder(key)) {
      key = _fallbackKey;
    }
    return key;
  }

  /// Backward-compatible alias
  static String get supabaseAnonKey => supabasePublishableKey;

  /// Check whether credentials are validly configured
  static bool get isConfigured {
    final url = supabaseUrl;
    final key = supabasePublishableKey;
    return url.isNotEmpty &&
        key.isNotEmpty &&
        !_isPlaceholder(url) &&
        !_isPlaceholder(key);
  }

  /// Safe diagnostic validation that reports status WITHOUT leaking secret/key values
  static Map<String, dynamic> getDiagnosticStatus() {
    final url = supabaseUrl;
    final key = supabasePublishableKey;

    final hasEnvUrl = _cleanString(_envUrl).isNotEmpty;
    final hasEnvKey = _cleanString(_envPublishableKey).isNotEmpty || _cleanString(_envAnonKey).isNotEmpty;

    return {
      'isConfigured': isConfigured,
      'hasUrl': url.isNotEmpty,
      'urlSchemeValid': url.startsWith('https://'),
      'hasKey': key.isNotEmpty,
      'keyLength': key.length,
      'keyPrefix': key.length >= 15 ? key.substring(0, 15) : 'invalid_length',
      'source': (hasEnvUrl && hasEnvKey) ? 'dart-define environment' : 'fallback credentials',
    };
  }

  static String _cleanString(String value) {
    var trimmed = value.trim();
    if (trimmed.length >= 2) {
      if ((trimmed.startsWith('"') && trimmed.endsWith('"')) ||
          (trimmed.startsWith("'") && trimmed.endsWith("'"))) {
        trimmed = trimmed.substring(1, trimmed.length - 1).trim();
      }
    }
    return trimmed;
  }

  static bool _isPlaceholder(String val) {
    final upper = val.toUpperCase();
    return upper.contains('YOUR_SUPABASE') ||
        upper == 'UNDEFINED' ||
        upper == 'NULL' ||
        upper == 'EMPTY';
  }
}
