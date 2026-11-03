import 'dart:async';

import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/report_file_downloader.dart';
import '../core/view_model_builder.dart';
import '../data/models/generated_report.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/report_list_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart' show pageSidePadding;
import '../widgets/glass_card.dart';
import '../widgets/paged_list_view.dart';
import 'case_paper_form_screen.dart';
import 'main_report_screen.dart';
import 'mini_report_screen.dart';
import 'mobile_report_screen.dart';
import 'report_pdf_viewer_screen.dart';

/// Modules › Generate Reports.
///
/// Lists every report produced by the module and lets the user generate a new
/// one. View layer only — all state lives in [ReportListViewModel].
class ReportListScreen extends StatelessWidget {
  const ReportListScreen({super.key, this.initialKindFilter});

  /// Pre-selects the kind filter chip (e.g. opening straight into "Case
  /// Paper" from the dashboard's report card). `null` shows every type.
  final ReportKind? initialKindFilter;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ReportListViewModel>(
      viewModelBuilder: () => ReportListViewModel(
        repository: Locator.reportRepository,
        initialKindFilter: initialKindFilter,
      ),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            iconTheme: const IconThemeData(color: Colors.black),
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: const Text(
                'Generate Reports',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Generate'),
            onPressed: () => _openCreateFlow(context, vm),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  pageSidePadding(context),
                  8.sp(context),
                  pageSidePadding(context),
                  0,
                ),
                child: Column(
                  children: [
                    Entrance(child: _SummaryBar(vm: vm)),
                    SizedBox(height: 14.sp(context)),
                    // Entrance(
                    //   delay: const Duration(milliseconds: 50),
                    //   child: _SearchField(onChanged: vm.search),
                    // ),
                    // SizedBox(height: 12.sp(context)),
                    Entrance(
                      delay: const Duration(milliseconds: 70),
                      child: _KindFilterBar(
                        selected: vm.kindFilter,
                        onSelected: vm.setKindFilter,
                      ),
                    ),
                    SizedBox(height: 6.sp(context)),
                    Expanded(child: _Body(vm: vm)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Pick a report type, then open its full form screen.
  Future<void> _openCreateFlow(
    BuildContext context,
    ReportListViewModel vm,
  ) async {
    final kind = await showModalBottomSheet<ReportKind>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const _KindChooserSheet(),
    );
    if (kind == null || !context.mounted) return;

    GeneratedReport? report;
    switch (kind) {
      case ReportKind.casePaper:
        report = await Navigator.of(context).push<GeneratedReport>(
          MaterialPageRoute(builder: (_) => const CasePaperFormScreen()),
        );
        if (report != null) vm.applyNewReport(report);
      case ReportKind.mobile:
        report = await Navigator.of(context).push<GeneratedReport>(
          MaterialPageRoute(builder: (_) => const MobileReportScreen()),
        );
        if (report != null) vm.applyNewReport(report);
      case ReportKind.mini:
        report = await Navigator.of(context).push<GeneratedReport>(
          MaterialPageRoute(builder: (_) => const MiniReportScreen()),
        );
        if (report != null) vm.applyNewReport(report);
      case ReportKind.main:
        report = await Navigator.of(context).push<GeneratedReport>(
          MaterialPageRoute(builder: (_) => const MainReportScreen()),
        );
        if (report != null) vm.applyNewReport(report);
    }

    if (report != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          content: Text('${report.title} generated for ${report.clientName}'),
        ),
      );
    }
  }
}

class _KindChooserSheet extends StatelessWidget {
  const _KindChooserSheet();

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.sp(context),
        8.sp(context),
        16.sp(context),
        20.sp(context),
      ),
      child: GlassCard(
        blur: 22,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.sp(context),
                height: 4.sp(context),
                margin: EdgeInsets.only(bottom: 14.sp(context)),
                decoration: BoxDecoration(
                  color: cosmic.cardStroke,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'New report',
              style: TextStyle(
                fontSize: 16.sp(context),
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 6.sp(context)),
            for (final kind in ReportKind.values)
              _kindRow(context, cosmic, kind),
          ],
        ),
      ),
    );
  }

  Widget _kindRow(BuildContext context, CosmicTheme cosmic, ReportKind kind) {
    final (icon, accent) = reportStyle(kind);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.of(context).pop(kind),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12.sp(context)),
        child: Row(
          children: [
            Container(
              height: 38.sp(context),
              width: 38.sp(context),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.9),
                    accent.withValues(alpha: 0.4),
                  ],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 19.sp(context)),
            ),
            SizedBox(width: 14.sp(context)),
            Expanded(
              child: Text(
                kind.label,
                style: TextStyle(
                  fontSize: 14.5.sp(context),
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: cosmic.textMuted),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.vm});
  final ReportListViewModel vm;

  @override
  Widget build(BuildContext context) {
    if (vm.isBusy && vm.reports.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (vm.hasError) {
      return _CenteredMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Could not load reports',
        message: vm.errorMessage ?? 'Something went wrong.',
        actionLabel: 'Retry',
        onAction: vm.refresh,
      );
    }

    if (vm.isEmptyResult) {
      return const _CenteredMessage(
        icon: Icons.description_outlined,
        title: 'No reports yet',
        message: 'Tap Generate to create your first report.',
      );
    }

    final reports = vm.reports;
    return PagedListView(
      padding: EdgeInsets.only(top: 6.sp(context), bottom: 96.sp(context)),
      itemCount: reports.length,
      hasMore: vm.hasMore,
      isLoadingMore: vm.isLoadingMore,
      onLoadMore: vm.loadMore,
      onRefresh: vm.refresh,
      separatorBuilder: (context, index) => SizedBox(height: 12.sp(context)),
      itemBuilder: (context, i) => Entrance(
        delay: Duration(milliseconds: 30 * (i.clamp(0, 8))),
        child: _ReportTile(report: reports[i], vm: vm),
      ),
    );
  }
}

