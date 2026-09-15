import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Carries the cosmic surface brightness (dark night sky vs. light dawn sky)
/// down the tree so reusable widgets — GlassCard, ReportCard, ConstellationArt —
/// can adapt without every screen threading a flag through their constructors.
///
/// [CosmicBackground] installs this; descendants read it with
/// `CosmicTheme.of(context)`.
class CosmicTheme extends InheritedWidget {
  const CosmicTheme({
    super.key,
    required this.brightness,
    required super.child,
  });

  final Brightness brightness;

  bool get isLight => brightness == Brightness.light;

  static CosmicTheme of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<CosmicTheme>();
    return t ?? const CosmicTheme(brightness: Brightness.dark, child: SizedBox());
  }

  // --- Resolved tokens -------------------------------------------------------

  Color get textPrimary =>
      isLight ? const Color(0xFF2C2142) : AppColors.textPrimary;

  Color get textMuted =>
      isLight ? const Color(0xFF7A6E97) : AppColors.textMuted;

  Color get cardStroke => isLight
      ? AppColors.primary.withValues(alpha: 0.32)
      : AppColors.primary.withValues(alpha: 0.20);

  List<Color> get cardFill => isLight
      ? [
          const Color(0xFFF0E4FC).withValues(alpha: 0.84),
          const Color(0xFFDFC6F5).withValues(alpha: 0.66),
        ]
      : [
          AppColors.cardTop.withValues(alpha: 0.82),
          AppColors.cardBottom.withValues(alpha: 0.78),
        ];

  Color get cardShadow => isLight
      ? AppColors.primaryDeep.withValues(alpha: 0.26)
      : Colors.black.withValues(alpha: 0.0);

  double get cardBlur => isLight ? 8 : 18;

  Color get lineArt => isLight ? AppColors.primary : AppColors.gold;

  @override
  bool updateShouldNotify(CosmicTheme old) => old.brightness != brightness;
}
