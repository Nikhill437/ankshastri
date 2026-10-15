import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../theme/cosmic_theme.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin = EdgeInsets.zero,
    this.borderRadius = 24,
    this.onTap,
    this.glowColor,
    this.blur,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? glowColor;
  final double? blur;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final radius = BorderRadius.circular(borderRadius);
    final effectiveBlur = blur ?? cosmic.cardBlur;
    final effectivePadding = padding ?? EdgeInsets.all(20.sp(context));

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            // BoxShadow(
            //   color: glow.withValues(alpha: cosmic.isLight ? 0.16 : 0.20),
            //   blurRadius: 28,
            //   spreadRadius: -6,
            //   offset: const Offset(0, 12),
            // ),
            if (cosmic.isLight)
              BoxShadow(
                color: cosmic.cardShadow,
                blurRadius: 22,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: effectiveBlur,
              sigmaY: effectiveBlur,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                color: Colors.white,
                // gradient: LinearGradient(
                //   begin: Alignment.topCenter,
                //   end: Alignment.bottomCenter,
                //   colors: cosmic.cardFill,
                // ),
                border: Border.all(color: cosmic.cardStroke, width: 1),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: radius,
                  child: Padding(padding: effectivePadding, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
