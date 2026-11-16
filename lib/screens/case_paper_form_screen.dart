import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/case_paper.dart';
import '../data/models/generated_report.dart';
import '../theme/app_theme.dart';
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

/// Selectable range for the Favourable/Non Favourable Numbers multiselect.
final List<int> _numberOptions = List.generate(9, (i) => i + 1);

/// Latest date the Date Of Birth picker allows — blocks today and the
/// future, since a birth date can't be either.
DateTime _yesterday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1));
}

/// Generate Reports › Case Paper. Pops with the created/updated
/// [GeneratedReport], or `null` if the user backs out. Pass [editId] to edit
/// an existing report instead of creating a new one. Field set mirrors the
/// platform's Case Paper form: basic information, challenges, business names
/// and mobile numbers.
class CasePaperFormScreen extends StatefulWidget {
  const CasePaperFormScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  State<CasePaperFormScreen> createState() => _CasePaperFormScreenState();
}

class _CasePaperFormScreenState extends State<CasePaperFormScreen> {
  /// One key per validatable field, so a failed save can scroll the user to
  /// whichever one is invalid — see [CasePaperFormViewModel.erroredField].
  final Map<String, GlobalKey> _fieldKeys = {
    'name': GlobalKey(),
    'surname': GlobalKey(),
    'middleName': GlobalKey(),
    'nickname1': GlobalKey(),
    'nickname2': GlobalKey(),
    'dateOfBirth': GlobalKey(),
    'gender': GlobalKey(),
    'language': GlobalKey(),
    'challenges': GlobalKey(),
    'mobileNumbers': GlobalKey(),
  };

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<CasePaperFormViewModel>(
      viewModelBuilder: () => CasePaperFormViewModel(
        repository: Locator.reportRepository,
        editId: widget.editId,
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
                isEditing ? 'Edit Case Paper' : 'Case Paper',
                style: TextStyle(
                    fontSize: 16.sp(context),
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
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
                    style: TextStyle(
                        fontSize: 14.sp(context),
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700),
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
                padding: EdgeInsets.fromLTRB(
                  pageSidePadding(context),
                  8.sp(context),
                  pageSidePadding(context),
                  40.sp(context),
                ),
                children: [
                  Entrance(child: _BasicInfoSection(vm: vm, fieldKeys: _fieldKeys)),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 60),
                    child: RepeatableSection(
                      key: _fieldKeys['challenges'],
                      title: 'Challenges',
                      required: true,
                      labelPrefix: 'Challenges',
                      values: vm.challenges,
                      onChanged: vm.setChallenge,
                      onAdd: vm.addChallenge,
                      onRemove: vm.removeChallenge,
                      maxItems: 5,
                      helperText: vm.hasError && vm.erroredField == 'challenges'
                          ? vm.errorMessage
                          : null,
                    ),
                  ),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 100),
                    child: RepeatableSection(
                      title: 'Business Names',
                      labelPrefix: 'Business Name.',
                      values: vm.businessNames,
                      onChanged: vm.setBusinessName,
                      onAdd: vm.addBusinessName,
                      onRemove: vm.removeBusinessName,
                      showNameNumber: true,
                      maxItems: 5,
                    ),
                  ),
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 140),
                    child: RepeatableSection(
                      key: _fieldKeys['mobileNumbers'],
                      title: 'Mobile Numbers',
                      labelPrefix: 'Mobile No.',
                      values: vm.mobileNumbers,
                      onChanged: vm.setMobileNumber,
                      onAdd: vm.addMobileNumber,
                      onRemove: vm.removeMobileNumber,
                      keyboardType: TextInputType.phone,
                      inputFormatters: _mobileNumberOnly,
                      maxItems: 5,
                      helperText: vm.hasError && vm.erroredField == 'mobileNumbers'
                          ? vm.errorMessage
                          : null,
                    ),
                  ),
                  if (vm.hasError && vm.erroredField == null) ...[
                    SizedBox(height: 14.sp(context)),
                    FormErrorText(vm.errorMessage ??
                        (isEditing ? 'Could not save.' : 'Could not create.')),
                  ],
                  SizedBox(height: 22.sp(context)),
                  GradientButton(
                    label: vm.isBusy
                        ? (isEditing ? 'Saving…' : 'Creating…')
                        : (isEditing ? 'Save Changes' : 'Create Case Paper'),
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
      return;
    }
    _scrollToField(vm.erroredField);
  }

  void _scrollToField(String? field) {
    if (field == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _fieldKeys[field]?.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    });
  }
}

