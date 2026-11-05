import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/expense_storage_service.dart';
import '../services/supabase_service.dart';
import '../repositories/supabase_expense_repository.dart';
import 'notification_provider.dart';

class MonthSummary {
  final double income;
  final double expense;
  final double balance;

  const MonthSummary({
    required this.income,
    required this.expense,
    required this.balance,
  });
}

class ExpenseProvider extends ChangeNotifier {
  final ExpenseStorageService storage;
  final SupabaseExpenseRepository _supabaseRepo = SupabaseExpenseRepository();
  NotificationProvider? _notificationProvider;

  ExpenseProvider(this.storage);

  void attachNotificationProvider(NotificationProvider provider) {
    _notificationProvider = provider;
  }

  List<Expense> _items = [];
  bool isLoading = true;
  String? errorMessage;
  double _monthlyBudget = 0.0;
  DateTime _selectedDate = DateTime.now();

  List<Expense> get expenses => List.unmodifiable(_items);
  DateTime get selectedDate => _selectedDate;
  double get monthlyBudget => _monthlyBudget;

  void setSelectedDate(DateTime date) {
    if (_selectedDate.year != date.year || _selectedDate.month != date.month) {
      _selectedDate = date;
      loadMonthlyBudget();
      notifyListeners();
    }
  }

  /// All-time total balance = all real income minus all real expenses
  double get totalBalance {
    double inc = 0;
    double exp = 0;
    for (final e in _items) {
      if (e.isIncome) {
        inc += e.amount;
      } else {
        exp += e.amount;
      }
    }
    return inc - exp;
  }

  /// Income for selected month
  double get selectedMonthIncome {
    return _items
        .where((e) =>
            e.isIncome &&
            e.date.year == _selectedDate.year &&
            e.date.month == _selectedDate.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Expense for selected month
  double get selectedMonthExpense {
    return _items
        .where((e) =>
            e.isExpense &&
            e.date.year == _selectedDate.year &&
            e.date.month == _selectedDate.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Net balance for selected month
  double get selectedMonthBalance => selectedMonthIncome - selectedMonthExpense;

  /// Legacy month total getter (for backwards compatibility)
  double get monthTotal => selectedMonthExpense;

  /// Legacy total getter
  double get total => _items.where((e) => e.isExpense).fold(0.0, (sum, e) => sum + e.amount);

  /// Breakdown of expenses by category for selected month
  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (final expense in _items) {
      if (expense.isExpense &&
          expense.date.year == _selectedDate.year &&
          expense.date.month == _selectedDate.month) {
        totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
      }
    }
    return totals;
  }

  /// Real monthly income & expense breakdown for last 6 months (for Bar Chart)
  List<Map<String, dynamic>> getLast6MonthsSummary() {
    final list = <Map<String, dynamic>>[];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    for (int i = 5; i >= 0; i--) {
      final targetDate = DateTime(_selectedDate.year, _selectedDate.month - i, 1);
      final monthName = months[targetDate.month - 1];

      double inc = 0;
      double exp = 0;

      for (final e in _items) {
        if (e.date.year == targetDate.year && e.date.month == targetDate.month) {
          if (e.isIncome) {
            inc += e.amount;
          } else {
            exp += e.amount;
          }
        }
      }

      list.add({
        'month': monthName,
        'year': targetDate.year,
        'income': inc,
        'expense': exp,
      });
    }
    return list;
  }

  Future<void> loadExpenses() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      if (SupabaseService.instance.isAuthenticated) {
        _items = await _supabaseRepo.getExpenses();
        await loadMonthlyBudget();
      } else {
        _items = await storage.loadExpenses();
      }
    } catch (e) {
      debugPrint('Error loading expenses: $e');
      try {
        _items = await storage.loadExpenses();
      } catch (_) {
        errorMessage = 'Unable to load saved expenses. Please retry.';
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMonthlyBudget() async {
    if (SupabaseService.instance.isAuthenticated) {
      try {
        _monthlyBudget = await _supabaseRepo.getMonthlyBudget(
          _selectedDate.month,
          _selectedDate.year,
        );
        _checkBudgetAlerts();
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading monthly budget: $e');
      }
    }
  }

  void _checkBudgetAlerts() {
    if (_monthlyBudget <= 0 || _notificationProvider == null) return;
    final exp = selectedMonthExpense;
    final percent = (exp / _monthlyBudget) * 100;

    if (percent >= 100) {
      _notificationProvider?.addNotification(
        title: 'Budget Exceeded! ⚠️',
        message: 'Your spending of ₹${exp.round()} has exceeded your monthly limit of ₹${_monthlyBudget.round()}.',
        type: NotificationType.budgetExceeded,
      );
    } else if (percent >= 80) {
      _notificationProvider?.addNotification(
        title: 'Budget Alert (80% Reached)',
        message: 'You have used ${percent.round()}% of your ₹${_monthlyBudget.round()} monthly budget.',
        type: NotificationType.budgetWarning,
      );
    }
  }

  Future<void> addExpense(Expense expense) async {
    final updated = [expense, ..._items];
    _items = updated;
    notifyListeners();

    _notificationProvider?.addNotification(
      title: expense.isIncome ? 'Income Recorded 💰' : 'Expense Added 🧾',
      message: '${expense.title} (₹${expense.amount.round()}) recorded under ${expense.category}.',
      type: NotificationType.expenseAdded,
    );

    if (expense.isExpense) {
      _checkBudgetAlerts();
    }

    if (SupabaseService.instance.isAuthenticated) {
      try {
        await _supabaseRepo.addExpense(expense);
      } catch (e) {
        debugPrint('Failed to sync to Supabase: $e');
      }
    }

    await storage.saveExpenses(updated);
  }

  Future<void> deleteExpense(String id) async {
    final deleted = _items.firstWhere((e) => e.id == id, orElse: () => _items.first);
    final updated = _items.where((expense) => expense.id != id).toList();
    _items = updated;
    notifyListeners();

    _notificationProvider?.addNotification(
      title: 'Transaction Removed 🗑️',
      message: '${deleted.title} was removed.',
      type: NotificationType.expenseDeleted,
    );

    if (SupabaseService.instance.isAuthenticated) {
      try {
        await _supabaseRepo.deleteExpense(id);
      } catch (e) {
        debugPrint('Failed to delete on Supabase: $e');
      }
    }

    await storage.saveExpenses(updated);
  }

  Future<void> setBudget({required String categoryName, required double amount}) async {
    if (SupabaseService.instance.isAuthenticated) {
      await _supabaseRepo.setBudget(
        categoryName: categoryName,
        amount: amount,
        month: _selectedDate.month,
        year: _selectedDate.year,
      );
      await loadMonthlyBudget();
    }
  }
}