class _SummaryBar extends StatelessWidget {
  const _SummaryBar({required this.vm});
  final ReportListViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      padding: EdgeInsets.symmetric(
        horizontal: 20.sp(context),
        vertical: 16.sp(context),
      ),
      child: Row(
        children: [
          _metric(context, cosmic, '${vm.totalCount}', 'Total reports'),
          // Container(
          //   width: 1,
          //   height: 34.sp(context),
          //   margin: EdgeInsets.symmetric(horizontal: 18.sp(context)),
          //   color: cosmic.cardStroke,
          // ),
          // _metric(context, cosmic, '${vm.readyCount}', 'Ready'),
          const Spacer(),
          Icon(
            Icons.folder_copy_rounded,
            color: AppColors.primary,
            size: 26.sp(context),
          ),
        ],
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    CosmicTheme cosmic,
    String value,
    String label,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20.sp(context),
            fontWeight: FontWeight.w700,
            color: cosmic.textPrimary,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11.sp(context), color: cosmic.textMuted),
        ),
      ],
    );
  }
}

/// Debounced Case ID search — hits the server (`/reports/list` with a
/// `case_id equals` filter) 400ms after the user stops typing, same debounce
/// convention as [AppSearchDropdownField].
// class _SearchField extends StatefulWidget {
//   const _SearchField({required this.onChanged});
//   final ValueChanged<String> onChanged;

//   @override
//   State<_SearchField> createState() => _SearchFieldState();
// }

// class _SearchFieldState extends State<_SearchField> {
//   Timer? _debounce;

//   @override
//   void dispose() {
//     _debounce?.cancel();
//     super.dispose();
//   }

//   void _onChanged(String value) {
//     _debounce?.cancel();
//     _debounce = Timer(const Duration(milliseconds: 400), () {
//       widget.onChanged(value);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final cosmic = CosmicTheme.of(context);
//     return TextField(
//       onChanged: _onChanged,
//       keyboardType: TextInputType.number,
//       inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//       style: TextStyle(color: cosmic.textPrimary, fontSize: 14.sp(context)),
//       cursorColor: AppColors.primary,
//       decoration: InputDecoration(
//         isDense: true,
//         hintText: 'Search by Case ID',
//         hintStyle: TextStyle(color: cosmic.textMuted, fontSize: 14.sp(context)),
//         prefixIcon: Icon(Icons.search, color: cosmic.textMuted, size: 20.sp(context)),
//         filled: true,
//         fillColor: Colors.white,
//         contentPadding: EdgeInsets.symmetric(vertical: 14.sp(context)),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(color: cosmic.cardStroke),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: BorderSide(
//             color: AppColors.primary.withValues(alpha: 0.7),
//           ),
//         ),
//       ),
//     );
//   }
// }

