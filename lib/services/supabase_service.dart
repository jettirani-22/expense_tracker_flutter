import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

/// Singleton service managing the Supabase client and auth sessions.
class SupabaseService {
  SupabaseService._internal();
  static final SupabaseService instance = SupabaseService._internal();

  /// Returns true if Supabase was successfully initialized with valid credentials.
  bool get isReady {
    if (!SupabaseConfig.isConfigured) return false;
    try {
      // Accessing instance will throw if initialize() was never called
      return Supabase.instance.isInitialized;
    } catch (_) {
      return false;
    }
  }

  /// Underlying Supabase client (only accessed if isReady is true)
  SupabaseClient? get client => isReady ? Supabase.instance.client : null;

  /// Currently authenticated user, or null if unauthenticated.
  User? get currentUser => client?.auth.currentUser;

  /// Returns user ID or null
  String? get currentUserId => currentUser?.id;

  /// Stream of authentication state changes
  Stream<AuthState> get authStateChanges =>
      client?.auth.onAuthStateChange ?? const Stream.empty();

  /// Check if user has an active session
  bool get isAuthenticated => currentUser != null;

  /// Sign out current user
  Future<void> signOut() async {
    final c = client;
    if (c == null) return;
    try {
      await c.auth.signOut();
    } catch (e) {
      debugPrint('Error signing out of Supabase: $e');
      rethrow;
    }
  }
}
