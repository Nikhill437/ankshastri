import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:respix/respix.dart';
import '../core/locator.dart';
import '../core/view_model_builder.dart';
import '../data/models/case_paper.dart' show CasePaperSearchResult;
import '../data/models/main_report.dart';
import '../data/models/name_numerology.dart';
import '../data/report_template_urls.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import '../viewmodels/main_report_form_view_model.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/entrance.dart';
import '../widgets/form_kit.dart';
import '../widgets/gradient_button.dart';
import '../widgets/pdf_zoom.dart';

/// Generate Reports › Main Report. The platform's most detailed report form.
/// Pops with the created/updated report, or `null` if the user backs out.
/// Pass [editId] to edit an existing report instead of creating a new one.
class MainReportScreen extends StatefulWidget {
  const MainReportScreen({super.key, this.editId});

  /// The existing report's id, when editing.
  final String? editId;

  @override
  State<MainReportScreen> createState() => _MainReportScreenState();
}

class _MainReportScreenState extends State<MainReportScreen> {
  /// One key per validatable field, so a failed save can scroll the user to
  /// whichever one is invalid — see [MainReportFormViewModel.erroredField].
  final Map<String, GlobalKey> _fieldKeys = {
    'linkedCasePaper': GlobalKey(),
    'language': GlobalKey(),
  };

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<MainReportFormViewModel>(
      viewModelBuilder: () => MainReportFormViewModel(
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
                isEditing ? 'Edit Main Report' : 'Main Report',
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
                        ? 'Saving…'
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
                  _entrance(0, _CasePaperSection(vm: vm, fieldKeys: _fieldKeys)),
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
                    FormErrorText(vm.errorMessage ?? 'Could not save.'),
                  ],
                  SizedBox(height: 22.sp(context)),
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
        padding: EdgeInsets.only(bottom: 14.sp(context)),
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

// ---------------------------------------------------------------------------

class _CasePaperSection extends StatelessWidget {
  const _CasePaperSection({required this.vm, required this.fieldKeys});
  final MainReportFormViewModel vm;
  final Map<String, GlobalKey> fieldKeys;

  @override
  Widget build(BuildContext context) {
    String? errorFor(String field) =>
        vm.hasError && vm.erroredField == field ? vm.errorMessage : null;

    return CollapsibleSection(
      title: 'Case Paper',
      children: [
        // AppDateField(
        //   label: 'Date',
        //   value: vm.caseDate,
        //   hint: 'Select Date',
        //   onChanged: vm.setCaseDate,
        // ),
        AppSearchDropdownField<CasePaperSearchResult>(
          key: fieldKeys['linkedCasePaper'],
          label: 'Search Casepaper',
          hint: 'Search by name',
          required: true,
          selectedLabel: vm.linkedCasePaperLabel,
          itemLabel: (r) => r.displayName,
          onSearch: vm.searchCasePapers,
          onSelected: vm.setLinkedCasePaper,
          errorText: errorFor('linkedCasePaper'),
        ),
        if (vm.isLoadingLinkedCasePaper)
          Padding(
            padding: EdgeInsets.only(bottom: 16.sp(context)),
            child: Row(
              children: [
                SizedBox(
                  width: 14.sp(context),
                  height: 14.sp(context),
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8.sp(context)),
                Text(
                  'Loading case paper details…',
                  style: TextStyle(fontSize: 12.5.sp(context)),
                ),
              ],
            ),
          ),
        if (vm.linkedCasePaper != null) _LinkedCasePaperPreview(vm: vm),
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

/// Inline PDF preview of the linked Case Paper, shown once one is selected
/// from the "Search Casepaper" field. Re-fetches whenever a different case
/// paper is linked (keyed on its id).
class _LinkedCasePaperPreview extends StatelessWidget {
  const _LinkedCasePaperPreview({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return _InlinePdfPreview(
      previewKey: ValueKey('linked-${vm.linkedCasePaper}'),
      builder: (format) => vm.fetchLinkedCasePaperPdf(),
      errorLabel: 'Could not load this case paper\'s report.',
    );
  }
}

/// Shared bordered, fixed-height PDF preview box used for the linked Case
/// Paper preview.
class _InlinePdfPreview extends StatelessWidget {
  const _InlinePdfPreview({
    required this.previewKey,
    required this.builder,
    required this.errorLabel,
  });

  final Key previewKey;
  final Future<Uint8List> Function(dynamic format) builder;
  final String errorLabel;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Stack(
        children: [
          Container(
            height: 420.sp(context),
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cosmic.cardStroke),
            ),
            child: PdfPreview.builder(
              key: previewKey,
              build: builder,
              canChangeOrientation: false,
              canChangePageFormat: false,
              canDebug: false,
              useActions: false,
              pagesBuilder: zoomablePdfPages,
              loadingWidget: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              onError: (context, error) => Center(
                child: Padding(
                  padding: EdgeInsets.all(16.sp(context)),
                  child: Text(
                    '$errorLabel\n$error',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black87, fontSize: 12.5.sp(context)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 8.sp(context),
            bottom: 8.sp(context),
            child: _PreviewOverlayButton(
              icon: Icons.zoom_in,
              tooltip: 'Open full screen',
              onTap: () => _openFullScreen(context),
            ),
          ),
        ],
      ),
    );
  }

  void _openFullScreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullScreenPdfPreview(
          builder: builder,
          errorLabel: errorLabel,
        ),
      ),
    );
  }
}

class _PreviewOverlayButton extends StatelessWidget {
  const _PreviewOverlayButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black.withValues(alpha: 0.55),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(8.sp(context)),
            child: Icon(icon, size: 18.sp(context), color: Colors.white),
          ),
        ),
      ),
    );
  }
}

