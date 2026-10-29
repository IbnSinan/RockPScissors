import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:rock_paper_scissors/game/stats_controller.dart';
import 'package:rock_paper_scissors/screens/home_screen.dart';
import 'package:rock_paper_scissors/theme/app_theme.dart';
import 'package:rock_paper_scissors/widgets/animated_background.dart';

class RockPaperScissorsApp extends StatelessWidget {
  const RockPaperScissorsApp({
    super.key,
    required this.stats,
    this.useGoogleFonts = true,
  });

  final StatsController stats;

  /// Tests switch this off because they can't download fonts.
  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rock Paper Scissors',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(useGoogleFonts: useGoogleFonts),
      // One shared background behind every screen, so it never jumps
      // during page transitions.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: AnimatedBackground(child: child ?? const SizedBox.shrink()),
      ),
      home: HomeScreen(stats: stats),
    );
  }
}
