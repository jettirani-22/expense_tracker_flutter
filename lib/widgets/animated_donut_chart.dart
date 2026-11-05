import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CategorySliceData {
  final String label;
  final double amount;
  final double percentage;
  final Color color;
  final IconData icon;

  const CategorySliceData({
    required this.label,
    required this.amount,
    required this.percentage,
    required this.color,
    required this.icon,
  });
}

/// Animated Donut Chart matching the reference design:
/// Shows animated curved arc segments and center total spent text.
class AnimatedDonutChart extends StatefulWidget {
  final Map<String, double> categoryTotals;
  final double totalSpent;

  const AnimatedDonutChart({
    super.key,
    required this.categoryTotals,
    required this.totalSpent,
  });

  @override
  State<AnimatedDonutChart> createState() => _AnimatedDonutChartState();
}

class _AnimatedDonutChartState extends State<AnimatedDonutChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _chartAnim;

  static const List<Color> _palette = [
    Color(0xFFFF6584), // Food & Dining - coral/pink
    Color(0xFF6C4CF1), // Transport - purple
    Color(0xFFE879F9), // Shopping - magenta
    Color(0xFFFBBF24), // Utilities - amber
    Color(0xFF38BDF8), // Other - blue
    Color(0xFF2DD4BF), // Teal
  ];

  static const List<IconData> _icons = [
    Icons.restaurant_rounded,
    Icons.directions_car_rounded,
    Icons.shopping_bag_rounded,
    Icons.home_repair_service_rounded,
    Icons.more_horiz_rounded,
    Icons.local_activity_rounded,
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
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

  List<CategorySliceData> _prepareSlices() {
    if (widget.categoryTotals.isEmpty || widget.totalSpent <= 0) {
      return [
        const CategorySliceData(
          label: 'No expenses',
          amount: 0,
          percentage: 100,
          color: Color(0xFFDDD8F5),
          icon: Icons.pie_chart_outline,
        ),
      ];
    }

    final entries = widget.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final slices = <CategorySliceData>[];
    for (int i = 0; i < entries.length && i < 5; i++) {
      final entry = entries[i];
      final pct = (entry.value / widget.totalSpent) * 100;
      slices.add(
        CategorySliceData(
          label: entry.key,
          amount: entry.value,
          percentage: pct,
          color: _palette[i % _palette.length],
          icon: _icons[i % _icons.length],
        ),
      );
    }
    return slices;
  }

  @override
  Widget build(BuildContext context) {
    final slices = _prepareSlices();

    return Row(
      children: [
        // Donut circle
        Expanded(
          flex: 5,
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _chartAnim,
                  builder: (context, _) {
                    return CustomPaint(
                      size: const Size(200, 200),
                      painter: _DonutChartPainter(
                        slices: slices,
                        progress: _chartAnim.value,
                      ),
                    );
                  },
                ),
                // Center text
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '₹${widget.totalSpent.round()}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Total Spent',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),

        // Legend list
        Expanded(
          flex: 6,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: slices.map((slice) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: slice.color.withAlpha(30),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(slice.icon, size: 14, color: slice.color),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        slice.label,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                      ),
                    ),
                    Text(
                      '${slice.percentage.round()}%',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textBody,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<CategorySliceData> slices;
  final double progress;

  _DonutChartPainter({required this.slices, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.17;
    final radius = (size.width - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height / 2);

    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;
    final totalSweepTarget = 2 * math.pi * progress;

    for (final slice in slices) {
      final sweepAngle = (slice.percentage / 100) * totalSweepTarget;
      if (sweepAngle <= 0) continue;

      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      // Small gap between slices
      final adjustedSweep = math.max(0.0, sweepAngle - 0.05);

      canvas.drawArc(rect, startAngle + 0.025, adjustedSweep, false, paint);
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.slices != slices;
}
