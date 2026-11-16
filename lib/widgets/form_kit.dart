import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:respix/respix.dart';
import '../data/models/name_numerology.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import 'glass_card.dart';

/// Shared building blocks for the app's data-entry forms (User Registration,
/// Case Paper, …). Every field renders a label above a boxed input in the
/// premium purple style and adapts to the ambient [CosmicTheme].

/// The horizontal page margin every full-screen list/form uses — wider on
/// tablet/desktop so content doesn't stretch edge-to-edge on a big screen.
double pageSidePadding(BuildContext context) =>
    context.responsive(mobile: 16.0, tablet: 32.0, desktop: 64.0);

InputDecoration appFieldDecoration(
  BuildContext context, {
  String? hint,
  String? errorText,
}) {
  final cosmic = CosmicTheme.of(context);
  return InputDecoration(
    isDense: true,
    filled: true,
    hintText: hint,
    errorText: errorText,
    errorMaxLines: 3,
    fillColor: Colors.white.withValues(alpha: cosmic.isLight ? 0.55 : 0.06),
    contentPadding: EdgeInsets.symmetric(
      horizontal: 14.sp(context),
      vertical: 12.sp(context),
    ),
    hintStyle: TextStyle(color: cosmic.textMuted, fontSize: 13.sp(context)),
    errorStyle: TextStyle(
      color: const Color(0xFFE0567B),
      fontSize: 11.5.sp(context),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: cosmic.cardStroke),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.7)),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE0567B)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE0567B), width: 1.4),
    ),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(
    this.text, {
    super.key,
    this.required = false,
    this.trailing,
  });
  final String text;
  final bool required;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp(context)),
      child: Row(
        children: [
          RichText(
            text: TextSpan(
              text: text,
              style: GoogleFonts.poppins(
                fontSize: 12.5.sp(context),
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
              children: required
                  ? const [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: Color(0xFFE0567B)),
                      ),
                    ]
                  : null,
            ),
          ),
          if (trailing != null) ...[SizedBox(width: 8.sp(context)), trailing!],
        ],
      ),
    );
  }
}

/// The Chaldean letter-sum score for [value] — the same `.total` the Name /
/// Business Name calculators compute and display as "Score" — or `null` if
/// there isn't at least one letter to compute from.
int? _nameNumberFor(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  final total = calculateChaldeanName(trimmed).total;
  return total > 0 ? total : null;
}