class _BasicInfoSection extends StatelessWidget {
  const _BasicInfoSection({required this.vm, required this.fieldKeys});
  final CasePaperFormViewModel vm;
  final Map<String, GlobalKey> fieldKeys;

  @override
  Widget build(BuildContext context) {
    String? errorFor(String field) =>
        vm.hasError && vm.erroredField == field ? vm.errorMessage : null;

    return CollapsibleSection(
      title: 'Basic Information',
      children: [
        AppTextField(
          key: fieldKeys['name'],
          label: 'Name',
          required: true,
          initialValue: vm.name,
          onChanged: vm.setName,
          inputFormatters: _lettersOnly,
          errorText: errorFor('name'),
          showNameNumber: true,
        ),
        AppTextField(
          key: fieldKeys['middleName'],
          label: 'Middle Name',
          initialValue: vm.middleName,
          onChanged: vm.setMiddleName,
          inputFormatters: _lettersOnly,
          errorText: errorFor('middleName'),
          showNameNumber: true,
        ),
        AppTextField(
          key: fieldKeys['surname'],
          label: 'Surname',
          required: true,
          initialValue: vm.surname,
          onChanged: vm.setSurname,
          inputFormatters: _lettersOnly,
          errorText: errorFor('surname'),
          showNameNumber: true,
        ),
        AppTextField(
          key: fieldKeys['nickname1'],
          label: 'Nickname 1',
          initialValue: vm.nickname1,
          onChanged: vm.setNickname1,
          inputFormatters: _lettersOnly,
          errorText: errorFor('nickname1'),
          showNameNumber: true,
        ),
        AppTextField(
          key: fieldKeys['nickname2'],
          label: 'Nickname 2',
          initialValue: vm.nickname2,
          onChanged: vm.setNickname2,
          inputFormatters: _lettersOnly,
          errorText: errorFor('nickname2'),
          showNameNumber: true,
        ),
        AppDropdownField<Gender>(
          key: fieldKeys['gender'],
          label: 'Gender',
          hint: 'Select Gender',
          required: true,
          value: vm.gender,
          items: Gender.values,
          itemLabel: (g) => g.label,
          onChanged: vm.setGender,
          errorText: errorFor('gender'),
        ),
        if (!vm.isEditing)
          AppDropdownField<Language>(
            key: fieldKeys['language'],
            label: 'Language',
            hint: 'Select Language',
            required: true,
            value: vm.languageType,
            items: Language.values,
            itemLabel: (l) => l.label,
            disabledItems: const {Language.english},
            onChanged: vm.setLanguageType,
            errorText: errorFor('language'),
          ),
        AppDateField(
          key: fieldKeys['dateOfBirth'],
          label: 'Date Of Birth',
          required: true,
          value: vm.dateOfBirth,
          hint: 'Select Date Of Birth',
          onChanged: vm.setDateOfBirth,
          errorText: errorFor('dateOfBirth'),
          lastSelectableDate: _yesterday(),
          showAge: true,
        ),
        NumerologyGrid(values: vm.numerology),
        SizedBox(height: 16.sp(context)),
        AppMultiSelectField<int>(
          label: 'Favourable Numbers',
          items: _numberOptions,
          itemLabel: (n) => '$n',
          selected: vm.favourableNumbers,
          onChanged: vm.setFavourableNumbers,
        ),
        AppMultiSelectField<int>(
          label: 'Non Favourable Numbers',
          items: _numberOptions,
          itemLabel: (n) => '$n',
          selected: vm.nonFavourableNumbers,
          onChanged: vm.setNonFavourableNumbers,
        ),
      ],
    );
  }
}
