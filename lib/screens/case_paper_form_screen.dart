import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/case_paper.dart';
import '../data/models/generated_report.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/case_paper_form_view_model.dart';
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

/// Digits with `,`/space separators — for comma-separated number lists
/// (Favourable Numbers, Non Favourable Numbers).
final List<TextInputFormatter> _digitsListOnly = [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9, ]')),
];

/// Generate Reports › Case Paper. Pops with the created [GeneratedReport], or
/// `null` if the user backs out. Field set mirrors the platform's Case Paper
/// form: basic information, challenges, business names and mobile numbers.
class CasePaperFormScreen extends StatelessWidget {
  const CasePaperFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CasePaperFormViewModel>(
      viewModelBuilder: () =>
          CasePaperFormViewModel(repository: Locator.reportRepository),
      builder: (context, vm, _) {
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
              child: const Text(
                'Case Paper',
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
            actions: [
              TextButton(
                onPressed: vm.isBusy ? null : () => _create(context, vm),
                child: Text(
                  vm.isBusy ? 'Creating…' : 'Create',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          body: CosmicBackground(
            child: SafeArea(
              child: ListView(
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
                      helperText: 'At least one field is required',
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
                  if (vm.hasError) ...[
                    const SizedBox(height: 14),
                    FormErrorText(vm.errorMessage ?? 'Could not create.'),
                  ],
                  const SizedBox(height: 22),
                  GradientButton(
                    label: vm.isBusy ? 'Creating…' : 'Create Case Paper',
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
      BuildContext context, CasePaperFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.created);
    }
  }
}

class _BasicInfoSection extends StatelessWidget {
  const _BasicInfoSection({required this.vm});
  final CasePaperFormViewModel vm;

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
        AppDateField(
          label: 'Date Of Birth',
          required: true,
          value: vm.dateOfBirth,
          hint: 'Select Date Of Birth',
          onChanged: vm.setDateOfBirth,
        ),
        NumerologyGrid(values: vm.numerology),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Favourable Numbers',
          initialValue: vm.favourableNumbers,
          keyboardType: TextInputType.number,
          onChanged: vm.setFavourableNumbers,
          inputFormatters: _digitsListOnly,
        ),
        AppTextField(
          label: 'Non Favourable Numbers',
          initialValue: vm.nonFavourableNumbers,
          keyboardType: TextInputType.number,
          onChanged: vm.setNonFavourableNumbers,
          inputFormatters: _digitsListOnly,
        ),
      ],
    );
  }
}


