import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/analysis_prediction.dart';
import 'package:ankshastri/data/models/mobile_numerology.dart';
import 'package:ankshastri/data/repositories/analysis_repository.dart';
import 'package:ankshastri/viewmodels/mobile_number_calculator_view_model.dart';

class _FakeAnalysisRepository implements AnalysisRepository {
  int? capturedScore;
  String? capturedType;

  @override
  Future<AnalysisPrediction> predict({
    required int score,
    required String type,
  }) async {
    capturedScore = score;
    capturedType = type;
    return AnalysisPrediction(
      docId: score,
      type: type,
      value: '$score',
      text: '<p>Insight</p>',
    );
  }
}

void main() {
  group('calculateMobileNumber', () {
    test('sums digits without reducing', () {
      final result = calculateMobileNumber('9876543210');
      expect(result.total, 45);
      expect(result.digits, [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]);
    });
  });

  group('MobileNumberCalculatorViewModel', () {
    test('requires exactly 10 digits before calculating', () async {
      final repo = _FakeAnalysisRepository();
      final vm = MobileNumberCalculatorViewModel(repository: repo);

      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.prediction, isNull);

      vm.setMobileNumber('12345');
      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, contains('10 digit'));

      vm.setMobileNumber('9876543210');
      await vm.calculate();
      expect(vm.hasError, isFalse);
      expect(vm.score, 45);
      expect(repo.capturedScore, 45);
      expect(repo.capturedType, 'mobile');
      expect(vm.prediction, isNotNull);
    });

    test('editing the number after a result clears it', () async {
      final vm = MobileNumberCalculatorViewModel(
          repository: _FakeAnalysisRepository());
      vm.setMobileNumber('9876543210');
      await vm.calculate();
      expect(vm.prediction, isNotNull);

      vm.setMobileNumber('9876543211');
      expect(vm.prediction, isNull);
      expect(vm.score, isNull);
    });
  });
}
