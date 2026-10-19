import 'dart:convert';

/// Parsing helpers shared by every report model's `fromApiJson` — the
/// `GET /reports/{type}/{id}` edit-fetch response uses the same encoding
/// across all four report types: dates as `dd-MM-yyyy`, list fields as a
/// JSON array *encoded as a string* (e.g. `"[\"a\",\"b\"]"`), gender/language
/// as short codes, and templates as `"cover_4"` / `"border_4"`.

/// Parses `dd-MM-yyyy` (what `report_date`/`birth_date` come back as).
DateTime? parseApiDate(dynamic raw) {
  if (raw is! String || raw.trim().isEmpty) return null;
  final parts = raw.split('-');
  if (parts.length != 3) return null;
  final day = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final year = int.tryParse(parts[2]);
  if (day == null || month == null || year == null) return null;
  return DateTime(year, month, day);
}

/// `challenges` / `business_name` / `mobile_no` come back as a JSON array
/// encoded as a string — except from `GET /reports/case-paper/{id}/summary`,
/// which encodes the same lists as a JSON *object* keyed by stringified
/// index (`'{"0":"a","1":"b"}'`) instead. Tolerates a plain comma-separated
/// string too, since that's what this app's own create payloads send.
List<String> parseApiStringList(dynamic raw) {
  if (raw == null) return const [];
  if (raw is List) {
    return raw.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  }
  if (raw is Map) {
    return raw.values.map((e) => '$e'.trim()).where((e) => e.isNotEmpty).toList();
  }
  if (raw is String) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return const [];
    if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is List) {
          return decoded
              .map((e) => '$e'.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
        if (decoded is Map) {
          return decoded.values
              .map((e) => '$e'.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } catch (_) {
        // Not valid JSON after all — fall through to comma-splitting.
      }
    }
    return trimmed
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
  return const [];
}

/// Like [parseApiStringList], but for a multiselect of numbers (Favourable /
/// Non-Favourable Numbers) — non-numeric entries are dropped rather than
/// left in as unparsed strings.
List<int> parseApiIntList(dynamic raw) =>
    parseApiStringList(raw).map(int.tryParse).whereType<int>().toList();

/// A plain text field, treating `null`/empty/whitespace-only as "unset".
String? parseApiString(dynamic raw) {
  if (raw is! String) return null;
  final trimmed = raw.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// `report_layout` / `report_layout_border` come back as the selected
/// template's filename — `"report_layout_4.jpg"` / `"report_layout_b_4.jpg"`
/// — a 1-based template number before the extension. The template gallery is
/// 0-based. Tolerates the older `"cover_4"`/`"border_4"` shape too.
int parseApiTemplateIndex(dynamic raw, {int fallback = 0}) {
  if (raw is! String) return fallback;
  final match = RegExp(r'(\d+)(?:\.\w+)?$').firstMatch(raw);
  if (match == null) return fallback;
  final n = int.tryParse(match.group(1)!);
  if (n == null || n < 1) return fallback;
  return n - 1;
}

// --- Formatting back for the update payload --------------------------------

/// `dd-MM-yyyy` — what the update endpoint expects (matches what the GET
/// response returns), unlike the create endpoint's `yyyy-MM-dd`.
String formatApiDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.year.toString().padLeft(4, '0')}';

/// 0-based gallery index back to the selected cover template's filename
/// (1-based), matching [coverTemplateUrls]' naming.
String formatApiCoverLayout(int index) => 'report_layout_${index + 1}.jpg';

/// 0-based gallery index back to the selected border template's filename
/// (1-based), matching [borderTemplateUrls]' naming.
String formatApiBorderLayout(int index) => 'report_layout_b_${index + 1}.jpg';
