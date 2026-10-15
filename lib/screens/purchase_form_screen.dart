import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/app_user.dart';
import '../data/models/generated_report.dart';
import '../data/models/purchase_record.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/purchase_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';

/// Modules › Purchase › New Report Purchase. Pops with the created
/// [PurchaseRecord], or `null` if the user backs out.
class PurchaseFormScreen extends StatelessWidget {
  const PurchaseFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<PurchaseFormViewModel>(
      viewModelBuilder: () => PurchaseFormViewModel(
        purchaseRepository: Locator.purchaseRepository,
        userRepository: Locator.userRepository,
      ),
      onModelReady: (vm) => vm.loadStudents(),
      builder: (context, vm, _) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leadingWidth: 78,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                'New Report Purchase',
                style: TextStyle(
                  fontSize: 16.sp(context),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  pageSidePadding(context),
                  8.sp(context),
                  pageSidePadding(context),
                  40.sp(context),
                ),
                children: [
                  Entrance(child: _DetailsSection(vm: vm)),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 60),
                    child: _ReportsSection(vm: vm),
                  ),
                  if (vm.hasError) ...[
                    SizedBox(height: 14.sp(context)),
                    FormErrorText(vm.errorMessage ?? 'Could not save.'),
                  ],
                  SizedBox(height: 22.sp(context)),
                  GradientButton(
                    label: vm.isBusy ? 'Saving…' : 'Save',
                    icon: Icons.check_rounded,
                    onPressed: vm.isBusy ? null : () => _save(context, vm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _save(BuildContext context, PurchaseFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.created);
    }
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.vm});
  final PurchaseFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Purchase Details',
      children: [
        const _ReadOnlyField(
          label: 'Purchase Number',
          value: 'Auto-generated on save',
        ),
        AppDateField(
          label: 'Purchase Date',
          required: true,
          value: vm.date,
          hint: 'Select Purchase Date',
          onChanged: vm.setDate,
        ),
        if (vm.isLoadingStudents)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.sp(context)),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          )
        else
          AppDropdownField<AppUser>(
            label: 'Select Student',
            hint: 'Select Student',
            required: true,
            value: vm.student,
            items: vm.students,
            itemLabel: (u) => u.name,
            onChanged: vm.setStudent,
          ),
        if (vm.studentsError != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.sp(context)),
            child: FormErrorText(vm.studentsError!),
          ),
      ],
    );
  }
}

/// A disabled-looking field matching the form's visual language, used for the
/// auto-generated purchase number.
class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          InputDecorator(
            decoration: appFieldDecoration(context),
            child: Text(
              value,
              style: GoogleFonts.poppins(fontSize: 14.sp(context), color: cosmic.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportsSection extends StatelessWidget {
  const _ReportsSection({required this.vm});
  final PurchaseFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return CollapsibleSection(
      title: 'Reports',
      children: [
        for (var i = 0; i < vm.items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 10.sp(context)),
            child: _ReportItemTile(
              item: vm.items[i],
              onEdit: () => _openAddReportSheet(context, vm, editIndex: i),
              onDelete: () => vm.removeItem(i),
            ),
          ),
        if (vm.items.isEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 10.sp(context)),
            child: Text(
              'No reports added yet.',
              style: TextStyle(fontSize: 12.5.sp(context), color: cosmic.textMuted),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: 8.sp(context)),
          child: GradientButton(
            label: 'Add Report',
            icon: Icons.add,
            style: GradientButtonStyle.outlined,
            onPressed: () => _openAddReportSheet(context, vm),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddReportSheet(
    BuildContext context,
    PurchaseFormViewModel vm, {
    int? editIndex,
  }) async {
    final initial = editIndex != null ? vm.items[editIndex] : null;
    final result = await showModalBottomSheet<PurchaseReportItem>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddReportItemSheet(initial: initial),
    );
    if (result == null) return;
    if (editIndex != null) {
      vm.updateItem(editIndex, result);
    } else {
      vm.addItem(result);
    }
  }
}

class _ReportItemTile extends StatelessWidget {
  const _ReportItemTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final PurchaseReportItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: 14.sp(context), vertical: 10.sp(context)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cosmic.cardStroke),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.kind.label,
                  style: TextStyle(
                    fontSize: 14.sp(context),
                    fontWeight: FontWeight.w600,
                    color: cosmic.textPrimary,
                  ),
                ),
                SizedBox(height: 2.sp(context)),
                Text(
                  'Qty: ${item.quantity}',
                  style: TextStyle(fontSize: 12.sp(context), color: cosmic.textMuted),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            visualDensity: VisualDensity.compact,
            tooltip: 'Edit',
            icon: Icon(
              Icons.edit_outlined,
              size: 18.sp(context),
              color: AppColors.primary,
            ),
          ),
          IconButton(
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            tooltip: 'Delete',
            icon: Icon(
              Icons.delete_outline,
              size: 18.sp(context),
              color: const Color(0xFFE0567B),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddReportItemSheet extends StatefulWidget {
  const _AddReportItemSheet({this.initial});
  final PurchaseReportItem? initial;

  @override
  State<_AddReportItemSheet> createState() => _AddReportItemSheetState();
}

class _AddReportItemSheetState extends State<_AddReportItemSheet> {
  ReportKind? _kind;
  String _quantity = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _kind = widget.initial?.kind;
    _quantity = widget.initial?.quantity.toString() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final isEditing = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.sp(context),
        right: 16.sp(context),
        top: 8.sp(context),
        bottom: MediaQuery.of(context).viewInsets.bottom + 16.sp(context),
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
                margin: EdgeInsets.only(bottom: 16.sp(context)),
                decoration: BoxDecoration(
                  color: cosmic.cardStroke,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              isEditing ? 'Edit report' : 'Add report',
              style: TextStyle(
                fontSize: 17.sp(context),
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
            SizedBox(height: 16.sp(context)),
            AppDropdownField<ReportKind>(
              label: 'Select Type',
              hint: 'Select report type',
              required: true,
              value: _kind,
              items: ReportKind.values,
              itemLabel: (k) => k.label,
              onChanged: (v) => setState(() => _kind = v),
            ),
            AppTextField(
              label: 'Quantity',
              required: true,
              initialValue: _quantity,
              keyboardType: TextInputType.number,
              onChanged: (v) => setState(() => _quantity = v),
            ),
            if (_error != null) ...[
              SizedBox(height: 4.sp(context)),
              FormErrorText(_error!),
              SizedBox(height: 8.sp(context)),
            ],
            GradientButton(
              label: isEditing ? 'Update' : 'Add',
              icon: Icons.check_rounded,
              onPressed: () {
                final qty = int.tryParse(_quantity.trim());
                if (_kind == null) {
                  setState(() => _error = 'Select a report type.');
                  return;
                }
                if (qty == null || qty <= 0) {
                  setState(() => _error = 'Enter a valid quantity.');
                  return;
                }
                Navigator.of(
                  context,
                ).pop(PurchaseReportItem(kind: _kind!, quantity: qty));
              },
            ),
          ],
        ),
      ),
    );
  }
}
