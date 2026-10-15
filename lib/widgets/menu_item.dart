import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import 'glass_card.dart';

/// Glassmorphism menu row for the Modules screen. Supports a plain tappable
/// row or an expandable row with smoothly animated children.
class MenuItem extends StatefulWidget {
  const MenuItem({
    super.key,
    required this.title,
    required this.icon,
    this.accent = AppColors.magenta,
    this.onTap,
    this.children,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback? onTap;
  final List<MenuSubItem>? children;

  @override
  State<MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends State<MenuItem> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final expandable = widget.children != null && widget.children!.isNotEmpty;
    final cosmic = CosmicTheme.of(context);

    return GlassCard(
      padding: EdgeInsets.zero,
      glowColor: widget.accent,
      onTap: expandable
          ? () => setState(() => _open = !_open)
          : widget.onTap,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: 18.sp(context), vertical: 16.sp(context)),
            child: Row(
              children: [
                Container(
                  height: 38.sp(context),
                  width: 38.sp(context),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(11),
                    gradient: LinearGradient(
                      colors: [
                        widget.accent.withValues(alpha: 0.85),
                        widget.accent.withValues(alpha: 0.35),
                      ],
                    ),
                  ),
                  child: Icon(widget.icon, size: 19.sp(context), color: Colors.white),
                ),
                SizedBox(width: 14.sp(context)),
                Expanded(
                  child: Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: 15.sp(context),
                      fontWeight: FontWeight.w500,
                      color: cosmic.textPrimary,
                    ),
                  ),
                ),
                if (expandable)
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(Icons.keyboard_arrow_down,
                        color: cosmic.textMuted),
                  )
                else
                  Icon(Icons.chevron_right, color: cosmic.textMuted),
              ],
            ),
          ),
          if (expandable)
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(
                padding: EdgeInsets.fromLTRB(
                    18.sp(context), 0, 18.sp(context), 12.sp(context)),
                child: Column(
                  children: [
                    Divider(color: cosmic.cardStroke),
                    ...widget.children!,
                  ],
                ),
              ),
              crossFadeState: _open
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 260),
              sizeCurve: Curves.easeInOut,
            ),
        ],
      ),
    );
  }
}

class MenuSubItem extends StatelessWidget {
  const MenuSubItem({super.key, required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: EdgeInsets.symmetric(
            vertical: 11.sp(context), horizontal: 4.sp(context)),
        child: Row(
          children: [
            Icon(Icons.circle, size: 6.sp(context), color: AppColors.magenta),
            SizedBox(width: 12.sp(context)),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 13.5.sp(context),
                  color: cosmic.textMuted,
                ),
              ),
            ),
            Icon(Icons.chevron_right, size: 16.sp(context), color: cosmic.textMuted),
          ],
        ),
      ),
    );
  }
}
