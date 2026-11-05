import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';

enum AuthStatus {
  unauthenticated,
  authenticating,
  authenticated,
  error,
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  StreamSubscription<AuthState>? _authSubscription;

  AuthProvider([AuthService? authService])
      : _authService = authService ?? AuthService() {
    _init();
  }

  AuthStatus _status = AuthStatus.unauthenticated;
  String? _errorMessage;
  Map<String, dynamic>? _userProfile;

  AuthStatus get status => _status;
  bool get isLoading => _status == AuthStatus.authenticating;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get userProfile => _userProfile;
  User? get currentUser => _authService.currentUser;

  String get displayName {
    if (_userProfile != null && _userProfile!['full_name'] != null) {
      final name = _userProfile!['full_name'].toString();
      if (name.trim().isNotEmpty) return name;
    }
    final metaName = currentUser?.userMetadata?['full_name'];
    if (metaName != null && metaName.toString().trim().isNotEmpty) {
      return metaName.toString();
    }
    final email = currentUser?.email;
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }
    return 'User';
  }

  void _init() {
    if (_authService.isAuthenticated) {
      _status = AuthStatus.authenticated;
      loadUserProfile();
    } else {
      _status = AuthStatus.unauthenticated;
    }

    _authSubscription = _authService.authStateChanges.listen((state) {
      if (state.session != null) {
        _status = AuthStatus.authenticated;
        loadUserProfile();
      } else {
        _status = AuthStatus.unauthenticated;
        _userProfile = null;
      }
      notifyListeners();
    });
  }

  Future<void> loadUserProfile() async {
    _userProfile = await _authService.fetchUserProfile();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Register user with Email + Password
  Future<bool> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String fullName,
  }) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        fullName: fullName,
      );

      if (response.session != null) {
        _status = AuthStatus.authenticated;
        await loadUserProfile();
        notifyListeners();
        return true;
      } else if (response.user != null) {
        // Email confirmation is required by Supabase project settings
        _status = AuthStatus.unauthenticated;
        _errorMessage =
            'Account registered! Please check your email inbox to confirm your account before logging in, or disable "Confirm email" in Supabase Auth settings for instant access.';
        notifyListeners();
        return false;
      } else {
        _status = AuthStatus.error;
        _errorMessage = 'Registration could not be completed. Please try again.';
        notifyListeners();
        return false;
      }
    } catch (e, stack) {
      debugPrint('[AuthProvider] register error: $e\n$stack');
      _status = AuthStatus.error;
      _errorMessage = _cleanErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  /// Login with Email + Password
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        _status = AuthStatus.authenticated;
        await loadUserProfile();
        return true;
      } else {
        _status = AuthStatus.error;
        _errorMessage = 'Invalid email address or password.';
        notifyListeners();
        return false;
      }
    } catch (e, stack) {
      debugPrint('[AuthProvider] signIn error: $e\n$stack');
      _status = AuthStatus.error;
      _errorMessage = _cleanErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.sendPasswordResetEmail(email: email);
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return true;
    } catch (e, stack) {
      debugPrint('[AuthProvider] reset password error: $e\n$stack');
      _status = AuthStatus.error;
      _errorMessage = _cleanErrorMessage(e);
      notifyListeners();
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _status = AuthStatus.unauthenticated;
      _userProfile = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Signout error: $e');
    }
  }

  String _cleanErrorMessage(dynamic error) {
    if (error is AuthException) {
      final msg = error.message.trim();
      final lower = msg.toLowerCase();

      if (lower.contains('invalid login credentials') ||
          lower.contains('user not found') ||
          lower.contains('invalid grant')) {
        return 'Incorrect email address or password. Please verify and try again.';
      }
      if (lower.contains('user already registered') ||
          lower.contains('already exists')) {
        return 'An account with this email address already exists. Please log in instead.';
      }
      if (lower.contains('email not confirmed')) {
        return 'Your email address has not been confirmed yet. Please verify your email inbox, or disable "Confirm email" in your Supabase Auth dashboard.';
      }
      if (lower.contains('password should be at least')) {
        return 'Password must be at least 6 characters long.';
      }
      if (lower.contains('rate limit') || lower.contains('too many requests')) {
        return 'Too many login attempts. Please wait a moment before trying again.';
      }
      if (lower.contains('network') || lower.contains('failed to fetch')) {
        return 'Unable to connect to the server. Please check your internet connection.';
      }
      return msg;
    }

    final raw = error.toString();
    final lowerRaw = raw.toLowerCase();

    if (lowerRaw.contains('uri') || lowerRaw.contains('scheme') || lowerRaw.contains('format')) {
      return 'Supabase URL format error. Please check your Supabase project URL.';
    }
    if (lowerRaw.contains('socketexception') || lowerRaw.contains('network') || lowerRaw.contains('failed to fetch')) {
      return 'Network connection error. Please check your internet or Supabase connection.';
    }
    if (raw.contains('Exception:')) {
      return raw.replaceFirst('Exception:', '').trim();
    }
    return raw;
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
