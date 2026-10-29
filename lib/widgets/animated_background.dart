import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/theme/app_theme.dart';

/// A dark gradient with slowly drifting neon glows.
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.backgroundTop, AppColors.backgroundBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: _GlowPainter(_controller)),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static const _glows = [
    (color: AppColors.violet, x: 0.15, y: 0.12, radius: 0.55, phase: 0.0),
    (color: AppColors.magenta, x: 0.95, y: 0.45, radius: 0.45, phase: 2.1),
    (color: AppColors.cyan, x: 0.2, y: 0.95, radius: 0.5, phase: 4.2),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * pi;
    final extent = size.longestSide;
    for (final glow in _glows) {
      final center = Offset(
        size.width * (glow.x + 0.1 * sin(t + glow.phase)),
        size.height * (glow.y + 0.06 * cos(2 * t + glow.phase)),
      );
      final radius = extent * glow.radius;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            glow.color.withValues(alpha: 0.30),
            glow.color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
