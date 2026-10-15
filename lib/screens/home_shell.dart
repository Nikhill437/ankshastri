import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'report_list_screen.dart';
import 'settings_screen.dart';

/// Signed-in root screen: an edge-to-edge "liquid glass" navigation bar
/// switching between Dashboard, Reports and Profile. Each tab keeps its own
/// `Scaffold`/`AppBar` — this shell only decides which one is on screen.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    DashboardScreen(),
    ReportListScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Each tab is its own nested Scaffold, and some (ReportListScreen's
      // FAB) anchor content to their own bottom edge — extendBody would let
      // that content render behind the floating nav bar below instead of
      // stopping above it.
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: _LiquidNavBar(
        index: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData(this.outlined, this.filled, this.label);
  final IconData outlined;
  final IconData filled;
  final String label;
}

/// A full-width, frosted-glass bar with a soft gradient "liquid" pill that
/// glides behind whichever tab is selected.
class _LiquidNavBar extends StatelessWidget {
  const _LiquidNavBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    _NavItemData(
        Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard'),
    _NavItemData(
        Icons.description_outlined, Icons.description_rounded, 'Reports'),
    _NavItemData(Icons.person_outline, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          padding: EdgeInsets.only(bottom: bottomInset),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.9),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDeep.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SizedBox(
            height: 64.sp(context),
            child: Stack(
              children: [
                // Glossy diagonal sheen — the "liquid" highlight across the glass.
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        stops: const [0.0, 0.4],
                        colors: [
                          Colors.white.withValues(alpha: 0.55),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: 10.sp(context), vertical: 8.sp(context)),
                  child: Stack(
                    children: [
                      AnimatedAlign(
                        duration: const Duration(milliseconds: 380),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(
                          -1 + (2 * index) / (_items.length - 1),
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: 1 / _items.length,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: AppColors.primaryGradient,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                  blurRadius: 16,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < _items.length; i++)
                            Expanded(
                              child: _NavItem(
                                item: _items[i],
                                selected: index == i,
                                onTap: () => onChanged(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItemData item;
  final bool selected;
  final VoidCallback onTap;

  static const _unselectedColor = Color(0xFF8A7CA8);

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : _unselectedColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Column(
            key: ValueKey(selected),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.filled : item.outlined,
                  size: 22.sp(context), color: color),
              SizedBox(height: 3.sp(context)),
              Text(
                item.label,
                style: TextStyle(
                  fontSize: 10.5.sp(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
