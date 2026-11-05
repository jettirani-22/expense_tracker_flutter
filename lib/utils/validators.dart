/// Reusable, robust input validation utilities for ExpenseTracker+
class Validators {
  Validators._();

  /// Validates an email address
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    final cleaned = value.trim();
    // Standard RFC-compliant email regex
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9.!#$%&’*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
    );
    if (!emailRegex.hasMatch(cleaned)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Clean email input
  static String cleanEmail(String raw) => raw.trim().toLowerCase();

  /// Validates password
  static String? validatePassword(String? value, {int minLength = 6}) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  /// Validates password confirmation
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }

  /// Validates full name
  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  /// Validates a mobile/phone number input (kept for profile phone updates)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your mobile number';
    }
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'Mobile number must contain digits only';
    }
    if (cleaned.length < 8 || cleaned.length > 15) {
      return 'Please enter a valid mobile number (8-15 digits)';
    }
    return null;
  }
}
