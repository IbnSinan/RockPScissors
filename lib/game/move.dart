import 'package:flutter/painting.dart';

/// The three hands you can throw.
enum Move {
  rock(label: 'Rock', emoji: '✊', hotkey: 'R', color: Color(0xFFFF9447)),
  paper(label: 'Paper', emoji: '✋', hotkey: 'P', color: Color(0xFF3DD6F5)),
  scissors(
      label: 'Scissors', emoji: '✌️', hotkey: 'S', color: Color(0xFFFF5CAD));

  const Move({
    required this.label,
    required this.emoji,
    required this.hotkey,
    required this.color,
  });

  final String label;
  final String emoji;
  final String hotkey;
  final Color color;

  /// The move this one defeats.
  Move get beats => switch (this) {
        Move.rock => Move.scissors,
        Move.paper => Move.rock,
        Move.scissors => Move.paper,
      };

  /// The move that defeats this one.
  Move get losesTo => switch (this) {
        Move.rock => Move.paper,
        Move.paper => Move.scissors,
        Move.scissors => Move.rock,
      };

  /// How this move wins, as in "Rock crushes Scissors".
  String get winVerb => switch (this) {
        Move.rock => 'crushes',
        Move.paper => 'covers',
        Move.scissors => 'cut',
      };

  Outcome against(Move other) {
    if (other == this) return Outcome.draw;
    return beats == other ? Outcome.win : Outcome.lose;
  }
}

/// A round's result from the player's point of view.
enum Outcome {
  win,
  lose,
  draw;

  /// The same result seen from the other side.
  Outcome get reversed => switch (this) {
        Outcome.win => Outcome.lose,
        Outcome.lose => Outcome.win,
        Outcome.draw => Outcome.draw,
      };
}
