import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:rock_paper_scissors/game/match_state.dart';
import 'package:rock_paper_scissors/game/move.dart';
import 'package:rock_paper_scissors/game/opponent.dart';

void main() {
  group('Move', () {
    test('follows the classic rules', () {
      expect(Move.rock.against(Move.scissors), Outcome.win);
      expect(Move.paper.against(Move.rock), Outcome.win);
      expect(Move.scissors.against(Move.paper), Outcome.win);

      expect(Move.rock.against(Move.paper), Outcome.lose);
      expect(Move.paper.against(Move.scissors), Outcome.lose);
      expect(Move.scissors.against(Move.rock), Outcome.lose);

      for (final move in Move.values) {
        expect(move.against(move), Outcome.draw);
        expect(move.losesTo.beats, move);
      }
    });

    test('describes rounds from the winner\'s side', () {
      expect(
        const RoundResult(player: Move.rock, cpu: Move.scissors).description,
        'Rock crushes Scissors',
      );
      expect(
        const RoundResult(player: Move.rock, cpu: Move.paper).description,
        'Paper covers Rock',
      );
      expect(
        const RoundResult(player: Move.paper, cpu: Move.paper).description,
        'You both threw Paper',
      );
    });
  });

  group('MatchState', () {
    test('ends as soon as someone reaches the target', () {
      final match =
          MatchState(const MatchSettings(targetScore: 3), random: Random(1));
      while (!match.isOver) {
        match.play(Move.rock);
      }

      expect(max(match.playerScore, match.cpuScore), 3);
      expect(match.playerWon, match.playerScore == 3);
      expect(
        match.rounds.length,
        match.playerScore + match.cpuScore + match.draws,
      );
      expect(match.favoriteMove, Move.rock);
      expect(() => match.play(Move.rock), throwsStateError);
    });

    test('tracks the longest winning streak, ignoring draws', () {
      final random = Random(42);
      final match =
          MatchState(const MatchSettings(targetScore: 10), random: random);
      while (!match.isOver) {
        match.play(Move.values[random.nextInt(3)]);
      }

      var streak = 0;
      var best = 0;
      for (final round in match.rounds) {
        if (round.outcome == Outcome.win) best = max(best, ++streak);
        if (round.outcome == Outcome.lose) streak = 0;
      }
      expect(match.bestStreak, best);
      expect(match.currentStreak, streak);
    });
  });

  group('CpuPlayer', () {
    int paperCountAgainstRockSpammer(Opponent opponent) {
      final cpu = CpuPlayer(opponent, random: Random(7));
      var paper = 0;
      for (var i = 0; i < 300; i++) {
        if (cpu.nextMove() == Move.paper) paper++;
        cpu.observe(Move.rock);
      }
      return paper;
    }

    test('Mind Reader learns to counter a predictable player', () {
      // 75% counters plus a third of the random picks, so about 250 of 300.
      expect(
          paperCountAgainstRockSpammer(Opponent.mindReader), greaterThan(220));
    });

    test('Random Bot does not adapt', () {
      expect(paperCountAgainstRockSpammer(Opponent.randomBot),
          inInclusiveRange(70, 130));
    });
  });
}
