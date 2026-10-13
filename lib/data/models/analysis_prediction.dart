/// Valid range for a score sent to `/analysis/predict` as `doc_id` — scores
/// outside this range have no prediction on the server.
const int analysisMaxScore = 108;

/// Response of `POST /analysis/predict` — the numerology insight for a
/// previously-computed score (`doc_id`).
class AnalysisPrediction {
  const AnalysisPrediction({
    required this.docId,
    required this.type,
    required this.value,
    required this.text,
  });

  final int docId;
  final String type;

  /// The numerology number the server resolved for this score.
  final String value;

  /// HTML-formatted insight copy, rendered as-is (matches the web client's
  /// `dangerouslySetInnerHTML`).
  final String text;

  static AnalysisPrediction? fromApiJson(Map<String, dynamic> json) {
    final rawDocId = json['doc_id'];
    final docId = rawDocId is int ? rawDocId : int.tryParse('$rawDocId');
    if (docId == null) return null;
    return AnalysisPrediction(
      docId: docId,
      type: json['type'] as String? ?? '',
      value: '${json['value'] ?? ''}',
      text: json['text'] as String? ?? '',
    );
  }
}
