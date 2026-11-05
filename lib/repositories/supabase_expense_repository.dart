import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/supabase_service.dart';

/// Repository handling CRUD operations with Supabase `transactions`, `categories`, and `budgets`.
/// Enforces Row Level Security (RLS) strictly through auth.uid().
class SupabaseExpenseRepository {
  final SupabaseService _service;

  SupabaseExpenseRepository([SupabaseService? service])
      : _service = service ?? SupabaseService.instance;

  /// Fetch all user transactions from Supabase
  Future<List<Expense>> getExpenses() async {
    final client = _service.client;
    if (client == null || !_service.isAuthenticated) {
      return [];
    }

    try {
      final response = await client
          .from('transactions')
          .select()
          .order('transaction_date', ascending: false);

      final List<dynamic> data = response as List<dynamic>;
      return data.map((json) {
        final map = json as Map<String, dynamic>;
        return Expense(
          id: map['id']?.toString() ?? '',
          title: (map['description'] ?? map['title'] ?? '') as String,
          amount: ((map['amount'] ?? 0) as num).toDouble(),
          category: (map['category_name'] ?? map['category'] ?? 'Other') as String,
          date: DateTime.tryParse(map['transaction_date']?.toString() ?? '') ??
              DateTime.now(),
          note: (map['note'] ?? '') as String,
          type: (map['type'] ?? 'expense') as String,
          paymentMethod: (map['payment_method'] ?? 'Cash') as String,
        );
      }).toList();
    } catch (e) {
      debugPrint('Error fetching expenses from Supabase: $e');
      rethrow;
    }
  }

  /// Insert a new transaction into Supabase
  Future<void> addExpense(Expense expense) async {
    final client = _service.client;
    if (client == null || !_service.isAuthenticated) {
      throw Exception('User is not authenticated with Supabase.');
    }

    final userId = _service.currentUserId;
    if (userId == null) {
      throw Exception('No active Supabase user session.');
    }

    try {
      await client.from('transactions').insert({
        'user_id': userId,
        'description': expense.title,
        'amount': expense.amount,
        'category_name': expense.category,
        'type': expense.type,
        'payment_method': expense.paymentMethod,
        'transaction_date': expense.date.toIso8601String(),
        'note': expense.note,
      });
    } catch (e) {
      debugPrint('Error inserting expense into Supabase: $e');
      rethrow;
    }
  }

  /// Delete a transaction by ID in Supabase
  Future<void> deleteExpense(String id) async {
    final client = _service.client;
    if (client == null || !_service.isAuthenticated) {
      throw Exception('User is not authenticated with Supabase.');
    }

    try {
      await client.from('transactions').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error deleting expense from Supabase: $e');
      rethrow;
    }
  }

  /// Fetch total monthly budget configured for given month and year
  Future<double> getMonthlyBudget(int month, int year) async {
    final client = _service.client;
    if (client == null || !_service.isAuthenticated) return 0.0;

    try {
      final response = await client
          .from('budgets')
          .select('amount')
          .eq('month', month)
          .eq('year', year);

      final List<dynamic> data = response as List<dynamic>;
      return data.fold<double>(
        0.0,
        (sum, item) => sum + ((item['amount'] ?? 0) as num).toDouble(),
      );
    } catch (e) {
      debugPrint('Error fetching budgets: $e');
      return 0.0;
    }
  }

  /// Save or update a monthly budget
  Future<void> setBudget({
    required String categoryName,
    required double amount,
    required int month,
    required int year,
  }) async {
    final client = _service.client;
    if (client == null || !_service.isAuthenticated) return;
    final userId = _service.currentUserId;
    if (userId == null) return;

    try {
      await client.from('budgets').upsert({
        'user_id': userId,
        'category_name': categoryName,
        'amount': amount,
        'month': month,
        'year': year,
      });
    } catch (e) {
      debugPrint('Error saving budget: $e');
      rethrow;
    }
  }
}
