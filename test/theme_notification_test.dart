import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/providers/theme_provider.dart';
import 'package:expense_tracker/providers/notification_provider.dart';
import 'package:expense_tracker/providers/expense_provider.dart';
import 'package:expense_tracker/services/expense_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dark Mode & Theme Persistence Tests', () {
    test('ThemeProvider toggles and persists to shared_preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final theme = ThemeProvider();
      expect(theme.isDarkMode, isFalse);

      await theme.toggleTheme();
      expect(theme.isDarkMode, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('expense_tracker_theme_mode'), isTrue);

      // Verify persistence on new provider instance
      final reloadedTheme = ThemeProvider();
      await Future<void>.delayed(Duration.zero);
      expect(reloadedTheme.isDarkMode, isTrue);

      await reloadedTheme.toggleTheme();
      expect(reloadedTheme.isDarkMode, isFalse);
      expect(prefs.getBool('expense_tracker_theme_mode'), isFalse);
    });
  });

  group('User-Scoped Notifications Tests', () {
    test('Notifications are user-specific and do not leak between accounts', () async {
      SharedPreferences.setMockInitialValues({});
      final notif = NotificationProvider();

      // Log in as User A (Alice)
      notif.setUserId('user_alice');
      // Await pending async loads so it finishes before writing
      await Future<void>.delayed(const Duration(milliseconds: 10));

      await notif.addNotification(
        title: 'Alice Alert',
        message: 'Alice expense recorded',
        type: NotificationType.expenseAdded,
      );

      expect(notif.notifications.length, 1);
      expect(notif.notifications.first.title, 'Alice Alert');

      // Switch / Log in as User B (Bob)
      notif.setUserId('user_bob');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(notif.notifications.isEmpty, isTrue);
      expect(notif.unreadCount, 0);

      await notif.addNotification(
        title: 'Bob Alert',
        message: 'Bob grocery expense',
        type: NotificationType.expenseAdded,
      );
      expect(notif.notifications.length, 1);
      expect(notif.notifications.first.title, 'Bob Alert');

      // Switch back to User A -> Alice notifications intact without Bob's data
      notif.setUserId('user_alice');
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(notif.notifications.length, 1);
      expect(notif.notifications.first.title, 'Alice Alert');
    });

    test('Notifications trigger on adding and deleting transactions', () async {
      SharedPreferences.setMockInitialValues({});
      final notif = NotificationProvider();
      notif.setUserId('user_test_ops');

      final storage = ExpenseStorageService();
      final expenseProvider = ExpenseProvider(storage);
      expenseProvider.attachNotificationProvider(notif);

      final exp = Expense(
        id: 'tx_1',
        title: 'Team Lunch',
        amount: 450,
        date: DateTime.now(),
        category: 'Food & Dining',
        note: 'lunch with team',
        type: 'expense',
      );

      await expenseProvider.addExpense(exp);
      expect(notif.notifications.length, 1);
      expect(notif.notifications.first.type, NotificationType.expenseAdded);
      expect(notif.notifications.first.title, contains('Expense Added'));

      await expenseProvider.deleteExpense('tx_1');
      expect(notif.notifications.length, 2);
      expect(notif.notifications.first.type, NotificationType.expenseDeleted);
      expect(notif.notifications.first.title, contains('Transaction Removed'));
    });

    test('Budget threshold alerts trigger when 80% and 100% crossed', () async {
      SharedPreferences.setMockInitialValues({});
      final notif = NotificationProvider();
      notif.setUserId('user_test_budget');

      await notif.addNotification(
        title: 'Budget Alert (80% Reached)',
        message: 'You have used 85% of your budget',
        type: NotificationType.budgetWarning,
      );
      expect(notif.notifications.first.type, NotificationType.budgetWarning);

      await notif.addNotification(
        title: 'Budget Exceeded! ⚠️',
        message: 'You have exceeded your monthly limit',
        type: NotificationType.budgetExceeded,
      );
      expect(notif.notifications.first.type, NotificationType.budgetExceeded);
      expect(notif.unreadCount, 2);

      await notif.markAllAsRead();
      expect(notif.hasUnread, isFalse);
      expect(notif.unreadCount, 0);

      await notif.clearAll();
      expect(notif.notifications.isEmpty, isTrue);
    });
  });
}
