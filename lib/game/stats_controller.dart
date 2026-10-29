import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rock_paper_scissors/game/match_state.dart';

@immutable
class LifetimeStats {
  const LifetimeStats({
    this.matchesWon = 0,
    this.matchesLost = 0,
    this.bestStreak = 0,
  });

  final int matchesWon;
  final int matchesLost;
  final int bestStreak;

  int get matchesPlayed => matchesWon + matchesLost;
}

/// The player's record across app launches, saved on the device.
class StatsController extends ValueNotifier<LifetimeStats> {
  StatsController() : super(const LifetimeStats());

  static const _wonKey = 'stats.matchesWon';
  static const _lostKey = 'stats.matchesLost';
  static const _streakKey = 'stats.bestStreak';

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = LifetimeStats(
        matchesWon: prefs.getInt(_wonKey) ?? 0,
        matchesLost: prefs.getInt(_lostKey) ?? 0,
        bestStreak: prefs.getInt(_streakKey) ?? 0,
      );
    } catch (error) {
      // Stats are a bonus; the game still works if storage is unavailable.
      debugPrint('Could not load stats: $error');
    }
  }

  /// Adds a finished match to the record. Returns true when the match set a
  /// new best winning streak worth celebrating.
  Future<bool> recordMatch(MatchState match) async {
    final previous = value;
    value = LifetimeStats(
      matchesWon: previous.matchesWon + (match.playerWon ? 1 : 0),
      matchesLost: previous.matchesLost + (match.playerWon ? 0 : 1),
      bestStreak: max(previous.bestStreak, match.bestStreak),
    );
    await _save();
    return match.bestStreak > previous.bestStreak && match.bestStreak >= 3;
  }

  Future<void> reset() async {
    value = const LifetimeStats();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        prefs.setInt(_wonKey, value.matchesWon),
        prefs.setInt(_lostKey, value.matchesLost),
        prefs.setInt(_streakKey, value.bestStreak),
      ]);
    } catch (error) {
      debugPrint('Could not save stats: $error');
    }
  }
}
