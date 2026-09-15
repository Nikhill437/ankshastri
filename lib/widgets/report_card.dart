import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import 'glass_card.dart';
import 'gradient_button.dart';

/// A single statistic row (value + label) shown inside [ReportCard].
class ReportStat {
  const ReportStat(this.value, this.label, {this.highlight = false});
  final String value;
  final String label;
  final bool highlight;
}

/// Premium statistics card for Case Paper / Mobile / Mini / Main reports.
/// Shows an icon header, a row of stats and Create / View actions.
class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.title,
    required this.icon,
    required this.stats,
    this.accent = AppColors.magenta,
    this.onCreate,
    this.onView,
    this.createLabel = 'Create',
    this.viewLabel = 'View',
  });

  final String title;
  final IconData icon;
  final List<ReportStat> stats;
  final Color accent;
  final VoidCallback? onCreate;
  final VoidCallback? onView;
  final String createLabel;
  final String viewLabel;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      glowColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0.9),
                      accent.withValues(alpha: 0.4),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.4),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: cosmic.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              for (final s in stats)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.value,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: s.highlight
                              ? AppColors.deepGold
                              : cosmic.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.label,
                        style: TextStyle(
                          fontSize: 11,
                          color: cosmic.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: GradientButton(
                  label: createLabel,
                  icon: Icons.auto_awesome,
                  onPressed: onCreate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GradientButton(
                  label: viewLabel,
                  icon: Icons.visibility_outlined,
                  style: GradientButtonStyle.outlined,
                  onPressed: onView,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
