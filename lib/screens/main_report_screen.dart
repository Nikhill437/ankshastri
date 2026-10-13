import 'package:flutter/material.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/main_report.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/main_report_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';

/// Generate Reports › Main Report. The platform's most detailed report form.
/// Pops with the created/updated report, or `null` if the user backs out.
/// Pass [editId] to edit an existing report instead of creating a new one.
class MainReportScreen extends StatelessWidget {
  const MainReportScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MainReportFormViewModel>(
      viewModelBuilder: () => MainReportFormViewModel(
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
                isEditing ? 'Edit Main Report' : 'Main Report',
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: Colors.white),
              ),
            ),
            actions: [
              if (vm.isLoaded)
                TextButton(
                  onPressed: vm.isBusy ? null : () => _create(context, vm),
                  child: Text(
                    vm.isBusy ? 'Saving…' : 'Save',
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
                  _entrance(0, _CasePaperSection(vm: vm)),
                  _entrance(1, _NameSynSection(vm: vm)),
                  _entrance(2, _BusinessSection(vm: vm)),
                  _entrance(3, _RemediesSection(vm: vm)),
                  _entrance(4, _NumbersSection(vm: vm)),
                  _entrance(5, _DatesSection(vm: vm)),
                  _entrance(6, _ColorsSection(vm: vm)),
                  _entrance(7, _AlphabetsSection(vm: vm)),
                  _entrance(8, _SuggestionsSection(vm: vm)),
                  _entrance(
                    9,
                    TemplatesSection(
                      frontCoverCount:
                          MainReportFormViewModel.frontCoverOptions,
                      frontCoverSelected: vm.frontCoverLayout,
                      onFrontCoverSelected: vm.setFrontCoverLayout,
                      borderCount: MainReportFormViewModel.borderOptions,
                      borderSelected: vm.borderLayout,
                      onBorderSelected: vm.setBorderLayout,
                    ),
                  ),
                  if (vm.hasError) ...[
                    const SizedBox(height: 14),
                    FormErrorText(vm.errorMessage ?? 'Could not save.'),
                  ],
                  const SizedBox(height: 22),
                  GradientButton(
                    label: vm.isBusy
                        ? 'Saving…'
                        : (isEditing
                            ? 'Save Changes'
                            : 'Save Main Report'),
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

  Widget _entrance(int i, Widget child) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Entrance(
          delay: Duration(milliseconds: 40 * i),
          child: child,
        ),
      );

  Future<void> _create(
      BuildContext context, MainReportFormViewModel vm) async {
    final ok = await vm.save();
    if (ok && context.mounted) {
      Navigator.of(context).pop(vm.created);
    }
  }
}

// ---------------------------------------------------------------------------

class _CasePaperSection extends StatelessWidget {
  const _CasePaperSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Case Paper',
      children: [
        AppDateField(
          label: 'Date',
          value: vm.caseDate,
          hint: 'Select Date',
          onChanged: vm.setCaseDate,
        ),
        AppDropdownField<String>(
          label: 'Search Casepaper',
          hint: 'Search Casepaper',
          value: vm.linkedCasePaper,
          items: MainReportFormViewModel.casePapers,
          itemLabel: (v) => v,
          onChanged: vm.setLinkedCasePaper,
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

class _NameSynSection extends StatelessWidget {
  const _NameSynSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Name Syn Options',
      children: [
        for (var i = 0; i < vm.nameSynOptions.length; i++) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  'Name Syn Option ${i + 1}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (vm.nameSynOptions.length > 1)
                IconButton(
                  onPressed: () => vm.removeNameSyn(i),
                  icon: const Icon(Icons.remove_circle_outline,
                      color: Color(0xFFE0567B), size: 20),
                ),
            ],
          ),
          const SizedBox(height: 8),
          AppTextField(
            label: 'First Name',
            initialValue: vm.nameSynOptions[i].firstName,
            onChanged: (v) => vm.setNameSyn(i, firstName: v),
          ),
          AppTextField(
            label: 'Middle Name',
            initialValue: vm.nameSynOptions[i].middleName,
            onChanged: (v) => vm.setNameSyn(i, middleName: v),
          ),
          AppTextField(
            label: 'Surname',
            initialValue: vm.nameSynOptions[i].surname,
            onChanged: (v) => vm.setNameSyn(i, surname: v),
          ),
          const _PlanesTable(),
          const SizedBox(height: 18),
        ],
        Center(
          child: IconButton(
            onPressed: vm.addNameSyn,
            icon: const Icon(Icons.add_circle,
                color: Color(0xFF3CCB7F), size: 26),
          ),
        ),
      ],
    );
  }
}

/// Static "Planes" reference grid shown under each Name Syn Option — a
/// visual placeholder for the numerology planes calculation.
class _PlanesTable extends StatelessWidget {
  const _PlanesTable();

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final border = TableBorder.all(color: cosmic.cardStroke);
    final headStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: cosmic.textMuted,
    );

    Widget cell(String text, {TextStyle? style}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: Center(
            child: Text(text, textAlign: TextAlign.center, style: style),
          ),
        );

    return Column(
      children: [
        const SizedBox(height: 4),
        Table(
          border: border,
          columnWidths: const {0: FlexColumnWidth(1.1)},
          children: [
            TableRow(children: [
              cell('Planes', style: headStyle),
              cell('First Name', style: headStyle),
              cell('Name & Surname', style: headStyle),
              cell('Full Name', style: headStyle),
            ]),
            for (final plane in const ['M', 'P', 'E', 'I'])
              TableRow(children: [
                cell(plane,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: cosmic.textPrimary)),
                cell('—', style: TextStyle(color: cosmic.textMuted)),
                cell('—', style: TextStyle(color: cosmic.textMuted)),
                cell('—', style: TextStyle(color: cosmic.textMuted)),
              ]),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(color: cosmic.cardStroke),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Planes Calculations', style: headStyle),
              ),
              Divider(height: 1, color: cosmic.cardStroke),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ],
    );
  }
}

