import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/widgets/glass_card.dart';

/// You vs CPU, with a progress bar toward the target score for each side.
class Scoreboard extends StatelessWidget {
  const Scoreboard({
    super.key,
    required this.playerScore,
    required this.cpuScore,
    required this.target,
  });

  final int playerScore;
  final int cpuScore;
  final int target;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: _ScoreSide(
              name: 'You',
              emoji: '😎',
              score: playerScore,
              target: target,
              color: AppColors.cyan,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Text(
                  'VS',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textFaint,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'to $target',
                  style: text.labelSmall?.copyWith(color: AppColors.textFaint),
                ),
              ],
            ),
          ),
          Expanded(
            child: _ScoreSide(
              name: 'CPU',
              emoji: '🤖',
              score: cpuScore,
              target: target,
              color: AppColors.magenta,
              alignEnd: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreSide extends StatelessWidget {
  const _ScoreSide({
    required this.name,
    required this.emoji,
    required this.score,
    required this.target,
    required this.color,
    this.alignEnd = false,
  });

  final String name;
  final String emoji;
  final int score;
  final int target;
  final Color color;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    final avatar = Container(
      width: 42,
      height: 42,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
        border: Border.all(color: color.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Text(emoji, style: const TextStyle(fontSize: 22, height: 1.2)),
    );

    final details = Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          name.toUpperCase(),
          style: text.labelMedium?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutBack,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.3, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            '$score',
            key: ValueKey(score),
            style: text.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ),
      ],
    );

    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment:
              alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: alignEnd
              ? [details, const SizedBox(width: 10), avatar]
              : [avatar, const SizedBox(width: 10), details],
        ),
        const SizedBox(height: 10),
        _ProgressSegments(
          filled: score,
          total: target,
          color: color,
          reversed: alignEnd,
        ),
      ],
    );
  }
}

class _ProgressSegments extends StatelessWidget {
  const _ProgressSegments({
    required this.filled,
    required this.total,
    required this.color,
    this.reversed = false,
  });

  final int filled;
  final int total;
  final Color color;
  final bool reversed;

  @override
  Widget build(BuildContext context) {
    final segments = [
      for (var i = 0; i < total; i++)
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: i < filled ? color : Colors.white.withValues(alpha: 0.12),
              boxShadow: [
                if (i < filled)
                  BoxShadow(color: color.withValues(alpha: 0.6), blurRadius: 8),
              ],
            ),
          ),
        ),
    ];
    return Row(children: reversed ? segments.reversed.toList() : segments);
  }
}
