import '../core/base_view_model.dart';
import '../data/models/analysis_prediction.dart';
import '../data/models/name_numerology.dart';
import '../data/repositories/analysis_repository.dart';

/// ViewModel for the Business Name Calculator (Dashboard › Calculator ›
/// Business Name). Computes the raw Chaldean letter sum locally, then looks
/// up its numerology insight from `/analysis/predict`.
///
/// Unlike the personal Name calculator, business names are free text (they
/// commonly include numbers, "&", "-", ...): [calculateChaldeanName] already
/// ignores any character that isn't a letter, so only a letter is required
/// somewhere in the input.
class BusinessNameCalculatorViewModel extends BaseViewModel {
  BusinessNameCalculatorViewModel({required this.repository});

  final AnalysisRepository repository;

  String name = '';

  int? _score;
  int? get score => _score;

  AnalysisPrediction? _prediction;
  AnalysisPrediction? get prediction => _prediction;

  static final RegExp _hasLetter = RegExp(r'[A-Za-z]');

  void setName(String v) {
    name = v;
    if (_prediction != null || _score != null) {
      _prediction = null;
      _score = null;
    }
    if (hasError) setIdle();
    notifyListeners();
  }

  String? get validationError {
    if (name.trim().isEmpty) return 'Business name is required.';
    if (!_hasLetter.hasMatch(name)) {
      return 'Business name needs at least one letter.';
    }
    return null;
  }

  Future<void> calculate() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return;
    }

    final score = calculateChaldeanName(name.trim()).total;
    if (score <= 0 || score > analysisMaxScore) {
      setError('Number Not Exists for the given input.');
      return;
    }
    _score = score;

    setBusy();
    try {
      _prediction =
          await repository.predict(score: score, type: 'businessName');
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }
}