class _KindFilterBar extends StatelessWidget {
  const _KindFilterBar({required this.selected, required this.onSelected});
  final ReportKind? selected;
  final ValueChanged<ReportKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);

    Widget chip(String label, bool active, VoidCallback onTap) {
      return Padding(
        padding: EdgeInsets.only(right: 8.sp(context)),
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(
              horizontal: 14.sp(context),
              vertical: 7.sp(context),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: active ? AppColors.primaryGradient : null,
              color: active
                  ? null
                  : Colors.white.withValues(alpha: cosmic.isLight ? 0.5 : 0.05),
              border: Border.all(
                color: active ? Colors.transparent : cosmic.cardStroke,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp(context),
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : cosmic.textMuted,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 34.sp(context),
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        children: [
          chip('All types', selected == null, () => onSelected(null)),
          for (final kind in ReportKind.values)
            chip(kind.label, selected == kind, () => onSelected(kind)),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report, required this.vm});
  final GeneratedReport report;
  final ReportListViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final (icon, accent) = reportStyle(report.kind);

    return GlassCard(
      padding: EdgeInsets.symmetric(
        horizontal: 14.sp(context),
        vertical: 14.sp(context),
      ),
      onTap: () {},
      child: Row(
        children: [
          Container(
            height: 44.sp(context),
            width: 44.sp(context),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.9),
                  accent.withValues(alpha: 0.4),
                ],
              ),
            ),
            child: Icon(icon, color: Colors.white, size: 21.sp(context)),
          ),
          SizedBox(width: 14.sp(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report.clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp(context),
                    fontWeight: FontWeight.w600,
                    color: cosmic.textPrimary,
                  ),
                ),
                SizedBox(height: 2.sp(context)),
                Text(
                  report.title,
                  // ·  ${report.pages} pages',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp(context),
                    color: cosmic.textMuted,
                  ),
                ),
                // SizedBox(height: 6.sp(context)),
                // Row(
                //   children: [
                //     _StatusBadge(status: report.status),
                //     SizedBox(width: 8.sp(context)),
                //     Text(
                //       _relativeTime(report.createdOn),
                //       style:
                //           TextStyle(fontSize: 10.5.sp(context), color: cosmic.textMuted),
                //     ),
                //   ],
                // ),
              ],
            ),
          ),
          PopupMenuButton<_ReportAction>(
            icon: Icon(Icons.more_vert, color: cosmic.textMuted),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            onSelected: (action) => _handleAction(context, action),
            itemBuilder: (context) => [
              _reportActionMenuItem(
                _ReportAction.view,
                Icons.visibility_outlined,
                'View',
              ),
              // _reportActionMenuItem(
              //   _ReportAction.edit,
              //   Icons.edit_outlined,
              //   'Edit',
              // ),
              _reportActionMenuItem(
                _ReportAction.download,
                Icons.download_outlined,
                'Download',
              ),
              _reportActionMenuItem(
                _ReportAction.delete,
                Icons.delete_outline,
                'Delete',
                color: const Color(0xFFE0567B),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, _ReportAction action) {
    switch (action) {
      case _ReportAction.view:
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReportPdfViewerScreen(report: report),
          ),
        );
      case _ReportAction.edit:
        _edit(context);
      case _ReportAction.download:
        _download(context);
      case _ReportAction.delete:
        _confirmDelete(context);
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this report?'),
        content: Text(
          'This permanently deletes ${report.clientName}\'s ${report.title.toLowerCase()}. This can\'t be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFE0567B)),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await vm.deleteReport(report);
      messenger.showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          content: Text('Report deleted'),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          content: Text(
            e is Exception
                ? '$e'.replaceFirst('Exception: ', '')
                : 'Could not delete the report.',
          ),
        ),
      );
    }
  }

  Future<void> _edit(BuildContext context) async {
    final Widget screen = switch (report.kind) {
      ReportKind.casePaper => CasePaperFormScreen(editId: report.id),
      ReportKind.mobile => MobileReportScreen(editId: report.id),
      ReportKind.mini => MiniReportScreen(editId: report.id),
      ReportKind.main => MainReportScreen(editId: report.id),
    };
    final updated = await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => screen));
    if (updated != null) vm.refresh();
  }

  Future<void> _download(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        content: Text('Preparing report…'),
        duration: Duration(seconds: 2),
      ),
    );
    try {
      // The OS share sheet (Save to Downloads / Drive / WhatsApp / ...) is
      // the user-visible confirmation here — no success snackbar needed.
      await ReportFileDownloader.download(report);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          content: Text(
            e is Exception
                ? '$e'.replaceFirst('Exception: ', '')
                : 'Could not prepare the report.',
          ),
        ),
      );
    }
  }
}

