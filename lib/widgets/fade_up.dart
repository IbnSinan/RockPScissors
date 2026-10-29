import 'package:flutter/material.dart';

/// Fades and slides [child] up during the [begin]–[end] slice of [animation],
/// for staggered entrance effects.
class FadeUp extends StatelessWidget {
  const FadeUp({
    super.key,
    required this.animation,
    required this.child,
    this.begin = 0,
    this.end = 1,
  });

  final Animation<double> animation;
  final Widget child;
  final double begin;
  final double end;

  @override
  Widget build(BuildContext context) {
    final progress = animation.drive(
      CurveTween(curve: Interval(begin, end, curve: Curves.easeOutCubic)),
    );
    return FadeTransition(
      opacity: progress,
      child: SlideTransition(
        position: progress.drive(
          Tween(begin: const Offset(0, 0.15), end: Offset.zero),
        ),
        child: child,
      ),
    );
  }
}
