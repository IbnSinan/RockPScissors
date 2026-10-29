import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rock_paper_scissors/game/match_state.dart';
import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/game/opponent.dart';
import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/screens/game_screen.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/utils/device.dart';
import 'package:rock_paper_scissors/widgets/buttons.dart';
import 'package:rock_paper_scissors/widgets/dialogs.dart';
import 'package:rock_paper_scissors/widgets/fade_up.dart';
import 'package:rock_paper_scissors/widgets/glass_card.dart';
import 'package:rock_paper_scissors/widgets/gradient_text.dart';
import 'package:rock_paper_scissors/widgets/hand_avatar.dart';
import 'package:rock_paper_scissors/widgets/page_frame.dart';
import 'package:rock_paper_scissors/widgets/pressable.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.stats});

  final StatsController stats;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const _lengths = [
    (target: 3, name: 'Sprint'),
    (target: 5, name: 'Standard'),
    (target: 10, name: 'Marathon'),
  ];

  int _target = 5;
  Opponent _opponent = Opponent.randomBot;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _float.dispose();
    super.dispose();
  }

  void _startMatch() {
    playHaptic(HapticFeedback.mediumImpact);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          settings: MatchSettings(targetScore: _target, opponent: _opponent),
          stats: widget.stats,
        ),
      ),
    );
  }

  Future<void> _confirmReset() async {
    final reset = await showConfirmDialog(
      context,
      title: 'Reset your record?',
      message: 'Your wins, losses and best streak will go back to zero.',
      confirmLabel: 'Reset',
    );
    if (reset) await widget.stats.reset();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).height < 760;

    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): _startMatch,
        },
        child: Focus(
          autofocus: true,
          child: PageFrame(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'How to play',
                  onPressed: () => showRulesSheet(context),
                  icon: const Icon(Icons.question_mark_rounded),
                ),
              ),
              FadeUp(
                animation: _intro,
                end: 0.6,
                child: Column(
                  children: [
                    _FloatingHands(animation: _float, size: compact ? 64 : 80),
                    SizedBox(height: compact ? 16 : 24),
                    GradientText(
                      'ROCK PAPER\nSCISSORS',
                      gradient: AppColors.titleGradient,
                      textAlign: TextAlign.center,
                      style: text.displayMedium?.copyWith(
                        fontSize: compact ? 40 : 48,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Outsmart the machine.',
                      style: text.titleMedium
                          ?.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FadeUp(
                animation: _intro,
                begin: 0.2,
                end: 0.8,
                child: _buildSettings(text),
              ),
              const SizedBox(height: 20),
              FadeUp(
                animation: _intro,
                begin: 0.35,
                child: Column(
                  children: [
                    PrimaryButton(
                      label: 'Play',
                      icon: Icons.play_arrow_rounded,
                      onPressed: _startMatch,
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder(
                      valueListenable: widget.stats,
                      builder: (context, stats, _) => _RecordCard(
                        stats: stats,
                        onReset: stats.matchesPlayed > 0 ? _confirmReset : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettings(TextTheme text) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('First to'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final (index, length) in _lengths.indexed) ...[
                if (index > 0) const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceTile(
                    title: '${length.target}',
                    subtitle: length.name,
                    selected: _target == length.target,
                    onTap: () => setState(() => _target = length.target),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          const _SectionLabel('Opponent'),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final opponent in Opponent.values) ...[
                if (opponent != Opponent.values.first)
                  const SizedBox(width: 10),
                Expanded(
                  child: _ChoiceTile(
                    title: opponent.emoji,
                    subtitle: opponent.label,
                    selected: _opponent == opponent,
                    onTap: () => setState(() => _opponent = opponent),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: SizedBox(
              key: ValueKey(_opponent),
              width: double.infinity,
              child: Text(
                _opponent.description,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The three hands bobbing gently above the title.
class _FloatingHands extends StatelessWidget {
  const _FloatingHands({required this.animation, required this.size});

  final Animation<double> animation;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final move in Move.values)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: size * 0.12),
                child: Transform.translate(
                  offset: Offset(
                    0,
                    sin((animation.value + move.index / 3) * 2 * pi) *
                        size *
                        0.1,
                  ),
                  child: Transform.rotate(
                    angle:
                        cos((animation.value + move.index / 3) * 2 * pi) * 0.08,
                    child: HandAvatar(
                      emoji: move.emoji,
                      color: move.color,
                      size: size,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.textFaint,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? null : AppColors.surface,
          gradient: selected
              ? LinearGradient(
                  colors: [
                    AppColors.violet.withValues(alpha: 0.6),
                    AppColors.magenta.withValues(alpha: 0.4),
                  ],
                )
              : null,
          border: Border.all(
            color: selected
                ? Colors.white.withValues(alpha: 0.55)
                : AppColors.border,
            width: 1.4,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: text.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(
                color: selected ? AppColors.text : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.stats, required this.onReset});

  final LifetimeStats stats;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 16),
      child: Column(
        children: [
          Row(
            children: [
              const _SectionLabel('Your record'),
              const Spacer(),
              // Keeps the header the same height whether or not Reset shows.
              SizedBox(
                height: 36,
                child: onReset == null
                    ? null
                    : TextButton(
                        onPressed: onReset,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textFaint,
                        ),
                        child: const Text('Reset'),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _RecordStat(
                value: '${stats.matchesWon}',
                label: 'Won',
                color: AppColors.win,
              ),
              _RecordStat(
                value: '${stats.matchesLost}',
                label: 'Lost',
                color: AppColors.lose,
              ),
              _RecordStat(
                value: '🔥 ${stats.bestStreak}',
                label: 'Best streak',
                color: AppColors.draw,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordStat extends StatelessWidget {
  const _RecordStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: text.labelMedium?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
