import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/utils/validators.dart';

void main() {
  group('Validators tests', () {
    test('Email validator checks', () {
      expect(Validators.validateEmail(null), 'Please enter your email address');
      expect(Validators.validateEmail(''), 'Please enter your email address');
      expect(Validators.validateEmail('   '), 'Please enter your email address');
      expect(Validators.validateEmail('notanemail'), 'Please enter a valid email address');
      expect(Validators.validateEmail('test@domain'), 'Please enter a valid email address');
      expect(Validators.validateEmail('user@example.com'), isNull);
      expect(Validators.validateEmail('john.doe+work@company.co.in'), isNull);
    });

    test('cleanEmail helper', () {
      expect(Validators.cleanEmail('  User@Example.COM  '), 'user@example.com');
    });

    test('Password validator checks', () {
      expect(Validators.validatePassword(null), 'Please enter your password');
      expect(Validators.validatePassword(''), 'Please enter your password');
      expect(Validators.validatePassword('12345'), 'Password must be at least 6 characters');
      expect(Validators.validatePassword('secret123'), isNull);
    });

    test('Confirm password validator checks', () {
      expect(Validators.validateConfirmPassword(null, 'pass'), 'Please confirm your password');
      expect(Validators.validateConfirmPassword('pass2', 'pass1'), 'Passwords do not match');
      expect(Validators.validateConfirmPassword('pass1', 'pass1'), isNull);
    });

    test('Full name validator checks', () {
      expect(Validators.validateFullName(null), 'Please enter your full name');
      expect(Validators.validateFullName(''), 'Please enter your full name');
      expect(Validators.validateFullName('A'), 'Name must be at least 2 characters');
      expect(Validators.validateFullName('John Doe'), isNull);
    });
  });
}
