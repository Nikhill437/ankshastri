import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/mini_report.dart';
import '../theme/app_theme.dart';
import '../viewmodels/mini_report_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';

/// Letters and spaces only — for name-ish fields (Name, Surname, nicknames).
final List<TextInputFormatter> _lettersOnly = [
  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
];

/// Digits only, capped at 10 — for mobile number fields.
final List<TextInputFormatter> _mobileNumberOnly = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(10),
];

/// Generate Reports › Mini Report. The combined form — basic information,
/// challenges, business names, mobile numbers and cover templates. Pops with
/// the created/updated report, or `null` if the user backs out. Pass [editId]
/// to edit an existing report instead of creating a new one.
class MiniReportScreen extends StatelessWidget {
  const MiniReportScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MiniReportFormViewModel>(
      viewModelBuilder: () => MiniReportFormViewModel(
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
                isEditing ? 'Edit Mini Report' : 'Mini Report',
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
                      title: 'Challenges',
                      labelPrefix: 'Challenges',
                      values: vm.challenges,
                      onChanged: vm.setChallenge,
                      onAdd: vm.addChallenge,
                      onRemove: vm.removeChallenge,
                      // helperText: 'At least one field is required',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 100),
                    child: RepeatableSection(
                      title: 'Business Names',
                      labelPrefix: 'Business Name.',
                      values: vm.businessNames,
                      onChanged: vm.setBusinessName,
                      onAdd: vm.addBusinessName,
                      onRemove: vm.removeBusinessName,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 140),
                    child: RepeatableSection(
                      title: 'Mobile Numbers',
                      labelPrefix: 'Mobile No.',
                      values: vm.mobileNumbers,
                      onChanged: vm.setMobileNumber,
                      onAdd: vm.addMobileNumber,
                      onRemove: vm.removeMobileNumber,
                      keyboardType: TextInputType.phone,
                      inputFormatters: _mobileNumberOnly,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Entrance(
                    delay: const Duration(milliseconds: 180),
                    child: TemplatesSection(
                      frontCoverCount:
                          MiniReportFormViewModel.frontCoverOptions,
                      frontCoverSelected: vm.frontCoverLayout,
                      onFrontCoverSelected: vm.setFrontCoverLayout,
                      borderCount: MiniReportFormViewModel.borderOptions,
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
                        : (isEditing ? 'Save Changes' : 'Create Mini Report'),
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
      BuildContext context, MiniReportFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.created);
    }
  }
}

class _BasicInfoSection extends StatelessWidget {
  const _BasicInfoSection({required this.vm});
  final MiniReportFormViewModel vm;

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
        AppTextField(
          label: 'Nickname 1',
          initialValue: vm.nickname1,
          onChanged: vm.setNickname1,
          inputFormatters: _lettersOnly,
        ),
        AppTextField(
          label: 'Nickname 2',
          initialValue: vm.nickname2,
          onChanged: vm.setNickname2,
          inputFormatters: _lettersOnly,
        ),
        AppDropdownField<Gender>(
          label: 'Gender',
          hint: 'Select Gender',
          value: vm.gender,
          items: Gender.values,
          itemLabel: (g) => g.label,
          onChanged: vm.setGender,
        ),
        AppDropdownField<Language>(
          label: 'Language',
          hint: 'Select Language',
          value: vm.languageType,
          items: Language.values,
          itemLabel: (l) => l.label,
          onChanged: vm.setLanguageType,
        ),
        AppDateField(
          label: 'Date Of Birth',
          required: true,
          value: vm.dateOfBirth,
          hint: 'Select Date Of Birth',
          onChanged: vm.setDateOfBirth,
        ),
        NumerologyGrid(values: vm.numerology),
        const SizedBox(height: 10),
      ],
    );
  }
}
