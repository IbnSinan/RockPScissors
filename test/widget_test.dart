import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/rock_paper_scissors.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RockPaperScissorsApp(stats: StatsController(), useGoogleFonts: false),
    );
    // The background loops forever, so pump a fixed time instead of settling.
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('home screen offers match options', (tester) async {
    await pumpApp(tester);

    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('Sprint'), findsOneWidget);
    expect(find.text('Mind Reader'), findsOneWidget);
    expect(find.text('Your record'.toUpperCase()), findsOneWidget);
  });

  testWidgets('playing a round reveals a result', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Sprint'));
    await tester.tap(find.text('PLAY'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Make your move'), findsOneWidget);
    expect(find.text('First to 3 wins the match'), findsOneWidget);

    await tester.tap(find.text('Paper'));
    await tester.pump();
    expect(find.text('Rock…'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 950));
    await tester.pump(const Duration(milliseconds: 700));

    expect(
      find.textContaining(
          RegExp(r"You win the round!|CPU takes the round|It's a draw")),
      findsOneWidget,
    );
    expect(find.text('Round 1'), findsOneWidget);
  });
}
