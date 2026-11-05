import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class BudgetsScreen extends StatefulWidget {
  final double monthlyBudget;
  final double currentExpense;
  final ValueChanged<double> onSaveBudget;

  const BudgetsScreen({
    super.key,
    required this.monthlyBudget,
    required this.currentExpense,
    required this.onSaveBudget,
  });

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.monthlyBudget > 0) {
      _amountController.text = widget.monthlyBudget.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final used = widget.currentExpense;
    final budget = widget.monthlyBudget;
    final remaining = (budget - used).clamp(0.0, 9999999.0);
    final percent = budget > 0 ? ((used / budget) * 100).clamp(0, 100).toInt() : 0;
    final isExceeded = budget > 0 && used > budget;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Monthly Budget Management',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Set a target spending limit for the month and track your real consumption.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        const SizedBox(height: 24),

        // Status Card
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Budget Allocated', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '₹ ${budget.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textHeading),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Spent So Far', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '₹ ${used.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isExceeded ? AppColors.expenseRose : AppColors.chartPurple,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: budget > 0 ? (used / budget).clamp(0.0, 1.0) : 0,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFEDE9FE),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      isExceeded ? AppColors.expenseRose : AppColors.chartPurple,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$percent% of budget used',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textHeading),
                    ),
                    Text(
                      isExceeded
                          ? '⚠️ Exceeded by ₹ ${(used - budget).toStringAsFixed(0)}'
                          : '₹ ${remaining.toStringAsFixed(0)} remaining',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: isExceeded ? AppColors.expenseRose : AppColors.incomeGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Set or Update Budget Form
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Update Monthly Limit',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textHeading),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Monthly Budget Amount (₹)',
                      prefixIcon: const Icon(Icons.currency_rupee_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (v) {
                      final n = double.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter a valid positive budget amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      final val = double.parse(_amountController.text.trim());
                      widget.onSaveBudget(val);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Monthly budget updated successfully in Supabase!'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_rounded, size: 18),
                    label: const Text('Save Budget Limit'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.chartPurple,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
