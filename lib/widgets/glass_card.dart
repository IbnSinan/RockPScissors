import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/theme/app_theme.dart';

/// A translucent rounded panel. [glowColor] tints and lights it up.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.glowColor,
    this.radius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? glowColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: (glowColor ?? Colors.transparent).withValues(alpha: 0.25),
            blurRadius: 40,
            spreadRadius: -6,
          ),
        ],
      ),
      child: child,
    );
  }
}
