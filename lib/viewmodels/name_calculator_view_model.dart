import '../core/base_view_model.dart';
import '../data/models/analysis_prediction.dart';
import '../data/models/name_numerology.dart';
import '../data/repositories/analysis_repository.dart';

/// ViewModel for the Name Calculator (Dashboard › Calculator › Name).
/// Computes the raw Chaldean letter sum locally, then looks up its
/// numerology insight from `/analysis/predict`.
class NameCalculatorViewModel extends BaseViewModel {
  NameCalculatorViewModel({required this.repository});

  final AnalysisRepository repository;

  String name = '';

  int? _score;
  int? get score => _score;

  AnalysisPrediction? _prediction;
  AnalysisPrediction? get prediction => _prediction;

  static final RegExp _lettersOnly = RegExp(r'^[A-Za-z\s]+$');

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
    if (name.trim().isEmpty) return 'Name is required.';
    if (!_lettersOnly.hasMatch(name.trim())) {
      return 'Name must contain only alphabets.';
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
      _prediction = await repository.predict(score: score, type: 'name');
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }
}
