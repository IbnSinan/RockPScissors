import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/utils/device.dart';
import 'package:rock_paper_scissors/widgets/buttons.dart';

/// Asks a yes/no question. Resolves to true only if the user confirms.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancel',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lose,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<void> showRulesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (context) => const _RulesSheet(),
  );
}

class _RulesSheet extends StatelessWidget {
  const _RulesSheet();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: BoxDecoration(
          color: AppColors.dialog,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.border),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'How to play',
                style:
                    text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              for (final move in Move.values) _RuleRow(winner: move),
              const SizedBox(height: 8),
              const _Tip(
                  '🏁', 'Win a round to score a point. Draws score nothing.'),
              const _Tip('🏆', 'First to the target score wins the match.'),
              const _Tip(
                  '🧠', 'The Mind Reader learns your patterns. Mix it up!'),
              if (prefersKeyboardHints)
                const _Tip(
                  '⌨️',
                  'Press R, P, S (or 1, 2, 3) to throw and Esc to leave.',
                ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Got it',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.winner});

  final Move winner;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.titleMedium;
    final loser = winner.beats;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Text(winner.emoji, style: const TextStyle(fontSize: 26, height: 1.2)),
          const SizedBox(width: 14),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: winner.label,
                    style: TextStyle(
                      color: winner.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(text: ' ${winner.winVerb} '),
                  TextSpan(
                    text: loser.label,
                    style: TextStyle(
                      color: loser.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              style: text,
            ),
          ),
          Opacity(
            opacity: 0.5,
            child: Text(loser.emoji,
                style: const TextStyle(fontSize: 22, height: 1.2)),
          ),
        ],
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip(this.emoji, this.message);

  final String emoji;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18, height: 1.3)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
