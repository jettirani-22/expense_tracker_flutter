import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/config/supabase_config.dart';

void main() {
  group('SupabaseConfig Tests', () {
    test('SupabaseConfig URL format validation', () {
      expect(SupabaseConfig.supabaseUrl.startsWith('https://'), isTrue);
      expect(SupabaseConfig.supabaseUrl.contains('.supabase.co'), isTrue);
      expect(SupabaseConfig.supabaseUrl.endsWith('/'), isFalse);
      expect(SupabaseConfig.isConfigured, isTrue);
    });

    test('SupabaseConfig Key validation', () {
      expect(SupabaseConfig.supabasePublishableKey.isNotEmpty, isTrue);
      expect(SupabaseConfig.supabasePublishableKey.length, greaterThanOrEqualTo(20));
      expect(SupabaseConfig.supabaseAnonKey, equals(SupabaseConfig.supabasePublishableKey));
    });

    test('SupabaseConfig safe diagnostics test without key leak', () {
      final diag = SupabaseConfig.getDiagnosticStatus();
      expect(diag['isConfigured'], isTrue);
      expect(diag['hasUrl'], isTrue);
      expect(diag['urlSchemeValid'], isTrue);
      expect(diag['hasKey'], isTrue);
      expect(diag['keyLength'], greaterThan(0));
      // Ensures the raw key is never returned by diagnostics
      expect(diag.containsKey('key'), isFalse);
      expect(diag.containsKey('supabasePublishableKey'), isFalse);
    });
  });
}
