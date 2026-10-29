# Rock Paper Scissors

A polished Rock Paper Scissors game built with Flutter. Pick a hand, watch both fists
pump "Rock… Paper… Scissors…", and race the machine to the target score.

## Features

- **Tap-to-throw** hand buttons with a shake-and-reveal animation for every round
- **Match length**: first to 3 (Sprint), 5 (Standard) or 10 (Marathon)
- **Two opponents**
  - 🎲 *Random Bot*: pure luck
  - 🧠 *Mind Reader*: learns your habits from past rounds and counters them
- Live scoreboard with progress bars, win-streak counter and recent-round history
- Result screen with match stats, a personal-best banner and confetti when you win
- Lifetime record (wins, losses, best streak) saved on the device
- Keyboard shortcuts on desktop and web: `R` `P` `S` (or `1` `2` `3`) to throw,
  `Enter` to start or play again, `Esc` to leave
- Works on phones and desktop, with haptic feedback on mobile

## Running

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test
```

## Project layout

```
lib/
  main.dart                 app entry point
  rock_paper_scissors.dart  MaterialApp, theme and shared background
  game/                     rules, CPU opponents, match state, saved stats
  screens/                  home, game and result screens
  widgets/                  reusable UI pieces (cards, buttons, confetti, …)
  theme/                    colors, fonts and page transitions
```
