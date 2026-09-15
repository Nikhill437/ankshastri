import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central palette + Material 3 theme.
///
/// Premium amethyst identity: a deep violet → indigo → near-black cosmic wash,
/// orchid / lilac accents, and a single restrained champagne-gold highlight for
/// "premium" moments. Constellation line-art is rendered in soft lilac.
class AppColors {
  /// Brand primary — the vivid amethyst from the Ankshastry logo.
  static const Color primary = Color(0xFFA60BF4);
  static const Color primaryDark = Color(0xFF7A05B4);
  static const Color primaryDeep = Color(0xFF52037A);

  // Cosmic backdrop (top-lit royal purple falling to near-black)
  static const Color duskRose = Color(0xFF6A1FB0); // top glow (kept name for reuse)
  static const Color maroon = Color(0xFF3B0B63); // deep violet
  static const Color nearBlack = Color(0xFF1B0730);
  static const Color spaceBlack = Color(0xFF0F0518);

  // Card surfaces
  static const Color cardTop = Color(0xFF2A1147);
  static const Color cardBottom = Color(0xFF1A0A30);

  // Accents
  static const Color pink = Color(0xFFC15CFF); // orchid / lavender
  static const Color magenta = Color(0xFFA60BF4); // brand violet
  static const Color rose = Color(0xFFE3C6FF); // pale lilac
  static const Color gold = Color(0xFFF2C744); // logo accent yellow
  static const Color deepGold = Color(0xFFD9A81F);
  static const Color violet = Color(0xFF9A3CE0);
  static const Color cyan = Color(0xFF8FA6E6); // periwinkle, supporting only

  // Text
  static const Color textPrimary = Color(0xFFF5ECFC);
  static const Color textMuted = Color(0xFFC3AEDB);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF7A05B4), Color(0xFFA60BF4), Color(0xFFC85DFF)],
  );

  static const LinearGradient pinkGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF7A05B4), pink],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [rose, Color(0xFFC85DFF), violet],
  );

  static const LinearGradient premiumBanner = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF52037A), Color(0xFF8A08CC), Color(0xFFA60BF4)],
  );

  static const LinearGradient avatarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC85DFF), Color(0xFFA60BF4), Color(0xFF7A05B4)],
  );
}

/// App-wide scroll feel: iOS-style momentum + overscroll stretch on every
/// platform, pointer/trackpad drag enabled, and no Android glow — a smoother,
/// more premium scroll than the default clamping physics.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return StretchingOverscrollIndicator(
      axisDirection: details.direction,
      child: child,
    );
  }
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.poppinsTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    const smoothPage = PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.spaceBlack,
      textTheme: textTheme,
      pageTransitionsTheme: smoothPage,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.gold,
        tertiary: AppColors.pink,
        surface: AppColors.cardTop,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textPrimary,
      ),
      splashColor: AppColors.primary.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
    );
  }
}