class _BusinessSection extends StatelessWidget {
  const _BusinessSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return RepeatableSection(
      title: 'Business',
      labelPrefix: 'Business Name Synchronization',
      values: vm.businessNameSyncs,
      onChanged: vm.setBusinessNameSync,
      onAdd: vm.addBusinessNameSync,
      onRemove: vm.removeBusinessNameSync,
    );
  }
}

class _RemediesSection extends StatelessWidget {
  const _RemediesSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Remedies',
      children: [
        AppDropdownField<String>(
          label: 'Physical Remedies',
          hint: 'Select Physical Remedies',
          value: vm.physicalRemedy,
          items: MainReportFormViewModel.physicalRemedies,
          itemLabel: (v) => v,
          onChanged: vm.setPhysicalRemedy,
        ),
        AppDropdownField<String>(
          label: 'Vastu Remedies',
          hint: 'Select Vastu Remedies',
          value: vm.vastuRemedy,
          items: MainReportFormViewModel.vastuRemedies,
          itemLabel: (v) => v,
          onChanged: vm.setVastuRemedy,
        ),
        AppDropdownField<String>(
          label: 'Vedic Remedies',
          hint: 'Select Vedic Remedies',
          value: vm.vedicRemedy,
          items: MainReportFormViewModel.vedicRemedies,
          itemLabel: (v) => v,
          onChanged: vm.setVedicRemedy,
        ),
      ],
    );
  }
}

class _NumbersSection extends StatelessWidget {
  const _NumbersSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Numbers',
      children: [
        AppTextField(
          label: 'Favourable Numbers',
          initialValue: vm.favourableNumbers,
          keyboardType: TextInputType.number,
          onChanged: vm.setFavourableNumbers,
        ),
        AppTextField(
          label: 'Non Favourable Numbers',
          initialValue: vm.nonFavourableNumbers,
          keyboardType: TextInputType.number,
          onChanged: vm.setNonFavourableNumbers,
        ),
      ],
    );
  }
}

class _DatesSection extends StatelessWidget {
  const _DatesSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Dates',
      children: [
        AppDropdownField<String>(
          label: 'Favourable Dates',
          hint: 'Select Favourable Dates',
          value: vm.favourableDates,
          items: MainReportFormViewModel.dates,
          itemLabel: (v) => v,
          onChanged: vm.setFavourableDates,
        ),
        AppDropdownField<String>(
          label: 'Non Favourable Dates',
          hint: 'Select Non Favourable Dates',
          value: vm.nonFavourableDates,
          items: MainReportFormViewModel.dates,
          itemLabel: (v) => v,
          onChanged: vm.setNonFavourableDates,
        ),
      ],
    );
  }
}

class _ColorsSection extends StatelessWidget {
  const _ColorsSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Colors',
      children: [
        AppDropdownField<String>(
          label: 'Favourable Colors',
          hint: 'Select Favourable Colors',
          value: vm.favourableColors,
          items: MainReportFormViewModel.colors,
          itemLabel: (v) => v,
          onChanged: vm.setFavourableColors,
        ),
        AppDropdownField<String>(
          label: 'Non Favourable Colors',
          hint: 'Select Non Favourable Colors',
          value: vm.nonFavourableColors,
          items: MainReportFormViewModel.colors,
          itemLabel: (v) => v,
          onChanged: vm.setNonFavourableColors,
        ),
      ],
    );
  }
}

class _AlphabetsSection extends StatelessWidget {
  const _AlphabetsSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Alphabets',
      children: [
        AppDropdownField<String>(
          label: 'Favourable Alphabets',
          hint: 'Select Favourable Alphabets',
          value: vm.favourableAlphabets,
          items: MainReportFormViewModel.alphabets,
          itemLabel: (v) => v,
          onChanged: vm.setFavourableAlphabets,
        ),
        AppDropdownField<String>(
          label: 'Non Favourable Alphabets',
          hint: 'Select Non Favourable Alphabets',
          value: vm.nonFavourableAlphabets,
          items: MainReportFormViewModel.alphabets,
          itemLabel: (v) => v,
          onChanged: vm.setNonFavourableAlphabets,
        ),
      ],
    );
  }
}

class _SuggestionsSection extends StatelessWidget {
  const _SuggestionsSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Suggestions',
      children: [
        AppTextField(
          label: 'Email Suggestions',
          initialValue: vm.emailSuggestions,
          maxLines: 2,
          onChanged: vm.setEmailSuggestions,
        ),
        AppTextField(
          label: 'Mobile Number Suggestions',
          initialValue: vm.mobileNumberSuggestions,
          keyboardType: TextInputType.phone,
          onChanged: vm.setMobileNumberSuggestions,
        ),
        AppTextField(
          label: 'Suggested Total For Mobile Numbers',
          initialValue: vm.suggestedTotalForMobile,
          keyboardType: TextInputType.number,
          onChanged: vm.setSuggestedTotalForMobile,
        ),
        AppTextField(
          label: 'Suggested House Numbers',
          initialValue: vm.suggestedHouseNumbers,
          onChanged: vm.setSuggestedHouseNumbers,
        ),
        AppTextField(
          label: 'Suggested Account Number',
          initialValue: vm.suggestedAccountNumber,
          keyboardType: TextInputType.number,
          onChanged: vm.setSuggestedAccountNumber,
        ),
        AppTextField(
          label: 'Other Remedies',
          initialValue: vm.otherRemedies,
          maxLines: 3,
          onChanged: vm.setOtherRemedies,
        ),
      ],
    );
  }
}