enum _ReportAction { view, edit, download, delete }

PopupMenuItem<_ReportAction> _reportActionMenuItem(
  _ReportAction action,
  IconData icon,
  String label, {
  Color? color,
}) {
  return PopupMenuItem<_ReportAction>(
    value: action,
    child: _ReportActionRow(icon: icon, label: label, color: color),
  );
}

class _ReportActionRow extends StatelessWidget {
  const _ReportActionRow({required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    return Row(
      children: [
        Icon(icon, size: 18.sp(context), color: tint),
        SizedBox(width: 10.sp(context)),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5.sp(context),
            color: color ?? Colors.black,
          ),
        ),
      ],
    );
  }
}

// class _StatusBadge extends StatelessWidget {
//   const _StatusBadge({required this.status});
//   final ReportStatus status;

//   @override
//   Widget build(BuildContext context) {
//     final color = switch (status) {
//       ReportStatus.queued => CosmicTheme.of(context).textMuted,
//       ReportStatus.processing => AppColors.gold,
//       ReportStatus.ready => AppColors.primary,
//       ReportStatus.delivered => const Color(0xFF3CCB7F),
//     };
//     return Container(
//       padding: EdgeInsets.symmetric(
//           horizontal: 9.sp(context), vertical: 4.sp(context)),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         color: color.withValues(alpha: 0.12),
//         border: Border.all(color: color.withValues(alpha: 0.35)),
//       ),
//       child: Text(
//         status.label,
//         style: TextStyle(
//           fontSize: 10.sp(context),
//           fontWeight: FontWeight.w600,
//           color: color,
//         ),
//       ),
//     );
//   }
// }

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.sp(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44.sp(context), color: AppColors.primary),
            SizedBox(height: 14.sp(context)),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp(context),
                fontWeight: FontWeight.w700,
                color: cosmic.textPrimary,
              ),
            ),
            SizedBox(height: 6.sp(context)),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp(context),
                color: cosmic.textMuted,
              ),
            ),
            if (actionLabel != null) ...[
              SizedBox(height: 18.sp(context)),
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.sp(context),
                    vertical: 10.sp(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Icon + accent colour for each report type. Shared with the dashboard's cards.
(IconData, Color) reportStyle(ReportKind kind) => switch (kind) {
  ReportKind.casePaper => (Icons.description_outlined, AppColors.magenta),
  ReportKind.mobile => (Icons.smartphone_outlined, AppColors.violet),
  ReportKind.mini => (Icons.auto_graph_outlined, AppColors.gold),
  ReportKind.main => (Icons.workspace_premium_outlined, AppColors.pink),
};

// String _relativeTime(DateTime time) {
//   final diff = DateTime.now().difference(time);
//   if (diff.inMinutes < 1) return 'just now';
//   if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
//   if (diff.inHours < 24) return '${diff.inHours}h ago';
//   if (diff.inDays < 7) return '${diff.inDays}d ago';
//   return '${time.day}/${time.month}/${time.year}';
// }
