import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:rock_paper_scissors/game/move.dart';

/// The palette: a deep night-sky background with neon accents.
abstract final class AppColors {
  static const backgroundTop = Color(0xFF1D1452);
  static const backgroundBottom = Color(0xFF07061A);

  static const surface = Color(0x14FFFFFF);
  static const surfaceStrong = Color(0x24FFFFFF);
  static const border = Color(0x26FFFFFF);
  static const dialog = Color(0xFF1C1645);

  static const text = Color(0xFFFFFFFF);
  static const textMuted = Color(0xB3FFFFFF);
  static const textFaint = Color(0x73FFFFFF);

  static const violet = Color(0xFF8B5CFF);
  static const magenta = Color(0xFFFF5CAD);
  static const cyan = Color(0xFF3DD6F5);
  static const amber = Color(0xFFFFB86B);

  static const win = Color(0xFF3DF5A7);
  static const lose = Color(0xFFFF5C6C);
  static const draw = Color(0xFFFFD84D);

  static const primaryGradient = LinearGradient(colors: [violet, magenta]);
  static const titleGradient = LinearGradient(colors: [amber, magenta, cyan]);

  static Color forOutcome(Outcome outcome) => switch (outcome) {
        Outcome.win => win,
        Outcome.lose => lose,
        Outcome.draw => draw,
      };
}

ThemeData buildAppTheme({bool useGoogleFonts = true}) {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.violet,
      brightness: Brightness.dark,
      surface: AppColors.dialog,
    ),
    // The animated background sits behind every screen.
    scaffoldBackgroundColor: Colors.transparent,
  );
  final textTheme = (useGoogleFonts
          ? GoogleFonts.fredokaTextTheme(base.textTheme)
          : base.textTheme)
      .apply(bodyColor: AppColors.text, displayColor: AppColors.text);

  return base.copyWith(
    textTheme: textTheme,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const FadeThroughPageTransitionsBuilder(),
      },
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.dialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.border),
      ),
      titleTextStyle:
          textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
      contentTextStyle:
          textTheme.bodyLarge?.copyWith(color: AppColors.textMuted),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.text,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.dialog,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      textStyle: textTheme.bodySmall,
    ),
  );
}

/// Fades the old page out, then fades and gently zooms the new one in.
class FadeThroughPageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughPageTransitionsBuilder();

  static final _fadeIn = CurveTween(
    curve: const Interval(0.35, 1, curve: Curves.easeOut),
  );
  static final _zoomIn = Tween<double>(begin: 0.94, end: 1).chain(
    CurveTween(curve: const Interval(0.35, 1, curve: Curves.easeOutCubic)),
  );
  static final _fadeOut = Tween<double>(begin: 1, end: 0).chain(
    CurveTween(curve: const Interval(0, 0.35, curve: Curves.easeIn)),
  );

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: secondaryAnimation.drive(_fadeOut),
      child: FadeTransition(
        opacity: animation.drive(_fadeIn),
        child: ScaleTransition(scale: animation.drive(_zoomIn), child: child),
      ),
    );
  }
}