/// Full-screen version of [_InlinePdfPreview], pushed when the user taps the
/// zoom hint — gives the PdfPreview widget's built-in double-tap-to-zoom
/// gesture a full viewport to work with, instead of the form's fixed-height
/// preview box.
class _FullScreenPdfPreview extends StatelessWidget {
  const _FullScreenPdfPreview({required this.builder, required this.errorLabel});

  final Future<Uint8List> Function(dynamic format) builder;
  final String errorLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Case Paper',
          style: TextStyle(
            fontSize: 16.sp(context),
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
      ),
      body: PdfPreview.builder(
        build: builder,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowPrinting: false,
        allowSharing: false,
        pagesBuilder: zoomablePdfPages,
        loadingWidget: const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        onError: (context, error) => Center(
          child: Padding(
            padding: EdgeInsets.all(16.sp(context)),
            child: Text(
              '$errorLabel\n$error',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black87, fontSize: 12.5.sp(context)),
            ),
          ),
        ),
      ),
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
                  style: TextStyle(
                    fontSize: 14.sp(context),
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              if (vm.nameSynOptions.length > 1)
                IconButton(
                  onPressed: () => vm.removeNameSyn(i),
                  icon: Icon(Icons.remove_circle_outline,
                      color: const Color(0xFFE0567B), size: 20.sp(context)),
                ),
            ],
          ),
          SizedBox(height: 8.sp(context)),
          AppTextField(
            label: 'First Name',
            initialValue: vm.nameSynOptions[i].firstName,
            onChanged: (v) => vm.setNameSyn(i, firstName: v),
            showNameNumber: true,
          ),
          AppTextField(
            label: 'Middle Name',
            initialValue: vm.nameSynOptions[i].middleName,
            onChanged: (v) => vm.setNameSyn(i, middleName: v),
            showNameNumber: true,
          ),
          AppTextField(
            label: 'Surname',
            initialValue: vm.nameSynOptions[i].surname,
            onChanged: (v) => vm.setNameSyn(i, surname: v),
            showNameNumber: true,
          ),
          _PlanesTable(option: vm.nameSynOptions[i]),
          SizedBox(height: 18.sp(context)),
        ],
        Center(
          child: IconButton(
            onPressed: vm.addNameSyn,
            icon: Icon(Icons.add_circle,
                color: const Color(0xFF3CCB7F), size: 26.sp(context)),
          ),
        ),
      ],
    );
  }
}

