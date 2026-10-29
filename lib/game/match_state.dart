import 'dart:collection';
import 'dart:math';

import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/game/opponent.dart';

class MatchSettings {
  const MatchSettings({
    this.targetScore = 5,
    this.opponent = Opponent.randomBot,
  });

  final int targetScore;
  final Opponent opponent;
}

class RoundResult {
  const RoundResult({required this.player, required this.cpu});

  final Move player;
  final Move cpu;

  Outcome get outcome => player.against(cpu);

  /// A short explanation, e.g. "Paper covers Rock".
  String get description => switch (outcome) {
        Outcome.win => '${player.label} ${player.winVerb} ${cpu.label}',
        Outcome.lose => '${cpu.label} ${cpu.winVerb} ${player.label}',
        Outcome.draw => 'You both threw ${player.label}',
      };
}

/// Scores and history for one match: first to [MatchSettings.targetScore] wins.
class MatchState {
  MatchState(this.settings, {Random? random})
      : _cpu = CpuPlayer(settings.opponent, random: random);

  final MatchSettings settings;
  final CpuPlayer _cpu;
  final List<RoundResult> _rounds = [];

  int _playerScore = 0;
  int _cpuScore = 0;
  int _currentStreak = 0;
  int _bestStreak = 0;

  int get playerScore => _playerScore;
  int get cpuScore => _cpuScore;

  /// Rounds the player has won in a row (draws don't break a streak).
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;

  UnmodifiableListView<RoundResult> get rounds => UnmodifiableListView(_rounds);

  bool get isOver =>
      _playerScore >= settings.targetScore || _cpuScore >= settings.targetScore;
  bool get playerWon => _playerScore >= settings.targetScore;

  int get draws => _rounds.where((r) => r.outcome == Outcome.draw).length;
  double get winRate => _rounds.isEmpty ? 0 : _playerScore / _rounds.length;

  /// The move the player threw most often, or null before the first round.
  Move? get favoriteMove {
    if (_rounds.isEmpty) return null;
    final counts = {for (final move in Move.values) move: 0};
    for (final round in _rounds) {
      counts.update(round.player, (count) => count + 1);
    }
    return Move.values.reduce((a, b) => counts[b]! > counts[a]! ? b : a);
  }

  RoundResult play(Move playerMove) {
    if (isOver) throw StateError('The match is already over.');

    final round = RoundResult(player: playerMove, cpu: _cpu.nextMove());
    _cpu.observe(playerMove);
    _rounds.add(round);

    switch (round.outcome) {
      case Outcome.win:
        _playerScore++;
        _currentStreak++;
        _bestStreak = max(_bestStreak, _currentStreak);
      case Outcome.lose:
        _cpuScore++;
        _currentStreak = 0;
      case Outcome.draw:
        break;
    }
    return round;
  }
}
