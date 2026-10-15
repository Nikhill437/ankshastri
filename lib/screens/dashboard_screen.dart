import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/dashboard_data.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/dashboard_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/glass_card.dart';
import '../widgets/report_card.dart';
import 'case_paper_form_screen.dart';
import 'main_report_screen.dart';
import 'mini_report_screen.dart';
import 'mobile_report_screen.dart';
import 'business_name_calculator_screen.dart';
import 'mobile_number_calculator_screen.dart';
import 'name_calculator_screen.dart';
import 'report_list_screen.dart';

/// Dashboard (View). All data comes from [DashboardViewModel]; this file only
/// decides how to render it and maps each [ReportKind] / [CalculatorKind] to an
/// icon and accent colour.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.brightness = Brightness.light});

  /// Cosmic surface for this screen. Light = dawn sky, dark = night sky.
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<DashboardViewModel>(
      viewModelBuilder: () =>
          DashboardViewModel(repository: Locator.dashboardRepository),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          body: CosmicBackground(
            brightness: brightness,
            child: SafeArea(
              child: vm.isBusy && vm.data == null
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : _Content(vm: vm),
            ),
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.vm});
  final DashboardViewModel vm;

  @override
  Widget build(BuildContext context) {
    final sidePadding = context.responsive(
      mobile: 18.0,
      tablet: 32.0,
      desktop: 64.0,
    );
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: vm.refresh,
      child: ListView(
        padding: EdgeInsets.fromLTRB(sidePadding, 8.sp(context), sidePadding, 32.sp(context)),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Entrance(child: _Header(initials: vm.initials)),
          SizedBox(height: 20.sp(context)),
          Entrance(
            delay: const Duration(milliseconds: 120),
            child: _Calculators(items: vm.calculators),
          ),
          SizedBox(height: 18.sp(context)),
          // if (vm.allReports != null)
          //   Padding(
          //     padding: const EdgeInsets.only(bottom: 16),
          //     child: Entrance(
          //       delay: const Duration(milliseconds: 150),
          //       child: _allReportsCard(context, vm.allReports!),
          //     ),
          //   ),
          ...vm.reports.asMap().entries.map(
            (e) => Padding(
              padding: EdgeInsets.only(bottom: 16.sp(context)),
              child: Entrance(
                delay: Duration(milliseconds: 180 + e.key * 70),
                child: _reportCard(context, vm, e.value),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // static ReportCard _allReportsCard(BuildContext context, AllReportsSummary r) {
  //   return ReportCard(
  //     title: 'All Reports',
  //     icon: Icons.summarize_outlined,
  //     accent: AppColors.primary,
  //     createLabel: 'Generate',
  //     onCreate: () => _push(context, const ReportListScreen()),
  //     onView: () => _push(context, const ReportListScreen()),
  //     stats: [
  //       ReportStat('${r.total}', 'Total'),
  //       ReportStat('${r.thisMonth}', 'This Month'),
  //       ReportStat('${r.thisWeek}', 'This Week'),
  //       ReportStat('${r.remaining}', 'Remaining', highlight: true),
  //     ],
  //   );
  // }

  static ReportCard _reportCard(
      BuildContext context, DashboardViewModel vm, ReportSummary r) {
    final (icon, accent) = switch (r.kind) {
      ReportKind.casePaper => (Icons.description_outlined, AppColors.magenta),
      ReportKind.mobile => (Icons.smartphone_outlined, AppColors.violet),
      ReportKind.mini => (Icons.auto_graph_outlined, AppColors.gold),
      ReportKind.main => (Icons.workspace_premium_outlined, AppColors.pink),
    };
    return ReportCard(
      title: r.title,
      icon: icon,
      accent: accent,
      onCreate: () => _create(context, vm, r.kind),
      onView: () => _push(
        context,
        ReportListScreen(initialKindFilter: r.kind),
      ),
      stats: [
        ReportStat('${r.total}', 'Total'),
        ReportStat('${r.thisMonth}', 'This Month'),
        ReportStat('${r.thisWeek}', 'This Week'),
        ReportStat('${r.remaining}', 'Remaining', highlight: true),
      ],
    );
  }

  static void _push(BuildContext context, Widget screen) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => screen),
      );

  /// Opens the matching form screen, then refreshes the dashboard stats if a
  /// report actually came back (the user didn't just back out).
  static Future<void> _create(
    BuildContext context,
    DashboardViewModel vm,
    ReportKind kind,
  ) async {
    final Widget screen = switch (kind) {
      ReportKind.casePaper => const CasePaperFormScreen(),
      ReportKind.mobile => const MobileReportScreen(),
      ReportKind.mini => const MiniReportScreen(),
      ReportKind.main => const MainReportScreen(),
    };
    final report = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
    if (report != null) vm.refresh();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.initials});
  final String initials;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // _IconButton(
        //   icon: Icons.menu,
        //   onTap: () => Navigator.push(
        //     context,
        //     MaterialPageRoute(builder: (_) => const ModulesScreen()),
        //   ),
        // ),
        Expanded(
          child: Column(
            children: [
              ShaderMask(
                shaderCallback: (r) =>
                    AppColors.primaryGradient.createShader(r),
                child: Text(
                  'Ankshastry',
                  style: TextStyle(
                    fontSize: 20.sp(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Text(
                'Numerology · Astrology',
                style: TextStyle(
                  fontSize: 10.5.sp(context),
                  color: CosmicTheme.of(context).textMuted,
                ),
              ),
            ],
          ),
        ),
        // GestureDetector(
        //   onTap: () => Navigator.push(
        //     context,
        //     MaterialPageRoute(builder: (_) => const SettingsScreen()),
        //   ),
        //   child: CosmicAvatar(initials: initials.isEmpty ? 'KM' : initials),
        // ),
      ],
    );
  }
}
class _Calculators extends StatelessWidget {
  const _Calculators({required this.items});
  final List<CalculatorKind> items;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calculate_outlined,
                color: AppColors.primary,
                size: 18.sp(context),
              ),
              SizedBox(width: 8.sp(context)),
              Text(
                'Analysis',
                style: TextStyle(
                  fontSize: 16.sp(context),
                  fontWeight: FontWeight.w600,
                  color: CosmicTheme.of(context).textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp(context)),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final kind in items)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.sp(context)),
                      child: _CalcTile(kind: kind),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcTile extends StatelessWidget {
  const _CalcTile({required this.kind});
  final CalculatorKind kind;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (kind) {
      CalculatorKind.name => (Icons.person_outline, AppColors.magenta),
      CalculatorKind.businessName => (
        Icons.storefront_outlined,
        AppColors.violet,
      ),
      CalculatorKind.mobileNumber => (Icons.dialpad_outlined, AppColors.gold),
    };

    return InkWell(
      onTap: () => _open(context, kind),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.sp(context)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.22),
              color.withValues(alpha: 0.06),
            ],
          ),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 42.sp(context),
              width: 42.sp(context),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.5)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.5),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 20.sp(context)),
            ),
            SizedBox(height: 10.sp(context)),
            Text(
              kind.label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp(context),
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: CosmicTheme.of(context).textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context, CalculatorKind kind) {
    final Widget screen = switch (kind) {
      CalculatorKind.name => const NameCalculatorScreen(),
      CalculatorKind.businessName => const BusinessNameCalculatorScreen(),
      CalculatorKind.mobileNumber => const MobileNumberCalculatorScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}
