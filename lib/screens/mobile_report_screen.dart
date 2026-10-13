import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/generated_report.dart';
import '../data/models/mobile_report.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/mobile_report_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';

/// Letters and spaces only — for name-ish fields (Name, Middle Name, Surname).
final List<TextInputFormatter> _lettersOnly = [
  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
];

/// Digits only, capped at 10 — for mobile number fields.
final List<TextInputFormatter> _mobileNumberOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// Generate Reports › Mobile Report. Pops with the created/updated
/// [GeneratedReport], or `null` if the user backs out. Pass [editId] to edit
/// an existing report instead of creating a new one. Field set mirrors the
/// platform's Mobile Report form: basic information, mobile numbers and
/// cover templates.
class MobileReportScreen extends StatelessWidget {
  const MobileReportScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MobileReportFormViewModel>(
      viewModelBuilder: () => MobileReportFormViewModel(
        repository: Locator.reportRepository,
        editId: editId,
      ),
      onModelReady: (vm) => vm.loadForEdit(),
      builder: (context, vm, _) {
        final isEditing = vm.isEditing;
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            leadingWidth: 78,
            leading: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text('Close',
                  style:
                      TextStyle(color: Colors.black)),
            ),
            title: ShaderMask(
              shaderCallback: (r) => AppColors.primaryGradient.createShader(r),
              child: Text(
                isEditing ? 'Edit Mobile Report' : 'Mobile Report',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
            actions: [
              if (vm.isLoaded)
                TextButton(
                  onPressed: vm.isBusy ? null : () => _create(context, vm),
                  child: Text(
                    vm.isBusy
                        ? (isEditing ? 'Saving…' : 'Creating…')
                        : (isEditing ? 'Save' : 'Create'),
                    style: const TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: !vm.isLoaded
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: AppColors.primary),
                    )
                  : ListView(
                key: ValueKey(vm.isLoaded),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  Entrance(child: _BasicInfoSection(vm: vm)),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 60),
                    child: RepeatableSection(
                      title: 'Mobile Numbers',
                      labelPrefix: 'Mobile No.',
                      values: vm.mobileNumbers,
                      onChanged: vm.setMobileNumber,
                      onAdd: vm.addMobileNumber,
                      onRemove: vm.removeMobileNumber,
                      keyboardType: TextInputType.phone,
                      inputFormatters: _mobileNumberOnly,
                      // helperText: 'At least one field is required',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 100),
                    child: TemplatesSection(
                      frontCoverCount:
                          MobileReportFormViewModel.frontCoverOptions,
                      frontCoverSelected: vm.frontCoverLayout,
                      onFrontCoverSelected: vm.setFrontCoverLayout,
                      borderCount: MobileReportFormViewModel.borderOptions,
                      borderSelected: vm.borderLayout,
                      onBorderSelected: vm.setBorderLayout,
                    ),
                  ),
                  if (vm.hasError) ...[
                    const SizedBox(height: 14),
                    FormErrorText(vm.errorMessage ??
                        (isEditing ? 'Could not save.' : 'Could not create.')),
                  ],
                  const SizedBox(height: 22),
                  GradientButton(
                    label: vm.isBusy
                        ? (isEditing ? 'Saving…' : 'Creating…')
                        : (isEditing ? 'Save Changes' : 'Create Mobile Report'),
                    icon: Icons.check_rounded,
                    onPressed: vm.isBusy ? null : () => _create(context, vm),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _create(
      BuildContext context, MobileReportFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.created);
    }
  }
}

class _BasicInfoSection extends StatelessWidget {
  const _BasicInfoSection({required this.vm});
  final MobileReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Basic Information',
      children: [
        AppTextField(
          label: 'Name',
          required: true,
          initialValue: vm.name,
          onChanged: vm.setName,
          inputFormatters: _lettersOnly,
        ),
        AppTextField(
          label: 'Middle Name',
          initialValue: vm.middleName,
          onChanged: vm.setMiddleName,
          inputFormatters: _lettersOnly,
        ),
        AppTextField(
          label: 'Surname',
          required: true,
          initialValue: vm.surname,
          onChanged: vm.setSurname,
          inputFormatters: _lettersOnly,
        ),
        AppDropdownField<Language>(
          label: 'Language',
          hint: 'Select Language',
          value: vm.languageType,
          items: Language.values,
          itemLabel: (l) => l.label,
          onChanged: vm.setLanguageType,
        ),
      ],
    );
  }
}


