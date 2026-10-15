import 'package:flutter/material.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/purchase_record.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/purchase_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/gradient_button.dart';
import '../widgets/paged_list_view.dart';
import 'purchase_form_screen.dart';

/// Modules › Purchase — the "Report Purchase" ledger: a scrollable table of
/// past purchases (Purchase No, Date, User Name, User ID) plus a Create
/// action. View layer only — state lives in [PurchaseViewModel].
class PurchaseScreen extends StatelessWidget {
  const PurchaseScreen({super.key});

  static const _columns = <(String, double)>[
    ('Purchase No', 150),
    ('Date', 120),
    ('Student Name', 150),
    ('User ID', 90),
  ];

  double _tableWidth(BuildContext context) =>
      _columns.fold(0.0, (sum, c) => sum + c.$2.sp(context));

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PurchaseViewModel>(
      viewModelBuilder: () =>
          PurchaseViewModel(repository: Locator.purchaseRepository),
      onModelReady: (vm) => vm.load(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: const Text(
                'Report Purchase',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            iconTheme: const IconThemeData(
              color: Colors.black, // Back button color
            ),
            actionsIconTheme: const IconThemeData(color: Colors.black),
          ),
          floatingActionButton: vm.isSuccess
              ? FloatingActionButton.extended(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text('Create'),
                  onPressed: () => _openCreateScreen(context, vm),
                )
              : null,
          body: CosmicBackground(
            child: SafeArea(
              child: _Body(screen: this, vm: vm),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCreateScreen(
    BuildContext context,
    PurchaseViewModel vm,
  ) async {
    final record = await Navigator.of(context).push<PurchaseRecord>(
      MaterialPageRoute(builder: (_) => const PurchaseFormScreen()),
    );
    if (record != null && context.mounted) {
      vm.applyCreatedPurchase(record);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryDark,
          content: Text('${record.purchaseNo} created'),
        ),
      );
    }
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.screen, required this.vm});
  final PurchaseScreen screen;
  final PurchaseViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);

    if (vm.isBusy && vm.purchases.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (vm.hasError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(28.sp(context)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 44.sp(context),
                color: AppColors.primary,
              ),
              SizedBox(height: 12.sp(context)),
              Text(
                vm.errorMessage ?? 'Could not load purchases.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.sp(context), color: cosmic.textMuted),
              ),
              SizedBox(height: 16.sp(context)),
              GradientButton(
                label: 'Retry',
                expand: false,
                onPressed: vm.refresh,
              ),
            ],
          ),
        ),
      );
    }

    if (vm.isEmptyResult) {
      return Center(
        child: Text(
          'No purchases yet.',
          style: TextStyle(color: cosmic.textMuted),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: screen._tableWidth(context) + 24.sp(context),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.sp(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeaderRow(columns: PurchaseScreen._columns),
              Divider(height: 1, color: cosmic.cardStroke),
              Expanded(
                child: PagedListView(
                  padding: EdgeInsets.only(bottom: 96.sp(context)),
                  itemCount: vm.purchases.length,
                  hasMore: vm.hasMore,
                  isLoadingMore: vm.isLoadingMore,
                  onLoadMore: vm.loadMore,
                  onRefresh: vm.refresh,
                  separatorBuilder: (context, i) =>
                      Divider(height: 1, color: cosmic.cardStroke),
                  itemBuilder: (context, i) => _DataRow(
                    record: vm.purchases[i],
                    columns: PurchaseScreen._columns,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.columns});
  final List<(String, double)> columns;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.sp(context)),
      child: Row(
        children: [
          for (final col in columns)
            SizedBox(
              width: col.$2.sp(context),
              child: Text(
                col.$1,
                style: TextStyle(
                  fontSize: 14.sp(context),
                  fontWeight: FontWeight.w700,
                  color: cosmic.textPrimary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({required this.record, required this.columns});
  final PurchaseRecord record;
  final List<(String, double)> columns;

  @override
  Widget build(BuildContext context) {
    final cells = [
      record.purchaseNo,
      record.dateLabel,
      record.studentName ?? 'null',
      '${record.userId}',
    ];
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.sp(context)),
      child: Row(
        children: [
          for (var i = 0; i < columns.length; i++)
            SizedBox(
              width: columns[i].$2.sp(context),
              child: Text(
                cells[i],
                style: TextStyle(fontSize: 13.5.sp(context), color: Colors.black),
              ),
            ),
        ],
      ),
    );
  }
}

