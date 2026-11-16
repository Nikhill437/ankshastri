import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/generated_report.dart';
import '../data/models/mobile_report.dart';
import '../data/report_template_urls.dart';
import '../theme/app_theme.dart';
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
class MobileReportScreen extends StatefulWidget {
  const MobileReportScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  State<MobileReportScreen> createState() => _MobileReportScreenState();
}

class _MobileReportScreenState extends State<MobileReportScreen> {
  /// One key per validatable field, so a failed save can scroll the user to
  /// whichever one is invalid — see [MobileReportFormViewModel.erroredField].
  final Map<String, GlobalKey> _fieldKeys = {
    'name': GlobalKey(),
    'surname': GlobalKey(),
    'middleName': GlobalKey(),
    'language': GlobalKey(),
    'mobileNumbers': GlobalKey(),
  };

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MobileReportFormViewModel>(
      viewModelBuilder: () => MobileReportFormViewModel(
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
                isEditing ? 'Edit Mobile Report' : 'Mobile Report',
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
                  SizedBox(height: 14.sp(context)),
                  Entrance(
                    delay: const Duration(milliseconds: 100),
                    child: TemplatesSection(
                      frontCoverUrls: coverTemplateUrls,
                      frontCoverSelected: vm.frontCoverLayout,
                      onFrontCoverSelected: vm.setFrontCoverLayout,
                      borderUrls: borderTemplateUrls,
                      borderSelected: vm.borderLayout,
                      onBorderSelected: vm.setBorderLayout,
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
  final MobileReportFormViewModel vm;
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
      ],
    );
  }
}
