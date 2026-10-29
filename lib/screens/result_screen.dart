import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rock_paper_scissors/game/match_state.dart';
import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/screens/game_screen.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/widgets/buttons.dart';
import 'package:rock_paper_scissors/widgets/confetti.dart';
import 'package:rock_paper_scissors/widgets/fade_up.dart';
import 'package:rock_paper_scissors/widgets/glass_card.dart';
import 'package:rock_paper_scissors/widgets/gradient_text.dart';
import 'package:rock_paper_scissors/widgets/page_frame.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.match,
    required this.stats,
    required this.newBestStreak,
  });

  final MatchState match;
  final StatsController stats;
  final bool newBestStreak;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  @override
  void dispose() {
    _intro.dispose();
    _spin.dispose();
    super.dispose();
  }

  void _playAgain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          settings: widget.match.settings,
          stats: widget.stats,
        ),
      ),
    );
  }

  void _goHome() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final match = widget.match;
    final won = match.playerWon;
    final accent = won ? AppColors.win : AppColors.lose;
    final (mine, theirs) = (match.playerScore, match.cpuScore);

    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): _playAgain,
          const SingleActivator(LogicalKeyboardKey.escape): _goHome,
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              PageFrame(
                children: [
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      ScaleTransition(
                        scale: _intro.drive(
                          CurveTween(
                            curve: const Interval(0, 0.6,
                                curve: Curves.elasticOut),
                          ),
                        ),
                        child: _Emblem(
                          emoji: won ? '🏆' : '🤖',
                          color: accent,
                          spin: _spin,
                        ),
                      ),
                      FadeUp(
                        animation: _intro,
                        begin: 0.2,
                        end: 0.7,
                        child: Column(
                          children: [
                            GradientText(
                              won ? 'VICTORY!' : 'DEFEATED',
                              gradient: LinearGradient(
                                colors: won
                                    ? [AppColors.win, AppColors.cyan]
                                    : [AppColors.lose, AppColors.magenta],
                              ),
                              style: text.displaySmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              won
                                  ? 'You beat the machine $mine – $theirs'
                                  : 'The machine wins $theirs – $mine. Run it back?',
                              textAlign: TextAlign.center,
                              style: text.titleMedium?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  FadeUp(
                    animation: _intro,
                    begin: 0.35,
                    end: 0.85,
                    child: Column(
                      children: [
                        _MatchSummary(match: match),
                        if (widget.newBestStreak) ...[
                          const SizedBox(height: 12),
                          _RecordBanner(streak: match.bestStreak),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  FadeUp(
                    animation: _intro,
                    begin: 0.5,
                    child: Column(
                      children: [
                        PrimaryButton(
                          label: 'Play again',
                          icon: Icons.replay_rounded,
                          onPressed: _playAgain,
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: 'Home',
                          icon: Icons.home_rounded,
                          onPressed: _goHome,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (won) const Positioned.fill(child: Confetti()),
            ],
          ),
        ),
      ),
    );
  }
}

/// The trophy (or robot) sitting on a slowly turning sunburst.
class _Emblem extends StatelessWidget {
  const _Emblem({required this.emoji, required this.color, required this.spin});

  final String emoji;
  final Color color;
  final Animation<double> spin;

  static const _rays = 14;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          RotationTransition(
            turns: spin,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => const RadialGradient(
                colors: [Colors.white, Colors.transparent],
              ).createShader(bounds),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      for (var i = 0; i < _rays; i++) ...[
                        color.withValues(alpha: 0.35),
                        color.withValues(alpha: 0.35),
                        Colors.transparent,
                        Colors.transparent,
                      ],
                    ],
                    stops: [
                      for (var i = 0; i < _rays; i++) ...[
                        i / _rays,
                        (i + 0.5) / _rays,
                        (i + 0.5) / _rays,
                        (i + 1) / _rays,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: 130,
            height: 130,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: 0.4),
                  color.withValues(alpha: 0.1),
                ],
              ),
              border:
                  Border.all(color: color.withValues(alpha: 0.8), width: 2.5),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 48),
              ],
            ),
            child:
                Text(emoji, style: const TextStyle(fontSize: 64, height: 1.2)),
          ),
        ],
      ),
    );
  }
}

class _MatchSummary extends StatelessWidget {
  const _MatchSummary({required this.match});

  final MatchState match;

  @override
  Widget build(BuildContext context) {
    final favorite = match.favoriteMove;
    final draws = match.draws;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      child: Column(
        children: [
          Row(
            children: [
              _SummaryStat(
                value: '${match.rounds.length}',
                label: draws == 1 ? 'Rounds · 1 draw' : 'Rounds · $draws draws',
              ),
              _SummaryStat(
                value: '${(match.winRate * 100).round()}%',
                label: 'Rounds won',
              ),
            ],
          ),
          const Divider(height: 28, color: AppColors.border),
          Row(
            children: [
              _SummaryStat(
                value: '🔥 ${match.bestStreak}',
                label: 'Best streak',
              ),
              _SummaryStat(
                value: favorite == null ? '–' : favorite.emoji,
                label: favorite == null
                    ? 'Go-to move'
                    : 'Go-to: ${favorite.label}',
                color: favorite?.color,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: text.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style:
                text.labelMedium?.copyWith(color: color ?? AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _RecordBanner extends StatelessWidget {
  const _RecordBanner({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.draw.withValues(alpha: 0.12),
        border: Border.all(color: AppColors.draw.withValues(alpha: 0.6)),
      ),
      child: Text(
        '⭐ New personal best: $streak wins in a row!',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.draw,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
