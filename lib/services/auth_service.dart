import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

/// Service handling Supabase Email & Password Authentication.
class AuthService {
  final SupabaseService _supabaseService;

  AuthService([SupabaseService? supabaseService])
      : _supabaseService = supabaseService ?? SupabaseService.instance;

  SupabaseClient get _client {
    final client = _supabaseService.client;
    if (client == null) {
      throw Exception(
        'Supabase is not configured. Please enter your credentials in lib/config/supabase_config.dart',
      );
    }
    return client;
  }

  /// Current authenticated user
  User? get currentUser => _supabaseService.currentUser;

  /// Whether user is currently authenticated
  bool get isAuthenticated => _supabaseService.isAuthenticated;

  /// Stream of Auth State changes
  Stream<AuthState> get authStateChanges => _supabaseService.authStateChanges;

  /// Register a new user using Email + Password
  Future<AuthResponse> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim().toLowerCase(),
        password: password,
        data: {'full_name': fullName.trim()},
      );

      // If user profile row exists or was created, ensure full_name is populated
      final user = response.user;
      if (user != null) {
        try {
          await _client.from('user_profiles').upsert({
            'id': user.id,
            'full_name': fullName.trim(),
          });
        } catch (profileErr) {
          debugPrint('Profile auto-create note: $profileErr');
        }
      }

      return response;
    } catch (e) {
      debugPrint('Error signing up with email: $e');
      rethrow;
    }
  }

  /// Sign in using registered Email and Password
  Future<AuthResponse> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      return response;
    } catch (e) {
      debugPrint('Error signing in with email: $e');
      rethrow;
    }
  }

  /// Send password recovery email
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
      );
    } catch (e) {
      debugPrint('Error sending password reset email: $e');
      rethrow;
    }
  }

  /// Fetch user profile details from public.user_profiles
  Future<Map<String, dynamic>?> fetchUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final response = await _client
          .from('user_profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      return null;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    await _supabaseService.signOut();
  }
}
