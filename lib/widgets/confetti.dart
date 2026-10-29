import 'dart:math';

import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';

/// A one-shot burst of confetti that falls across the whole screen.
class Confetti extends StatefulWidget {
  const Confetti({super.key, this.particleCount = 140});

  final int particleCount;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 4500);

  late final AnimationController _controller =
      AnimationController(vsync: this, duration: _duration)..forward();
  late final List<_Particle> _particles = _createParticles();

  List<_Particle> _createParticles() {
    final random = Random();
    final colors = [
      AppColors.violet,
      AppColors.magenta,
      AppColors.cyan,
      AppColors.win,
      AppColors.draw,
      Move.rock.color,
    ];
    return List.generate(widget.particleCount, (_) {
      // Mostly upward, fanning out to both sides.
      final angle = -pi / 2 + (random.nextDouble() - 0.5) * pi * 0.9;
      final speed = 0.7 + random.nextDouble() * 1.0;
      return _Particle(
        originX: 0.5 + (random.nextDouble() - 0.5) * 0.2,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        color: colors[random.nextInt(colors.length)],
        size: 7 + random.nextDouble() * 7,
        spin: (random.nextDouble() - 0.5) * 14,
        phase: random.nextDouble() * 2 * pi,
        round: random.nextDouble() < 0.3,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(
            _controller,
            _particles,
            _duration.inMilliseconds / 1000,
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.originX,
    required this.velocity,
    required this.color,
    required this.size,
    required this.spin,
    required this.phase,
    required this.round,
  });

  final double originX;
  // Measured in screen heights per second, so bursts look alike on any screen.
  final Offset velocity;
  final Color color;
  final double size;
  final double spin;
  final double phase;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.animation, this.particles, this.seconds)
      : super(repaint: animation);

  final Animation<double> animation;
  final List<_Particle> particles;
  final double seconds;

  static const _gravity = 1.3;
  static const _drag = 1.5;
  static const _originY = 0.4;

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;
    if (progress == 0 || progress == 1) return;

    final t = progress * seconds;
    final h = size.height;
    // Air drag: displacement follows v/k·(1−e^(−kt)) and gravity settles into
    // a gentle terminal fall.
    final dragged = (1 - exp(-_drag * t)) / _drag;
    final fall = _gravity / _drag * (t - dragged);
    final opacity = progress < 0.7 ? 1.0 : (1 - progress) / 0.3;
    final paint = Paint();

    for (final p in particles) {
      final x = p.originX * size.width +
          p.velocity.dx * dragged * h +
          sin(t * 5 + p.phase) * 10;
      final y = _originY * h + (p.velocity.dy * dragged + fall) * h;

      paint.color = p.color.withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * t);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size * 0.35, paint);
      } else {
        // Squash the height over time so the pieces look like they flutter.
        final flutter = 0.3 + 0.7 * cos(t * 7 + p.phase).abs();
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.size,
            height: p.size * 0.6 * flutter,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