/// "Planes" grid shown under each Name Syn Option — counts how many letters
/// of the First Name, Name & Surname, and Full Name combinations fall on
/// each of the Mental/Physical/Emotional/Intuitional planes (same mapping
/// the web app's `getPlaneCountsAndStr` uses), plus a letter-by-letter
/// breakdown for the full name.
class _PlanesTable extends StatelessWidget {
  const _PlanesTable({required this.option});
  final NameSynOption option;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final border = TableBorder.all(color: cosmic.cardStroke);
    final headStyle = TextStyle(
      fontSize: 11.sp(context),
      fontWeight: FontWeight.w700,
      color: cosmic.textMuted,
    );

    Widget cell(String text, {TextStyle? style}) => Padding(
          padding: EdgeInsets.symmetric(
              vertical: 10.sp(context), horizontal: 6.sp(context)),
          child: Center(
            child: Text(text, textAlign: TextAlign.center, style: style),
          ),
        );

    final firstName = option.firstName;
    final nameAndSurname = '${option.firstName} ${option.surname}'.trim();
    final fullName =
        '${option.firstName} ${option.middleName} ${option.surname}'.trim();

    final firstNamePlanes = calculatePlaneCounts(firstName);
    final nameAndSurnamePlanes = calculatePlaneCounts(nameAndSurname);
    final fullNamePlanes = calculatePlaneCounts(fullName);

    String countFor(PlaneCounts counts, String plane) {
      final value = switch (plane) {
        'M' => counts.m,
        'P' => counts.p,
        'E' => counts.e,
        'I' => counts.i,
        _ => 0,
      };
      return value == 0 ? '—' : '$value';
    }

    return Column(
      children: [
        SizedBox(height: 4.sp(context)),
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
                        fontSize: 12.sp(context),
                        fontWeight: FontWeight.w600,
                        color: cosmic.textPrimary)),
                cell(countFor(firstNamePlanes, plane),
                    style: TextStyle(color: cosmic.textMuted)),
                cell(countFor(nameAndSurnamePlanes, plane),
                    style: TextStyle(color: cosmic.textMuted)),
                cell(countFor(fullNamePlanes, plane),
                    style: TextStyle(color: cosmic.textMuted)),
              ]),
          ],
        ),
        SizedBox(height: 8.sp(context)),
        _PlanesCalculationsBox(option: option),
      ],
    );
  }
}

/// "Planes Calculations" box: each Name Syn Option word (First/Middle/
/// Surname) with its letter-by-letter plane string (e.g. "Mahesh" →
/// "PMMPEM") and Chaldean total, plus the first name's share of the combined
/// total as a fraction — matching the real report's rendered layout.
class _PlanesCalculationsBox extends StatelessWidget {
  const _PlanesCalculationsBox({required this.option});
  final NameSynOption option;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final headStyle = TextStyle(
      fontSize: 11.sp(context),
      fontWeight: FontWeight.w700,
      color: cosmic.textMuted,
    );
    final border = TableBorder.all(color: cosmic.cardStroke);

    Widget cell(String text, {TextStyle? style}) => Padding(
          padding: EdgeInsets.symmetric(
              vertical: 10.sp(context), horizontal: 6.sp(context)),
          child: Center(
            child: Text(text, textAlign: TextAlign.center, style: style),
          ),
        );

    final words = [option.firstName, option.middleName, option.surname];
    final totals = [
      for (final w in words) calculateChaldeanName(w).total,
    ];
    final planeStrings = [
      for (final w in words)
        calculatePlaneCounts(w).letters.map((l) => l.$2).join(),
    ];
    final sumTotal = totals.fold(0, (a, b) => a + b);

