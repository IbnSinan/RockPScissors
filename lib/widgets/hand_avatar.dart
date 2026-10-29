import 'package:flutter/material.dart';

/// A glowing orb holding a hand emoji. Without a [color] it shows neutral.
class HandAvatar extends StatelessWidget {
  const HandAvatar({
    super.key,
    required this.emoji,
    required this.size,
    this.color,
    this.highlighted = false,
    this.dimmed = false,
    this.mirrored = false,
  });

  final String emoji;
  final double size;
  final Color? color;
  final bool highlighted;
  final bool dimmed;
  final bool mirrored;

  static const _duration = Duration(milliseconds: 350);

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Colors.white;
    final neutral = color == null;

    return AnimatedScale(
      scale: dimmed
          ? 0.88
          : highlighted
              ? 1.06
              : 1,
      duration: _duration,
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: dimmed ? 0.45 : 1,
        duration: _duration,
        child: AnimatedContainer(
          duration: _duration,
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: neutral ? 0.10 : 0.38),
                accent.withValues(alpha: neutral ? 0.03 : 0.10),
              ],
            ),
            border: Border.all(
              color: accent.withValues(alpha: neutral ? 0.18 : 0.7),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(
                  alpha: highlighted
                      ? 0.6
                      : neutral
                          ? 0
                          : 0.22,
                ),
                blurRadius: highlighted ? 44 : 24,
              ),
            ],
          ),
          child: Transform.flip(
            flipX: mirrored,
            child: Text(
              emoji,
              style: TextStyle(fontSize: size * 0.46, height: 1.2),
            ),
          ),
        ),
      ),
    );
  }
}
