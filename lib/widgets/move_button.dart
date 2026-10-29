import 'package:flutter/material.dart';

import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/widgets/pressable.dart';

/// One of the three big buttons you throw a hand with.
class MoveButton extends StatelessWidget {
  const MoveButton({
    super.key,
    required this.move,
    required this.onTap,
    this.selected = false,
    this.showHotkey = false,
    this.compact = false,
  });

  final Move move;
  final VoidCallback? onTap;
  final bool selected;
  final bool showHotkey;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = move.color;

    return Pressable(
      onTap: onTap,
      pressedScale: 0.92,
      child: AnimatedOpacity(
        opacity: onTap == null && !selected ? 0.45 : 1,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(vertical: compact ? 12 : 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: selected ? 0.45 : 0.22),
                color.withValues(alpha: selected ? 0.18 : 0.05),
              ],
            ),
            border: Border.all(
              color: color.withValues(alpha: selected ? 0.95 : 0.45),
              width: selected ? 2 : 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: selected ? 0.4 : 0.12),
                blurRadius: selected ? 24 : 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                move.emoji,
                style: TextStyle(fontSize: compact ? 34 : 42, height: 1.2),
              ),
              const SizedBox(height: 6),
              Text(
                move.label,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (showHotkey) ...[
                const SizedBox(height: 6),
                _KeyCap(move.hotkey),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyCap extends StatelessWidget {
  const _KeyCap(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
        color: AppColors.surface,
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelSmall
            ?.copyWith(color: AppColors.textFaint, fontWeight: FontWeight.w600),
      ),
    );
  }
}
