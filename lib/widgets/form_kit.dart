import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';
import 'glass_card.dart';

/// Shared building blocks for the app's data-entry forms (User Registration,
/// Case Paper, …). Every field renders a label above a boxed input in the
/// premium purple style and adapts to the ambient [CosmicTheme].

InputDecoration appFieldDecoration(BuildContext context, {String? hint}) {
  final cosmic = CosmicTheme.of(context);
  return InputDecoration(
    isDense: true,
    filled: true,
    hintText: hint,
    fillColor: Colors.white.withValues(alpha: cosmic.isLight ? 0.55 : 0.06),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    hintStyle: TextStyle(color: cosmic.textMuted, fontSize: 13),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: cosmic.cardStroke),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.primary.withValues(alpha: 0.7)),
    ),
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});
  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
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
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final bool required;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? hint;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          TextFormField(
            initialValue: initialValue,
            onChanged: onChanged,
            keyboardType: keyboardType,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            cursorColor: AppColors.primary,
            style: TextStyle(color: Colors.black, fontSize: 14),
            decoration: appFieldDecoration(context, hint: hint),
          ),
        ],
      ),
    );
  }
}

class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.hint = 'Select date',
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    final text = value == null
        ? hint
        : '${value!.day.toString().padLeft(2, '0')}/'
              '${value!.month.toString().padLeft(2, '0')}/${value!.year}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: value ?? DateTime(now.year - 20),
                firstDate: DateTime(1930),
                lastDate: now,
                builder: (context, child) => Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.light(
                      primary: AppColors.primary,
                    ),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) onChanged(picked);
            },
            child: InputDecorator(
              decoration: appFieldDecoration(context),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 14,
                        color: value == null
                            ? cosmic.textMuted
                            : cosmic.textPrimary,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: cosmic.textMuted,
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
  });

  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, required: required),
          DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            decoration: appFieldDecoration(context),
            hint: Text(
              hint,
              style: TextStyle(color: cosmic.textMuted, fontSize: 14),
            ),
            dropdownColor: cosmic.isLight
                ? const Color(0xFFF3EAFB)
                : AppColors.cardTop,
            icon: Icon(Icons.keyboard_arrow_down, color: cosmic.textMuted),
            style: TextStyle(color: cosmic.textPrimary, fontSize: 14),
            items: [
              for (final item in items)
                DropdownMenuItem<T>(value: item, child: Text(itemLabel(item))),
            ],
            onChanged: onChanged,
          ),
        ],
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
      padding: const EdgeInsets.only(bottom: 12),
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
                    style: TextStyle(fontSize: 11, color: cosmic.textMuted),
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
        const Icon(Icons.error_outline, color: Color(0xFFE0567B), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Color(0xFFE0567B), fontSize: 12.5),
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

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return CollapsibleSection(
      title: title,
      children: [
        for (var i = 0; i < values.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel('$labelPrefix ${i + 1}'),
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
                          fontSize: 14,
                        ),
                        decoration: appFieldDecoration(context),
                        onChanged: (v) => onChanged(i, v),
                      ),
                    ),
                    if (values.length > 1)
                      IconButton(
                        onPressed: () => onRemove(i),
                        icon: const Icon(
                          Icons.remove_circle_outline,
                          color: Color(0xFFE0567B),
                          size: 20,
                        ),
                      ),
                    if (i == values.length - 1)
                      IconButton(
                        onPressed: onAdd,
                        icon: const Icon(
                          Icons.add_circle,
                          color: Color(0xFF3CCB7F),
                          size: 22,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        if (helperText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              helperText!,
              style: const TextStyle(color: Color(0xFFE0567B), fontSize: 11.5),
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
  });

  final String title;
  final List<Widget> children;
  final bool initiallyOpen;

  @override
  State<CollapsibleSection> createState() => _CollapsibleSectionState();
}

class _CollapsibleSectionState extends State<CollapsibleSection> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final cosmic = CosmicTheme.of(context);
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = !_open),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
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
              children: [const SizedBox(height: 6), ...widget.children],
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
                padding: const EdgeInsets.symmetric(vertical: 12),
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
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: cosmic.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cells[i].$2,
                      style: const TextStyle(
                        fontSize: 20,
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
    required this.frontCoverCount,
    required this.frontCoverSelected,
    required this.onFrontCoverSelected,
    required this.borderCount,
    required this.borderSelected,
    required this.onBorderSelected,
  });

  final int frontCoverCount;
  final int frontCoverSelected;
  final ValueChanged<int> onFrontCoverSelected;
  final int borderCount;
  final int borderSelected;
  final ValueChanged<int> onBorderSelected;

  @override
  Widget build(BuildContext context) {
    return CollapsibleSection(
      title: 'Templates',
      children: [
        const FieldLabel('Front Cover Layout'),
        const SizedBox(height: 4),
        TemplateGallery(
          count: frontCoverCount,
          selected: frontCoverSelected,
          onSelected: onFrontCoverSelected,
          aspectRatio: 3 / 4,
        ),
        const SizedBox(height: 18),
        const FieldLabel('Border Layout'),
        const SizedBox(height: 4),
        TemplateGallery(
          count: borderCount,
          selected: borderSelected,
          onSelected: onBorderSelected,
          aspectRatio: 2 / 3,
          bordered: true,
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// A horizontally scrolling gallery of selectable template thumbnails. Real
/// artwork isn't bundled yet, so each option is a numbered gradient card.
class TemplateGallery extends StatelessWidget {
  const TemplateGallery({
    super.key,
    required this.count,
    required this.selected,
    required this.onSelected,
    required this.aspectRatio,
    this.bordered = false,
  });

  final int count;
  final int selected;
  final ValueChanged<int> onSelected;
  final double aspectRatio;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    const height = 150.0;
    final width = height * aspectRatio;

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: count,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final isSelected = i == selected;
          return GestureDetector(
            onTap: () => onSelected(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: width,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _swatch(i),
                ),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : CosmicTheme.of(context).cardStroke,
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: Stack(
                children: [
                  if (bordered)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  Positioned(
                    left: 8,
                    top: 6,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Positioned(
                      right: 6,
                      bottom: 6,
                      child: CircleAvatar(
                        radius: 11,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.check, size: 14, color: Colors.white),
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

  List<Color> _swatch(int i) {
    const palette = [
      [Color(0xFF3A2E63), Color(0xFF6D5BA8)],
      [Color(0xFF1F7A6B), Color(0xFFE7C983)],
      [Color(0xFF4A1E3F), Color(0xFFC24D8A)],
      [Color(0xFF5B2A9B), Color(0xFFB98CFF)],
      [Color(0xFF2C3E70), Color(0xFF7FA6E6)],
      [Color(0xFF6A1FB0), Color(0xFFF2C744)],
    ];
    return palette[i % palette.length];
  }
}
