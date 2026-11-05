import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/expense_state_view.dart';
import 'expense_detail_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _filter = 'all'; // 'all', 'expense', 'income'

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.chartPurple));
        }
        if (provider.errorMessage != null) {
          return ExpenseStateView(
            icon: Icons.error_outline,
            message: provider.errorMessage!,
            buttonText: 'Retry',
            onPressed: provider.loadExpenses,
          );
        }

        var items = provider.expenses;
        if (_filter == 'expense') {
          items = items.where((e) => e.isExpense).toList();
        } else if (_filter == 'income') {
          items = items.where((e) => e.isIncome).toList();
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'All Transactions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),
                    // Filter Chips
                    Row(
                      children: [
                        _filterChip('all', 'All'),
                        const SizedBox(width: 8),
                        _filterChip('income', 'Income'),
                        const SizedBox(width: 8),
                        _filterChip('expense', 'Expense'),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: items.isEmpty
                      ? const ExpenseStateView(
                          icon: Icons.inbox,
                          message: 'No transactions found. Add a transaction to see it here.',
                        )
                      : ListView.separated(
                          itemCount: items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            final isInc = item.isIncome;
                            return Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isInc ? const Color(0xFFD1FAE5) : const Color(0xFFFFE4E6),
                                  child: Icon(
                                    isInc ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                    color: isInc ? AppColors.incomeGreen : AppColors.expenseRose,
                                  ),
                                ),
                                title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                  '${item.category} • ${item.date.day}/${item.date.month}/${item.date.year} • ${item.paymentMethod}',
                                ),
                                trailing: Text(
                                  '${isInc ? "+ " : "- "}₹ ${item.amount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: isInc ? AppColors.incomeGreen : AppColors.expenseRose,
                                  ),
                                ),
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => ExpenseDetailScreen(expense: item)),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _filterChip(String key, String label) {
    final active = _filter == key;
    return ChoiceChip(
      selected: active,
      label: Text(label),
      selectedColor: AppColors.chartPurple,
      labelStyle: TextStyle(
        color: active ? Colors.white : AppColors.textHeading,
        fontWeight: FontWeight.bold,
      ),
      onSelected: (_) => setState(() => _filter = key),
    );
  }
}
