import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MonthBarData {
  final String month;
  final double income;
  final double expense;

  const MonthBarData({
    required this.month,
    required this.income,
    required this.expense,
  });
}

/// Animated Bar Chart comparing Monthly Income vs Expenses using real transaction data.
class AnimatedIncomeExpenseBarChart extends StatefulWidget {
  final List<Map<String, dynamic>> monthlyData;

  const AnimatedIncomeExpenseBarChart({
    super.key,
    required this.monthlyData,
  });

  @override
  State<AnimatedIncomeExpenseBarChart> createState() =>
      _AnimatedIncomeExpenseBarChartState();
}

class _AnimatedIncomeExpenseBarChartState
    extends State<AnimatedIncomeExpenseBarChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _chartAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _chartAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.monthlyData.map((e) {
      return MonthBarData(
        month: e['month'] as String,
        income: (e['income'] as num).toDouble(),
        expense: (e['expense'] as num).toDouble(),
      );
    }).toList();

    // Determine dynamic max ceiling from actual transactions
    double peakVal = 1000.0;
    for (final item in list) {
      if (item.income > peakVal) peakVal = item.income;
      if (item.expense > peakVal) peakVal = item.expense;
    }
    final maxVal = (peakVal * 1.15).ceilToDouble();

    // Format Y-axis labels dynamically
    final labelTop = '${(maxVal / 1000).toStringAsFixed(1)}K';
    final labelMid = '${((maxVal / 2) / 1000).toStringAsFixed(1)}K';

    return Column(
      children: [
        // Chart Header with Legend
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.cardBorder,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    size: 16,
                    color: AppColors.chartPurple,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Income vs Expense',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                _legendIndicator(AppColors.chartPurple, 'Income'),
                const SizedBox(width: 16),
                _legendIndicator(AppColors.chartPurpleLight, 'Expense'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Bars & Y-Axis
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Y-Axis labels
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(labelTop, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  Text(labelMid, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  const Text('0', style: TextStyle(fontSize: 10, color: AppColors.textMuted)),
                ],
              ),
              const SizedBox(width: 14),

              // Bars
              Expanded(
                child: AnimatedBuilder(
                  animation: _chartAnim,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: list.map((item) {
                        final incomeH = (item.income / maxVal) * _chartAnim.value;
                        final expenseH = (item.expense / maxVal) * _chartAnim.value;

                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Two bars side-by-side
                            Expanded(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  // Income Bar
                                  FractionallySizedBox(
                                    heightFactor: item.income > 0
                                        ? incomeH.clamp(0.04, 1.0)
                                        : 0.02,
                                    child: Container(
                                      width: 16,
                                      decoration: BoxDecoration(
                                        gradient: item.income > 0
                                            ? const LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  Color(0xFF7E5BF4),
                                                  Color(0xFF5D36EA),
                                                ],
                                              )
                                            : null,
                                        color: item.income <= 0 ? Colors.grey.shade200 : null,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  // Expense Bar
                                  FractionallySizedBox(
                                    heightFactor: item.expense > 0
                                        ? expenseH.clamp(0.04, 1.0)
                                        : 0.02,
                                    child: Container(
                                      width: 16,
                                      decoration: BoxDecoration(
                                        color: item.expense > 0
                                            ? AppColors.chartPurpleLight
                                            : Colors.grey.shade200,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              item.month,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendIndicator(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textBody,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
