/// Supabase configuration file.
///
/// Values are read exclusively from compile-time environment variables
/// passed via `--dart-define` or `--dart-define-from-file`:
///
/// In Netlify / CI:
///   --dart-define=SUPABASE_URL=$SUPABASE_URL
///   --dart-define=SUPABASE_PUBLISHABLE_KEY=$SUPABASE_PUBLISHABLE_KEY
///
/// In Local Development:
///   Option 1: flutter run --dart-define-from-file=.env
///   Option 2: flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...
///
/// NOTE: Never expose or commit secret/service_role keys on client applications.
class SupabaseConfig {
  SupabaseConfig._();

  // Compile-time environment variables (must be `const`)
  static const String _envUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envPublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  /// Resolved, normalized Supabase Project URL
  static String get supabaseUrl => normalizeUrl(_envUrl);

  /// Resolved Supabase Publishable / Anon Client Key
  static String get supabasePublishableKey => cleanString(_envPublishableKey);

  /// Backward-compatible alias
  static String get supabaseAnonKey => supabasePublishableKey;

  /// Check whether credentials are validly configured
  static bool get isConfigured {
    final url = supabaseUrl;
    final key = supabasePublishableKey;
    return url.isNotEmpty &&
        key.isNotEmpty &&
        !isPlaceholder(url) &&
        !isPlaceholder(key);
  }

  /// Safe diagnostic validation that reports status WITHOUT leaking secret/key values
  static Map<String, dynamic> getDiagnosticStatus() {
    final url = supabaseUrl;
    final key = supabasePublishableKey;

    final hasEnvUrl = cleanString(_envUrl).isNotEmpty;
    final hasEnvKey = cleanString(_envPublishableKey).isNotEmpty;

    return {
      'isConfigured': isConfigured,
      'hasUrl': url.isNotEmpty,
      'urlSchemeValid': url.startsWith('https://'),
      'hasKey': key.isNotEmpty,
      'keyLength': key.length,
      'keyPrefix': key.length >= 15 ? key.substring(0, 15) : (key.isNotEmpty ? 'configured' : 'none'),
      'source': (hasEnvUrl && hasEnvKey) ? 'dart-define environment' : (isConfigured ? 'environment' : 'unconfigured'),
    };
  }

  /// Normalizes a raw Supabase project URL or project ref
  static String normalizeUrl(String raw) {
    final cleaned = cleanString(raw);
    if (cleaned.isEmpty || isPlaceholder(cleaned)) {
      return '';
    }
    if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
      return cleaned.endsWith('/') ? cleaned.substring(0, cleaned.length - 1) : cleaned;
    }
    return 'https://$cleaned.supabase.co';
  }

  /// Cleans strings passed via command line or environment (trims quotes and whitespace)
  static String cleanString(String value) {
    var trimmed = value.trim();
    if (trimmed.length >= 2) {
      if ((trimmed.startsWith('"') && trimmed.endsWith('"')) ||
          (trimmed.startsWith("'") && trimmed.endsWith("'"))) {
        trimmed = trimmed.substring(1, trimmed.length - 1).trim();
      }
    }
    return trimmed;
  }

  /// Detects common placeholder values
  static bool isPlaceholder(String val) {
    final upper = val.toUpperCase();
    return upper.contains('YOUR_SUPABASE') ||
        upper == 'UNDEFINED' ||
        upper == 'NULL' ||
        upper == 'EMPTY';
  }
}
