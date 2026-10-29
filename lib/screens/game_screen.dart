import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rock_paper_scissors/game/match_state.dart';
import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/screens/result_screen.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/utils/device.dart';
import 'package:rock_paper_scissors/widgets/dialogs.dart';
import 'package:rock_paper_scissors/widgets/glass_card.dart';
import 'package:rock_paper_scissors/widgets/hand_avatar.dart';
import 'package:rock_paper_scissors/widgets/move_button.dart';
import 'package:rock_paper_scissors/widgets/page_frame.dart';
import 'package:rock_paper_scissors/widgets/scoreboard.dart';

enum _Phase { ready, shaking, revealed }

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.settings, required this.stats});

  final MatchSettings settings;
  final StatsController stats;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const _chant = ['Rock…', 'Paper…', 'Scissors…'];
  static const _shortcuts = {
    SingleActivator(LogicalKeyboardKey.keyR): Move.rock,
    SingleActivator(LogicalKeyboardKey.digit1): Move.rock,
    SingleActivator(LogicalKeyboardKey.keyP): Move.paper,
    SingleActivator(LogicalKeyboardKey.digit2): Move.paper,
    SingleActivator(LogicalKeyboardKey.keyS): Move.scissors,
    SingleActivator(LogicalKeyboardKey.digit3): Move.scissors,
  };

  late final MatchState _match = MatchState(widget.settings);

  /// Both fists pump three times before the reveal.
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// Pops the revealed hands into place.
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: 1,
  );

  _Phase _phase = _Phase.ready;
  Move? _pick;
  RoundResult? _lastRound;

  bool get _canPlay => _phase != _Phase.shaking && !_match.isOver;

  @override
  void dispose() {
    _shake.dispose();
    _pop.dispose();
    super.dispose();
  }

  Future<void> _play(Move move) async {
    if (!_canPlay) return;
    playHaptic(HapticFeedback.selectionClick);
    setState(() {
      _phase = _Phase.shaking;
      _pick = move;
    });

    await _shake.forward(from: 0);
    if (!mounted) return;

    final round = _match.play(move);
    setState(() {
      _phase = _Phase.revealed;
      _lastRound = round;
    });
    _pop.forward(from: 0);
    playHaptic(switch (round.outcome) {
      Outcome.win => HapticFeedback.mediumImpact,
      Outcome.lose => HapticFeedback.heavyImpact,
      Outcome.draw => HapticFeedback.lightImpact,
    });

    if (_match.isOver) await _finishMatch();
  }

  Future<void> _finishMatch() async {
    final newBestStreak = await widget.stats.recordMatch(_match);
    // Let the deciding round sink in before switching screens.
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          match: _match,
          stats: widget.stats,
          newBestStreak: newBestStreak,
        ),
      ),
    );
  }

  Future<void> _requestExit() async {
    if (_match.rounds.isEmpty || _match.isOver) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await showConfirmDialog(
      context,
      title: 'Leave this match?',
      message: 'Your score in this match will be lost.',
      confirmLabel: 'Leave',
      cancelLabel: 'Keep playing',
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).height < 760;

    return PopScope(
      canPop: _match.rounds.isEmpty || _match.isOver,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestExit();
      },
      child: Scaffold(
        body: CallbackShortcuts(
          bindings: {
            for (final entry in _shortcuts.entries)
              entry.key: () => _play(entry.value),
            const SingleActivator(LogicalKeyboardKey.escape): _requestExit,
          },
          child: Focus(
            autofocus: true,
            child: PageFrame(
              children: [
                Column(
                  children: [
                    _buildTopBar(text),
                    const SizedBox(height: 14),
                    Scoreboard(
                      playerScore: _match.playerScore,
                      cpuScore: _match.cpuScore,
                      target: widget.settings.targetScore,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildArena(text, compact),
                const SizedBox(height: 16),
                Column(
                  children: [
                    _History(
                      rounds: _match.rounds,
                      streak: _match.currentStreak,
                    ),
                    SizedBox(height: compact ? 12 : 18),
                    _buildMoveButtons(compact),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(TextTheme text) {
    final roundNumber =
        _match.rounds.length + (_phase == _Phase.revealed ? 0 : 1);
    final opponent = widget.settings.opponent;
    return Row(
      children: [
        IconButton(
          tooltip: 'Leave match',
          onPressed: _requestExit,
          icon: const Icon(Icons.close_rounded),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'Round $roundNumber',
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '${opponent.emoji} ${opponent.label}',
                style: text.labelLarge?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'How to play',
          onPressed: () => showRulesSheet(context),
          icon: const Icon(Icons.question_mark_rounded),
        ),
      ],
    );
  }

  Widget _buildArena(TextTheme text, bool compact) {
    final round = _phase == _Phase.revealed ? _lastRound : null;
    final glow = round == null ? null : AppColors.forOutcome(round.outcome);

    return GlassCard(
      borderColor: glow?.withValues(alpha: 0.55),
      glowColor: glow,
      padding:
          EdgeInsets.fromLTRB(16, compact ? 14 : 20, 16, compact ? 16 : 22),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final handSize = min(
                compact ? 104.0 : 136.0,
                (constraints.maxWidth - 56) / 2,
              );
              return Row(
                children: [
                  Expanded(
                    child: _buildHand(
                      text,
                      label: 'You',
                      move: round?.player,
                      size: handSize,
                      outcome: round?.outcome,
                      mirrored: false,
                    ),
                  ),
                  const _VsBadge(),
                  Expanded(
                    child: _buildHand(
                      text,
                      label: 'CPU',
                      move: round?.cpu,
                      size: handSize,
                      outcome: round?.outcome.reversed,
                      mirrored: true,
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: compact ? 12 : 18),
          _buildStatus(text),
        ],
      ),
    );
  }

  Widget _buildHand(
    TextTheme text, {
    required String label,
    required Move? move,
    required double size,
    required Outcome? outcome,
    required bool mirrored,
  }) {
    final hand = HandAvatar(
      emoji: move?.emoji ?? Move.rock.emoji,
      color: move?.color,
      size: size,
      highlighted: outcome == Outcome.win,
      dimmed: outcome == Outcome.lose,
      mirrored: mirrored,
    );

    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: text.labelLarge?.copyWith(
            color: AppColors.textMuted,
            letterSpacing: 2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: Listenable.merge([_shake, _pop]),
          child: hand,
          builder: (context, child) {
            if (_phase == _Phase.shaking) {
              final bounce = sin(_shake.value * 3 * pi).abs();
              return Transform.translate(
                offset: Offset(0, -bounce * size * 0.2),
                child: Transform.rotate(
                  angle: (mirrored ? 1 : -1) * bounce * 0.25,
                  child: child,
                ),
              );
            }
            final pop = Curves.elasticOut.transform(_pop.value);
            return Transform.scale(scale: 0.6 + 0.4 * pop, child: child);
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 24,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              move?.label ?? '',
              key: ValueKey(move),
              style: text.titleMedium?.copyWith(
                color: move?.color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatus(TextTheme text) {
    return AnimatedBuilder(
      animation: _shake,
      builder: (context, _) {
        final (title, subtitle, color) = _statusLines();
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.85, end: 1).animate(animation),
              child: child,
            ),
          ),
          child: Column(
            key: ValueKey('$title|$subtitle'),
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        );
      },
    );
  }

  (String, String, Color) _statusLines() {
    switch (_phase) {
      case _Phase.ready:
        return (
          'Make your move',
          'First to ${widget.settings.targetScore} wins the match',
          AppColors.text,
        );
      case _Phase.shaking:
        final beat =
            min(_chant.length - 1, (_shake.value * _chant.length).floor());
        return (_chant[beat], 'You picked ${_pick!.label}', AppColors.text);
      case _Phase.revealed:
        final round = _lastRound!;
        final color = AppColors.forOutcome(round.outcome);
        if (_match.isOver) {
          return (
            _match.playerWon ? 'You won the match! 🎉' : 'The machine wins!',
            round.description,
            color,
          );
        }
        final title = switch (round.outcome) {
          Outcome.win => 'You win the round!',
          Outcome.lose => 'CPU takes the round',
          Outcome.draw => "It's a draw",
        };
        return (title, round.description, color);
    }
  }

  Widget _buildMoveButtons(bool compact) {
    return Row(
      children: [
        for (final move in Move.values) ...[
          if (move != Move.values.first) const SizedBox(width: 12),
          Expanded(
            child: MoveButton(
              move: move,
              compact: compact,
              showHotkey: prefersKeyboardHints,
              selected: _phase != _Phase.ready && _pick == move,
              onTap: _canPlay ? () => _play(move) : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _VsBadge extends StatelessWidget {
  const _VsBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      margin: const EdgeInsets.only(bottom: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceStrong,
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'VS',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
      ),
    );
  }
}

/// The most recent rounds, newest first, plus the current win streak.
class _History extends StatelessWidget {
  const _History({required this.rounds, required this.streak});

  final List<RoundResult> rounds;
  final int streak;

  static const _dotSize = 36.0;
  static const _gap = 8.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'RECENT ROUNDS',
              style: text.labelMedium?.copyWith(
                color: AppColors.textFaint,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: streak >= 2
                  ? _StreakChip(key: ValueKey(streak), streak: streak)
                  : const SizedBox(height: 26),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: _dotSize,
          child: rounds.isEmpty
              ? Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Your rounds will show up here.',
                    style:
                        text.bodyMedium?.copyWith(color: AppColors.textFaint),
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final fits =
                        ((constraints.maxWidth + _gap) / (_dotSize + _gap))
                            .floor();
                    final recent = rounds.reversed.take(fits).toList();
                    return Row(
                      children: [
                        for (var i = 0; i < recent.length; i++)
                          Padding(
                            // Key by round number so only the newest dot animates in.
                            key: ValueKey(rounds.length - i),
                            padding: const EdgeInsets.only(right: _gap),
                            child: _HistoryDot(
                              round: recent[i],
                              number: rounds.length - i,
                            ),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _HistoryDot extends StatelessWidget {
  const _HistoryDot({required this.round, required this.number});

  final RoundResult round;
  final int number;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forOutcome(round.outcome);
    final verdict = switch (round.outcome) {
      Outcome.win => 'won',
      Outcome.lose => 'lost',
      Outcome.draw => 'draw',
    };
    return Tooltip(
      message:
          'Round $number: ${round.player.label} vs ${round.cpu.label} ($verdict)',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Container(
          width: _History._dotSize,
          height: _History._dotSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.16),
            border: Border.all(color: color.withValues(alpha: 0.8), width: 1.8),
          ),
          child: Text(
            round.player.emoji,
            style: const TextStyle(fontSize: 16, height: 1.2),
          ),
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({super.key, required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        gradient: LinearGradient(
          colors: [
            Move.rock.color.withValues(alpha: 0.35),
            AppColors.magenta.withValues(alpha: 0.35),
          ],
        ),
        border: Border.all(color: Move.rock.color.withValues(alpha: 0.7)),
      ),
      child: Text(
        '🔥 $streak in a row',
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
