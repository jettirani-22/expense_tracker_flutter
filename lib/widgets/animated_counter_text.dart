import 'package:flutter/material.dart';

/// Smoothly counts up from 0 to target value with currency symbol.
class AnimatedCounterText extends StatelessWidget {
  final double value;
  final String prefix;
  final TextStyle? style;
  final int decimalPlaces;
  final Duration duration;

  const AnimatedCounterText({
    super.key,
    required this.value,
    this.prefix = '₹ ',
    this.style,
    this.decimalPlaces = 0,
    this.duration = const Duration(milliseconds: 1000),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, val, child) {
        final formatted = _formatNumber(val, decimalPlaces);
        return Text(
          '$prefix$formatted',
          style: style,
        );
      },
    );
  }

  static String _formatNumber(double val, int decimals) {
    if (decimals > 0) {
      return val.toStringAsFixed(decimals);
    }
    final intVal = val.round();
    // Add comma formatting e.g. 24,580
    final str = intVal.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      buffer.write(str[i]);
      count++;
      if (count == 3 && i > 0 && str[i - 1] != '-') {
        buffer.write(',');
        count = 0;
      }
    }
    return buffer.toString().split('').reversed.join('');
  }
}