/// Small pill badge showing a computed name number next to a [FieldLabel].
class _NameNumberBadge extends StatelessWidget {
  const _NameNumberBadge({required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 7.sp(context),
        vertical: 2.sp(context),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: AppColors.primaryGradient,
      ),
      child: Text(
        '$number',
        style: TextStyle(
          fontSize: 11.sp(context),
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.required = false,
    this.keyboardType,
    this.maxLines = 1,
    this.hint,
    this.inputFormatters,
    this.errorText,
    this.showNameNumber = false,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool required;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? hint;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;

  /// Shows the Chaldean name number (same calculation as the Name / Business
  /// Name calculators) next to the label, computed live from [initialValue].
  final bool showNameNumber;

  @override
  Widget build(BuildContext context) {
    final nameNumber = showNameNumber ? _nameNumberFor(initialValue) : null;
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(
            label,
            required: required,
            trailing: nameNumber == null
                ? null
                : _NameNumberBadge(number: nameNumber),
          ),
          TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            keyboardType: keyboardType,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            cursorColor: AppColors.primary,
            style: TextStyle(color: Colors.black, fontSize: 14.sp(context)),
            decoration: appFieldDecoration(
              context,
              hint: hint,
              errorText: errorText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Current age in whole years for a [dob] as of [now] — the day/month of
/// birth hasn't occurred yet this year counts one year less.
int _ageFor(DateTime dob, DateTime now) {
  var age = now.year - dob.year;
  if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
    age--;
  }
  return age;
}

/// Small pill badge showing arbitrary text next to a [FieldLabel] — same
/// look as [_NameNumberBadge], for non-numeric content like an age range.
class _TextBadge extends StatelessWidget {
  const _TextBadge({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 7.sp(context),
        vertical: 2.sp(context),
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: AppColors.primaryGradient,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.sp(context),
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Inserts '/' after the 2nd and 4th digit as the user types, formatting a
/// digits-only date entry as `dd/mm/yyyy` live.
class _DateSlashFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    // Backspacing over an auto-inserted '/' only removes that separator,
    // leaving the digit count unchanged — which would otherwise make this
    // formatter reinsert the same '/' right back, so backspace would
    // visibly do nothing. Treat that as deleting the digit before it too.
    final isDeletion = newValue.text.length < oldValue.text.length;
    if (isDeletion && digits.isNotEmpty) {
      final oldDigits = oldValue.text.replaceAll(RegExp(r'[^0-9]'), '');
      if (digits.length == oldDigits.length) {
        digits = digits.substring(0, digits.length - 1);
      }
    }
    if (digits.length > 8) digits = digits.substring(0, 8);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      if (i == 1 || i == 3) buffer.write('/');
    }
    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

/// Parses a completed `dd/mm/yyyy` entry, or `null` if it isn't a real date.
DateTime? _parseTypedDate(String text) {
  final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text);
  if (match == null) return null;
  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);
  if (month < 1 || month > 12) return null;
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

String _formatDDMMYYYY(DateTime? date) => date == null
    ? ''
    : '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/${date.year}';

class AppDateField extends StatefulWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.hint = 'Select date',
    this.errorText,
    this.lastSelectableDate,
    this.showAge = false,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final String hint;
  final String? errorText;

  /// Latest date the picker allows choosing — defaults to today. Pass
  /// yesterday (e.g. `DateTime.now().subtract(const Duration(days: 1))`) to
  /// block today and every future date, as a Date of Birth field should.
  final DateTime? lastSelectableDate;

  /// Shows "(current age/next birthday age)" next to the label, computed
  /// live from [value] — e.g. a 13-year-old shows "(13/14)".
  final bool showAge;

  @override
  State<AppDateField> createState() => _AppDateFieldState();
}

class _AppDateFieldState extends State<AppDateField> {
  late final TextEditingController _controller =
      TextEditingController(text: _formatDDMMYYYY(widget.value));

  @override
  void didUpdateWidget(covariant AppDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    final formatted = _formatDDMMYYYY(widget.value);
    if (formatted != _controller.text) {
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openPicker() async {
    final maxDate = widget.lastSelectableDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.value ?? maxDate,
      firstDate: DateTime(1930),
      lastDate: maxDate,
      // The built-in keyboard-entry mode is disabled — typing is handled
      // directly in the field below instead, so there's no second, easily
      // mis-themed text input to keep readable.
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (context, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) widget.onChanged(picked);
  }

  void _onTextChanged(String text) {
    if (text.length != 10) return;
    final parsed = _parseTypedDate(text);
    if (parsed == null) return;
    final maxDate = widget.lastSelectableDate ?? DateTime.now();
    if (parsed.isBefore(DateTime(1930)) || parsed.isAfter(maxDate)) return;
    widget.onChanged(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final age = widget.showAge && widget.value != null
        ? _ageFor(widget.value!, DateTime.now())
        : null;

    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(
            widget.label,
            required: widget.required,
            trailing: age == null
                ? null
                : _TextBadge(text: '($age/${age + 1})'),
          ),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              _DateSlashFormatter(),
            ],
            onChanged: _onTextChanged,
            cursorColor: AppColors.primary,
            style: TextStyle(fontSize: 14.sp(context), color: Colors.black),
            decoration:
                appFieldDecoration(
                  context,
                  hint: widget.hint,
                  errorText: widget.errorText,
                ).copyWith(
                  suffixIcon: IconButton(
                    onPressed: _openPicker,
                    icon: Icon(
                      Icons.calendar_today_outlined,
                      size: 17.sp(context),
                      color: cosmic.textMuted,
                    ),
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.required = false,
    this.errorText,
    this.disabledItems = const {},
    this.disabledHint = 'Coming soon',
  });

  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String? errorText;

  /// Items rendered greyed-out and unselectable, suffixed with
  /// [disabledHint] — e.g. a language still in development.
  final Set<T> disabledItems;
  final String disabledHint;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            decoration: appFieldDecoration(context, errorText: errorText),
            hint: Text(
              hint,
              style: TextStyle(
                color: cosmic.textMuted,
                fontSize: 14.sp(context),
              ),
            ),
            dropdownColor: cosmic.isLight
                ? const Color(0xFFF3EAFB)
                : AppColors.cardTop,
            icon: Icon(Icons.keyboard_arrow_down, color: cosmic.textMuted),
            style: TextStyle(
              color: cosmic.textPrimary,
              fontSize: 14.sp(context),
            ),
            items: [
              for (final item in items)
                DropdownMenuItem<T>(
                  value: item,
                  enabled: !disabledItems.contains(item),
                  child: Text(
                    disabledItems.contains(item)
                        ? '${itemLabel(item)} ($disabledHint)'
                        : itemLabel(item),
                    style: disabledItems.contains(item)
                        ? TextStyle(color: cosmic.textMuted)
                        : null,
                  ),
                ),
            ],
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// A text field that debounces input into [onSearch] and shows the matching
/// results in a list below it — tap one to fire [onSelected]. Used for
/// Main Report's "Search Casepaper" field, which looks up existing Case
/// Papers by name as the user types.
class AppSearchDropdownField<T> extends StatefulWidget {
  const AppSearchDropdownField({
    super.key,
    required this.label,
    required this.hint,
    required this.itemLabel,
    required this.onSearch,
    required this.onSelected,
    this.selectedLabel,
    this.required = false,
    this.errorText,
  });

  final String label;
  final String hint;
  final String Function(T) itemLabel;
  final Future<List<T>> Function(String query) onSearch;
  final ValueChanged<T> onSelected;
  final String? selectedLabel;
  final bool required;
  final String? errorText;

  @override
  State<AppSearchDropdownField<T>> createState() =>
      _AppSearchDropdownFieldState<T>();
}

class _AppSearchDropdownFieldState<T> extends State<AppSearchDropdownField<T>> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.selectedLabel ?? '',
  );
  final FocusNode _focusNode = FocusNode();
  Timer? _debounce;
  List<T> _results = [];
  bool _loading = false;

  @override
  void didUpdateWidget(covariant AppSearchDropdownField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedLabel != oldWidget.selectedLabel &&
        !_focusNode.hasFocus) {
      _controller.text = widget.selectedLabel ?? '';
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _debounce?.cancel();
    final query = text.trim();
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _loading = true);
      final results = await widget.onSearch(query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _loading = false;
      });
    });
  }

  void _select(T item) {
    widget.onSelected(item);
    _controller.text = widget.itemLabel(item);
    setState(() => _results = []);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(widget.label, required: widget.required),
          TextFormField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onChanged,
            cursorColor: AppColors.primary,
            style: TextStyle(color: Colors.black, fontSize: 14.sp(context)),
            decoration:
                appFieldDecoration(
                  context,
                  hint: widget.hint,
                  errorText: widget.errorText,
                ).copyWith(
                  suffixIcon: _loading
                      ? Padding(
                          padding: EdgeInsets.all(14.sp(context)),
                          child: const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : Icon(
                          Icons.search,
                          size: 18.sp(context),
                          color: cosmic.textMuted,
                        ),
                ),
          ),
          if (_results.isNotEmpty)
            Container(
              margin: EdgeInsets.only(top: 6.sp(context)),
              constraints: BoxConstraints(maxHeight: 220.sp(context)),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: cosmic.isLight
                    ? const Color(0xFFF3EAFB)
                    : AppColors.cardTop,
                border: Border.all(color: cosmic.cardStroke),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(vertical: 4.sp(context)),
                itemCount: _results.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: cosmic.cardStroke),
                itemBuilder: (context, i) {
                  final item = _results[i];
                  return ListTile(
                    dense: true,
                    title: Text(
                      widget.itemLabel(item),
                      style: TextStyle(
                        color: cosmic.textPrimary,
                        fontSize: 13.5.sp(context),
                      ),
                    ),
                    onTap: () => _select(item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// A multiselect that stays collapsed like a normal dropdown — tap it to
/// reveal the option list (with its own search box, since the Remedies
/// lists run 26+ long Marathi sentences) in a bottom sheet, instead of
/// [AppMultiSelectField]'s always-expanded chip grid taking up page space.
class AppDropdownMultiSelectField<T> extends StatelessWidget {
  const AppDropdownMultiSelectField({
    super.key,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.selected,
    required this.onChanged,
    this.hint = 'Select…',
    this.required = false,
  });

  final String label;
  final List<T> items;
  final String Function(T) itemLabel;
  final List<T> selected;
  final ValueChanged<List<T>> onChanged;
  final String hint;
  final bool required;

  void _toggle(T item) {
    final next = List<T>.of(selected);
    if (!next.remove(item)) next.add(item);
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _open(context),
            child: InputDecorator(
              decoration: appFieldDecoration(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp(context),
                        color: cosmic.textMuted,
                      ),
                    ),
                  ),
                  Icon(Icons.keyboard_arrow_down, color: cosmic.textMuted),
                ],
              ),
            ),
          ),
          if (selected.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: 8.sp(context)),
              child: Wrap(
                spacing: 8.sp(context),
                runSpacing: 8.sp(context),
                children: [
                  for (final item in selected)
                    _MultiSelectChip(
                      label: itemLabel(item),
                      selected: true,
                      removable: true,
                      onTap: () => _toggle(item),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DropdownMultiSelectSheet<T>(
        label: label,
        items: items,
        itemLabel: itemLabel,
        selected: selected,
        onChanged: onChanged,
      ),
    );
  }
}

class _DropdownMultiSelectSheet<T> extends StatefulWidget {
  const _DropdownMultiSelectSheet({
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<T> items;
  final String Function(T) itemLabel;
  final List<T> selected;
  final ValueChanged<List<T>> onChanged;

  @override
  State<_DropdownMultiSelectSheet<T>> createState() =>
      _DropdownMultiSelectSheetState<T>();
}

class _DropdownMultiSelectSheetState<T>
    extends State<_DropdownMultiSelectSheet<T>> {
  late final List<T> _selected = List<T>.of(widget.selected);
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle(T item) {
    setState(() {
      if (!_selected.remove(item)) _selected.add(item);
    });
    widget.onChanged(List<T>.of(_selected));
  }

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final query = _query.trim().toLowerCase();
    final filtered = query.isEmpty
        ? widget.items
        : widget.items
              .where((i) => widget.itemLabel(i).toLowerCase().contains(query))
              .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16.sp(context),
        8.sp(context),
        16.sp(context),
        20.sp(context),
      ),
      child: GlassCard(
        blur: 22,
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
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
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 16.sp(context),
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
              SizedBox(height: 6.sp(context)),
              TextFormField(
                controller: _controller,
                onChanged: (v) => setState(() => _query = v),
                cursorColor: AppColors.primary,
                style: TextStyle(color: Colors.black, fontSize: 14.sp(context)),
                decoration: appFieldDecoration(context, hint: 'Search…')
                    .copyWith(
                      suffixIcon: Icon(
                        Icons.search,
                        size: 18.sp(context),
                        color: cosmic.textMuted,
                      ),
                    ),
              ),
              SizedBox(height: 8.sp(context)),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No matches',
                          style: TextStyle(
                            color: cosmic.textMuted,
                            fontSize: 12.5.sp(context),
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: cosmic.cardStroke),
                        itemBuilder: (context, i) {
                          final item = filtered[i];
                          final isSelected = _selected.contains(item);
                          return InkWell(
                            onTap: () => _toggle(item),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: 10.sp(context),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                    size: 18.sp(context),
                                    color: isSelected
                                        ? AppColors.primary
                                        : cosmic.textMuted,
                                  ),
                                  SizedBox(width: 10.sp(context)),
                                  Expanded(
                                    child: Text(
                                      widget.itemLabel(item),
                                      style: TextStyle(
                                        fontSize: 13.sp(context),
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A chip-based multiselect field — tap a chip to toggle it in/out of
/// [selected]. Used for Favourable/Non-Favourable Numbers, Dates, Colors and
/// Alphabets, which (unlike Gender/Language) can hold more than one value.
class AppMultiSelectField<T> extends StatelessWidget {
  const AppMultiSelectField({
    super.key,
    required this.label,
    required this.items,
    required this.itemLabel,
    required this.selected,
    required this.onChanged,
    this.required = false,
  });

  final String label;
  final List<T> items;
  final String Function(T) itemLabel;
  final List<T> selected;
  final ValueChanged<List<T>> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(10.sp(context)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withValues(
                alpha: cosmic.isLight ? 0.55 : 0.06,
              ),
              border: Border.all(color: cosmic.cardStroke),
            ),
            child: Wrap(
              spacing: 8.sp(context),
              runSpacing: 8.sp(context),
              children: [
                for (final item in items)
                  _MultiSelectChip(
                    label: itemLabel(item),
                    selected: selected.contains(item),
                    onTap: () {
                      final next = List<T>.of(selected);
                      if (!next.remove(item)) next.add(item);
                      onChanged(next);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MultiSelectChip extends StatelessWidget {
  const _MultiSelectChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.removable = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool removable;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.symmetric(
          horizontal: 14.sp(context),
          vertical: 8.sp(context),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: selected ? AppColors.primaryGradient : null,
          color: selected
              ? null
              : Colors.white.withValues(alpha: cosmic.isLight ? 0.5 : 0.05),
          border: Border.all(
            color: selected ? Colors.transparent : cosmic.cardStroke,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.sp(context),
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : cosmic.textMuted,
                ),
              ),
            ),
            if (removable) ...[
              SizedBox(width: 6.sp(context)),
              Icon(
                Icons.close,
                size: 14.sp(context),
                color: selected ? Colors.white : cosmic.textMuted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class AppToggleRow extends StatelessWidget {
  const AppToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.activeSubtitle,
    this.inactiveSubtitle,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool required;
  final String? activeSubtitle;
  final String? inactiveSubtitle;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final subtitle = value ? activeSubtitle : inactiveSubtitle;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.sp(context)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(label, required: required),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.sp(context),
                      color: cosmic.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class FormErrorText extends StatelessWidget {
  const FormErrorText(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.error_outline,
          color: const Color(0xFFE0567B),
          size: 18.sp(context),
        ),
        SizedBox(width: 8.sp(context)),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              color: const Color(0xFFE0567B),
              fontSize: 12.5.sp(context),
            ),
          ),
        ),
      ],
    );
  }
}

/// A [CollapsibleSection] of repeatable single-line inputs — "Mobile No. 1",
/// "Challenges 1", … — with a green add button on the last row and a red remove
/// button on every row once there is more than one.
class RepeatableSection extends StatelessWidget {
  const RepeatableSection({
    super.key,
    required this.title,
    required this.labelPrefix,
    required this.values,
    required this.onChanged,
    required this.onAdd,
    required this.onRemove,
    this.helperText,
    this.keyboardType,
    this.inputFormatters,
    this.required = false,
    this.showNameNumber = false,
    this.maxItems,
  });

  final String title;
  final String labelPrefix;
  final List<String> values;
  final void Function(int index, String value) onChanged;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;
  final String? helperText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool required;

  /// Shows each row's Chaldean name number (same calculation as the Name /
  /// Business Name calculators) next to its label, computed live from that
  /// row's current value.
  final bool showNameNumber;

  /// Hides the add button once [values] reaches this length — `null` (the
  /// default) allows unlimited rows.
  final int? maxItems;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return CollapsibleSection(
      title: title,
      required: required,
      children: [
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 14.sp(context)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(
                  '$labelPrefix ${i + 1}',
                  trailing: !showNameNumber
                      ? null
                      : switch (_nameNumberFor(values[i])) {
                          null => null,
                          final n => _NameNumberBadge(number: n),
                        },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: ValueKey('$labelPrefix-$i-${values.length}'),
                        initialValue: values[i],
                        keyboardType: keyboardType,
                        inputFormatters: inputFormatters,
                        cursorColor: AppColors.primary,
                        style: TextStyle(
                          color: cosmic.textPrimary,
                          fontSize: 14.sp(context),
                        ),
                        decoration: appFieldDecoration(context),
                        onChanged: (v) => onChanged(i, v),
                      ),
                    ),
                    if (values.length > 1)
                      IconButton(
                        onPressed: () => onRemove(i),
                        icon: Icon(
                          Icons.remove_circle_outline,
                          color: const Color(0xFFE0567B),
                          size: 20.sp(context),
                        ),
                      ),
                    if (i == values.length - 1 &&
                        (maxItems == null || values.length < maxItems!))
                      IconButton(
                        onPressed: onAdd,
                        icon: Icon(
                          Icons.add_circle,
                          color: const Color(0xFF3CCB7F),
                          size: 22.sp(context),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (helperText != null)
          Padding(
            padding: EdgeInsets.only(bottom: 8.sp(context)),
            child: Text(
              helperText!,
              style: TextStyle(
                color: const Color(0xFFE0567B),
                fontSize: 11.5.sp(context),
              ),
            ),
          ),
      ],
    );
  }
}

/// A collapsible glass card with a purple section title, used to group form
/// fields ("Basic Information", "Contact Details", …).
class CollapsibleSection extends StatefulWidget {
  const CollapsibleSection({
    super.key,
    required this.title,
    required this.children,
    this.initiallyOpen = true,
    this.required = false,
  });

  final String title;
  final List<Widget> children;
  final bool initiallyOpen;

  /// Shows a red " *" after [title], matching [FieldLabel]'s required marker.
  final bool required;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      padding: EdgeInsets.fromLTRB(
        18.sp(context),
        14.sp(context),
        18.sp(context),
        6.sp(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: EdgeInsets.only(bottom: 6.sp(context)),
              child: Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: widget.title,
                        style: TextStyle(
                          fontSize: 16.sp(context),
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                        children: widget.required
                            ? const [
                                TextSpan(
                                  text: ' *',
                                  style: TextStyle(color: Color(0xFFE0567B)),
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_up,
                      color: cosmic.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 6.sp(context)),
                ...widget.children,
              ],
            ),
            crossFadeState: _open
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
            sizeCurve: Curves.easeInOut,
          ),
        ],
      ),
    );
  }
}

/// The M / B / D numerology grid shown under a Date-of-Birth field. Values are
/// the (Mulank, Bhagyank, Destiny) reductions, or `null` until a DOB is picked.
class NumerologyGrid extends StatelessWidget {
  const NumerologyGrid({super.key, required this.values});
  final (int, int, int)? values;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final cells = <(String, String)>[
      ('M', values == null ? '—' : '${values!.$1}'),
      ('B', values == null ? '—' : '${values!.$2}'),
      ('D', values == null ? '—' : '${values!.$3}'),
    ];

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cosmic.cardStroke),
      ),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.sp(context)),
                decoration: BoxDecoration(
                  border: Border(
                    right: i < cells.length - 1
                        ? BorderSide(color: cosmic.cardStroke)
                        : BorderSide.none,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      cells[i].$1,
                      style: TextStyle(
                        fontSize: 11.sp(context),
                        fontWeight: FontWeight.w700,
                        color: cosmic.textMuted,
                      ),
                    ),
                    SizedBox(height: 4.sp(context)),
                    Text(
                      cells[i].$2,
                      style: TextStyle(
                        fontSize: 20.sp(context),
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A "Templates" [CollapsibleSection] with a Front Cover Layout gallery and a
/// Border Layout gallery.
class TemplatesSection extends StatelessWidget {
  const TemplatesSection({
    super.key,
    required this.frontCoverUrls,
    required this.frontCoverSelected,
    required this.onFrontCoverSelected,
    required this.borderUrls,
    required this.borderSelected,
    required this.onBorderSelected,
  });

  final List<String> frontCoverUrls;
  final int frontCoverSelected;
  final ValueChanged<int> onFrontCoverSelected;
  final List<String> borderUrls;
  final int borderSelected;
  final ValueChanged<int> onBorderSelected;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Templates',
      children: [
        const FieldLabel('Front Cover Layout'),
        SizedBox(height: 4.sp(context)),
        TemplateGallery(
          imageUrls: frontCoverUrls,
          selected: frontCoverSelected,
          onSelected: onFrontCoverSelected,
          aspectRatio: 3 / 4,
        ),
        SizedBox(height: 18.sp(context)),
        const FieldLabel('Border Layout'),
        SizedBox(height: 4.sp(context)),
        TemplateGallery(
          imageUrls: borderUrls,
          selected: borderSelected,
          onSelected: onBorderSelected,
          aspectRatio: 2 / 3,
        ),
        SizedBox(height: 8.sp(context)),
      ],
    );
  }
}

/// A horizontally scrolling gallery of selectable template thumbnails, each
/// showing its real artwork fetched from [imageUrls].
class TemplateGallery extends StatelessWidget {
  const TemplateGallery({
    super.key,
    required this.imageUrls,
    required this.selected,
    required this.onSelected,
    required this.aspectRatio,
  });

  final List<String> imageUrls;
  final int selected;
  final ValueChanged<int> onSelected;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final height = 150.0.sp(context);
    final width = height * aspectRatio;
    final cosmic = CosmicTheme.of(context);

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: 4.sp(context)),
        itemCount: imageUrls.length,
        separatorBuilder: (context, index) => SizedBox(width: 12.sp(context)),
        itemBuilder: (context, i) {
          final isSelected = i == selected;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: width,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppColors.primary : cosmic.cardStroke,
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrls[i],
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) =>
                        progress == null
                        ? child
                        : Center(
                            child: SizedBox(
                              width: 20.sp(context),
                              height: 20.sp(context),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: cosmic.cardStroke.withValues(alpha: 0.3),
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: cosmic.textMuted,
                        size: 22.sp(context),
                      ),
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      right: 6.sp(context),
                      bottom: 6.sp(context),
                      child: CircleAvatar(
                        radius: 11.sp(context),
                        backgroundColor: AppColors.primary,
                        child: Icon(
                          Icons.check,
                          size: 14.sp(context),
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
