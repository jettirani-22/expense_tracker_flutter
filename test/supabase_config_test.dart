import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/config/supabase_config.dart';

void main() {
  test('SupabaseConfig URL format validation', () {
    expect(SupabaseConfig.supabaseUrl.startsWith('https://'), isTrue);
    expect(SupabaseConfig.supabaseUrl.contains('.supabase.co'), isTrue);
    expect(SupabaseConfig.isConfigured, isTrue);
  });
}