    final nameStyle = TextStyle(
      fontSize: 12.5.sp(context),
      fontWeight: FontWeight.w600,
      color: cosmic.textPrimary,
    );
    final planeStyle = TextStyle(
      fontSize: 12.sp(context),
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
    );
    final totalStyle = TextStyle(
      fontSize: 13.sp(context),
      fontWeight: FontWeight.w700,
      color: cosmic.textPrimary,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(color: cosmic.cardStroke),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8.sp(context)),
            child: Text('Planes Calculations', style: headStyle),
          ),
          Divider(height: 1, color: cosmic.cardStroke),
          Table(
            border: border,
            children: [
              TableRow(children: [
                for (final w in words)
                  cell(w.trim().isEmpty ? '—' : w, style: nameStyle),
              ]),
              TableRow(children: [
                for (final s in planeStrings)
                  cell(s.isEmpty ? '—' : s, style: planeStyle),
              ]),
              TableRow(children: [
                for (final t in totals) cell('$t', style: totalStyle),
              ]),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(
                vertical: 8.sp(context), horizontal: 10.sp(context)),
            child: Text(
              '${totals.first} ⁄ $sumTotal',
              style: TextStyle(fontSize: 11.5.sp(context), color: cosmic.textMuted),
            ),
          ),
        ],
      ),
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
      showNameNumber: true,
      maxItems: 5,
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
        AppDropdownMultiSelectField<String>(
          label: 'Physical Remedies',
          hint: 'Select physical remedies',
          items: MainReportFormViewModel.physicalRemedies,
          itemLabel: (v) => v,
          selected: vm.physicalRemedy,
          onChanged: vm.setPhysicalRemedy,
        ),
        AppDropdownMultiSelectField<String>(
          label: 'Vastu Remedies',
          hint: 'Select vastu remedies',
          items: MainReportFormViewModel.vastuRemedies,
          itemLabel: (v) => v,
          selected: vm.vastuRemedy,
          onChanged: vm.setVastuRemedy,
        ),
        AppDropdownMultiSelectField<String>(
          label: 'Vedic Remedies',
          hint: 'Select vedic remedies',
          items: MainReportFormViewModel.vedicRemedies,
          itemLabel: (v) => v,
          selected: vm.vedicRemedy,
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

/// Selectable range for the Favourable/Non Favourable Numbers multiselect.
final List<int> _numberOptions = List.generate(9, (i) => i + 1);

class _DatesSection extends StatelessWidget {
  const _DatesSection({required this.vm});
  final MainReportFormViewModel vm;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Dates',
      children: [
        AppMultiSelectField<String>(
          label: 'Favourable Dates',
          items: MainReportFormViewModel.dates,
          itemLabel: (v) => v,
          selected: vm.favourableDates,
          onChanged: vm.setFavourableDates,
        ),
        AppMultiSelectField<String>(
          label: 'Non Favourable Dates',
          items: MainReportFormViewModel.dates,
          itemLabel: (v) => v,
          selected: vm.nonFavourableDates,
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
        AppMultiSelectField<String>(
          label: 'Favourable Colors',
          items: MainReportFormViewModel.colors,
          itemLabel: (v) => v,
          selected: vm.favourableColors,
          onChanged: vm.setFavourableColors,
        ),
        AppMultiSelectField<String>(
          label: 'Non Favourable Colors',
          items: MainReportFormViewModel.colors,
          itemLabel: (v) => v,
          selected: vm.nonFavourableColors,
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
        AppMultiSelectField<String>(
          label: 'Favourable Alphabets',
          items: MainReportFormViewModel.alphabets,
          itemLabel: (v) => v,
          selected: vm.favourableAlphabets,
          onChanged: vm.setFavourableAlphabets,
        ),
        AppMultiSelectField<String>(
          label: 'Non Favourable Alphabets',
          items: MainReportFormViewModel.alphabets,
          itemLabel: (v) => v,
          selected: vm.nonFavourableAlphabets,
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
