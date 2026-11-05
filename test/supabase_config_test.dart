import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/config/supabase_config.dart';

void main() {
  group('SupabaseConfig Tests', () {
    test('SupabaseConfig URL normalization helper', () {
      expect(
        SupabaseConfig.normalizeUrl('https://example.supabase.co/'),
        equals('https://example.supabase.co'),
      );
      expect(
        SupabaseConfig.normalizeUrl('http://example.supabase.co'),
        equals('http://example.supabase.co'),
      );
      expect(
        SupabaseConfig.normalizeUrl('my-project-ref'),
        equals('https://my-project-ref.supabase.co'),
      );
      expect(SupabaseConfig.normalizeUrl(''), isEmpty);
      expect(SupabaseConfig.normalizeUrl('YOUR_SUPABASE_URL'), isEmpty);
    });

    test('SupabaseConfig String cleaning helper', () {
      expect(SupabaseConfig.cleanString('  test  '), equals('test'));
      expect(SupabaseConfig.cleanString('"quoted"'), equals('quoted'));
      expect(SupabaseConfig.cleanString("'single_quoted'"), equals('single_quoted'));
    });

    test('SupabaseConfig Placeholder detection', () {
      expect(SupabaseConfig.isPlaceholder('YOUR_SUPABASE_PROJECT_URL'), isTrue);
      expect(SupabaseConfig.isPlaceholder('UNDEFINED'), isTrue);
      expect(SupabaseConfig.isPlaceholder('NULL'), isTrue);
      expect(SupabaseConfig.isPlaceholder('EMPTY'), isTrue);
      expect(SupabaseConfig.isPlaceholder('https://valid.supabase.co'), isFalse);
    });

    test('SupabaseConfig diagnostics never leak raw key', () {
      final diag = SupabaseConfig.getDiagnosticStatus();
      expect(diag.containsKey('key'), isFalse);
      expect(diag.containsKey('supabasePublishableKey'), isFalse);
      expect(diag.containsKey('supabaseAnonKey'), isFalse);
      expect(diag.containsKey('isConfigured'), isTrue);
      expect(diag.containsKey('source'), isTrue);
    });

    test('SupabaseConfig environment resolution consistency', () {
      if (SupabaseConfig.isConfigured) {
        expect(SupabaseConfig.supabaseUrl.startsWith('https://'), isTrue);
        expect(SupabaseConfig.supabasePublishableKey.isNotEmpty, isTrue);
      } else {
        expect(SupabaseConfig.isConfigured, isFalse);
      }
      expect(SupabaseConfig.supabaseAnonKey, equals(SupabaseConfig.supabasePublishableKey));
    });
  });
}
