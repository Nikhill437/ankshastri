import '../core/base_view_model.dart';
import '../data/models/analysis_prediction.dart';
import '../data/models/mobile_numerology.dart';
import '../data/repositories/analysis_repository.dart';

/// ViewModel for the Mobile Number Calculator (Dashboard › Calculator ›
/// Mobile Number). Sums the entered number's digits locally, then looks up
/// its numerology insight from `/analysis/predict`.
class MobileNumberCalculatorViewModel extends BaseViewModel {
  MobileNumberCalculatorViewModel({required this.repository});

  final AnalysisRepository repository;

  String mobileNumber = '';

  int? _score;
  int? get score => _score;

  AnalysisPrediction? _prediction;
  AnalysisPrediction? get prediction => _prediction;

  static final RegExp _tenDigits = RegExp(r'^\d{10}$');

  void setMobileNumber(String v) {
    mobileNumber = v;
    if (_prediction != null || _score != null) {
      _prediction = null;
      _score = null;
    }
    if (hasError) setIdle();
    notifyListeners();
  }

  String? get validationError {
    if (mobileNumber.trim().isEmpty) return 'Mobile number is required.';
    if (!_tenDigits.hasMatch(mobileNumber.trim())) {
      return 'Enter a valid 10 digit mobile number.';
    }
    return null;
  }

  Future<void> calculate() async {
    final error = validationError;
    if (error != null) {
      setError(error);
      return;
    }

    final score = calculateMobileNumber(mobileNumber.trim()).total;
    if (score <= 0 || score > analysisMaxScore) {
      setError('Number Not Exists for the given input.');
      return;
    }
    _score = score;

    setBusy();
    try {
      _prediction = await repository.predict(score: score, type: 'mobile');
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }
}
