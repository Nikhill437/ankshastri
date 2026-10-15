import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';

enum GradientButtonStyle { filled, outlined }

/// Reusable gradient action button with a glow. Replaces the old flat orange
/// buttons for Create / View and other primary actions.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.gradient = AppColors.primaryGradient,
    this.style = GradientButtonStyle.filled,
    this.expand = true,
    this.height = 48,
    this.width,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Gradient gradient;
  final GradientButtonStyle style;
  final bool expand;
  final double height;
  final double? width;
  @override
  Widget build(BuildContext context) {
    final isOutlined = style == GradientButtonStyle.outlined;
    final radius = BorderRadius.circular(14);

    // Filled buttons always carry a saturated gradient, so keep light text.
    // Outlined buttons sit on the surface, so follow the cosmic brightness.
    final fg = isOutlined
        ? CosmicTheme.of(context).textPrimary
        : AppColors.textPrimary;

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18.sp(context), color: fg),
          SizedBox(width: 8.sp(context)),
        ],
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14.sp(context),
            color: fg,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: isOutlined ? null : gradient,
        color: isOutlined
            ? (CosmicTheme.of(context).isLight
                ? Colors.white.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.04))
            : null,
        border: isOutlined
            ? Border.all(
                color: AppColors.magenta.withValues(
                    alpha: CosmicTheme.of(context).isLight ? 0.55 : 0.6))
            : null,
        boxShadow: isOutlined
            ? null
            : [
                BoxShadow(
                  color: AppColors.magenta.withValues(alpha: 0.35),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            height: height.sp(context),
            width: width?.sp(context),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}
