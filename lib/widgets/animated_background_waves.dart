import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Renders soft flowing animated purple waves in the canvas background.
class AnimatedBackgroundWaves extends StatefulWidget {
  final Widget child;
  const AnimatedBackgroundWaves({super.key, required this.child});

  @override
  State<AnimatedBackgroundWaves> createState() => _AnimatedBackgroundWavesState();
}

class _AnimatedBackgroundWavesState extends State<AnimatedBackgroundWaves>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _WaveBackgroundPainter(progress: _controller.value),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _WaveBackgroundPainter extends CustomPainter {
  final double progress;
  _WaveBackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final paint1 = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0x3DF1EDFD),
          Color(0x1AD8CCFC),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height * 0.6))
      ..style = PaintingStyle.fill;

    final waveOffset = progress * 2 * math.pi;

    final path1 = Path();
    path1.moveTo(size.width * 0.25, 0);
    path1.cubicTo(
      size.width * 0.45 + math.sin(waveOffset) * 40,
      size.height * 0.15 + math.cos(waveOffset) * 25,
      size.width * 0.75 + math.cos(waveOffset) * 35,
      size.height * 0.05 + math.sin(waveOffset) * 20,
      size.width,
      size.height * 0.28,
    );
    path1.lineTo(size.width, 0);
    path1.close();
    canvas.drawPath(path1, paint1);

    final paint2 = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [
          Color(0x22ECE4FD),
          Color(0x0DE3D7FC),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.6, size.width, size.height * 0.4))
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(size.width * 0.5, size.height);
    path2.cubicTo(
      size.width * 0.7 + math.cos(waveOffset) * 30,
      size.height * 0.85 + math.sin(waveOffset) * 20,
      size.width * 0.85 + math.sin(waveOffset) * 25,
      size.height * 0.95,
      size.width,
      size.height * 0.8,
    );
    path2.lineTo(size.width, size.height);
    path2.close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant _WaveBackgroundPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
