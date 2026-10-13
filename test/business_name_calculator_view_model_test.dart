import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/analysis_prediction.dart';
import 'package:ankshastri/data/repositories/analysis_repository.dart';
import 'package:ankshastri/viewmodels/business_name_calculator_view_model.dart';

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
  group('BusinessNameCalculatorViewModel', () {
    test('requires a non-empty name with at least one letter', () async {
      final repo = _FakeAnalysisRepository();
      final vm = BusinessNameCalculatorViewModel(repository: repo);

      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.prediction, isNull);

      vm.setName('123');
      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, contains('letter'));

      // Only the letters contribute: E,L,E,V,E,N -> 5+3+5+6+5+5 = 29.
      vm.setName('7-Eleven');
      await vm.calculate();
      expect(vm.hasError, isFalse);
      expect(vm.score, 29);
      expect(repo.capturedScore, 29);
      expect(repo.capturedType, 'businessName');
      expect(vm.prediction, isNotNull);
    });

    test('editing the name after a result clears it', () async {
      final vm = BusinessNameCalculatorViewModel(
          repository: _FakeAnalysisRepository());
      vm.setName('Acme Co');
      await vm.calculate();
      expect(vm.prediction, isNotNull);

      vm.setName('Acme Corp');
      expect(vm.prediction, isNull);
      expect(vm.score, isNull);
    });
  });
}
