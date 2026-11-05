import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Reusable card that smoothly lifts up on hover and respects Light/Dark mode.
class HoverCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final Border? border;
  final VoidCallback? onTap;

  const HoverCard({
    super.key,
    required this.child,
    this.padding,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.border,
    this.onTap,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final r = widget.borderRadius ?? BorderRadius.circular(20);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: widget.gradient == null
                ? (widget.backgroundColor ?? AppColors.cardSurfaceColor(isDark))
                : null,
            gradient: widget.gradient,
            borderRadius: r,
            border: widget.border ?? Border.all(color: AppColors.cardBorderColor(isDark), width: 1),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? AppColors.cardShadowHoverColor(isDark) : AppColors.cardShadowColor(isDark),
                offset: Offset(0, _isHovered ? 12 : 4),
                blurRadius: _isHovered ? 24 : 14,
                spreadRadius: 0,
              ),
            ],
          ),
          padding: widget.padding ?? const EdgeInsets.all(20),
          child: widget.child,
        ),
      ),
    );
  }
}
