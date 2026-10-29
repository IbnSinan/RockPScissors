import 'dart:math';

import 'package:rock_paper_scissors/game/move.dart';

/// Who the player is up against.
enum Opponent {
  randomBot(
    label: 'Random Bot',
    emoji: '🎲',
    description: 'Picks completely at random. Pure luck!',
  ),
  mindReader(
    label: 'Mind Reader',
    emoji: '🧠',
    description: 'Learns your habits and counters them. Stay unpredictable!',
  );

  const Opponent({
    required this.label,
    required this.emoji,
    required this.description,
  });

  final String label;
  final String emoji;
  final String description;
}

/// Chooses the computer's moves.
///
/// The Random Bot plays uniformly at random. The Mind Reader tracks which move
/// the player favours (overall, and right after each move) and usually throws
/// whatever beats its best guess. It only ever looks at past rounds.
class CpuPlayer {
  CpuPlayer(this.opponent, {Random? random}) : _random = random ?? Random();

  final Opponent opponent;
  final Random _random;

  /// How often the Mind Reader trusts its prediction instead of guessing.
  static const _confidence = 0.75;

  final _frequency = List<int>.filled(Move.values.length, 0);
  // _followUps[a][b] counts how often the player threw b right after a.
  final _followUps = List.generate(
    Move.values.length,
    (_) => List<int>.filled(Move.values.length, 0),
  );
  Move? _previous;

  Move nextMove() {
    final guess = opponent == Opponent.mindReader ? _predictPlayer() : null;
    if (guess == null || _random.nextDouble() > _confidence) {
      return _randomMove();
    }
    return guess.losesTo;
  }

  /// Tells the CPU what the player just threw so it can learn from it.
  void observe(Move playerMove) {
    final previous = _previous;
    if (previous != null) _followUps[previous.index][playerMove.index]++;
    _frequency[playerMove.index]++;
    _previous = playerMove;
  }

  Move? _predictPlayer() {
    if (_frequency.fold(0, (sum, count) => sum + count) < 3) return null;

    final previous = _previous;
    final scores = [
      for (final move in Move.values)
        _frequency[move.index] +
            (previous == null ? 0 : 2 * _followUps[previous.index][move.index]),
    ];
    final best = scores.reduce(max);
    final candidates = [
      for (final move in Move.values)
        if (scores[move.index] == best) move,
    ];
    // A three-way tie means there's no pattern to exploit yet.
    if (candidates.length == Move.values.length) return null;
    return candidates[_random.nextInt(candidates.length)];
  }

  Move _randomMove() => Move.values[_random.nextInt(Move.values.length)];
}
