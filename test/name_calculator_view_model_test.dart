import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/analysis_prediction.dart';
import 'package:ankshastri/data/models/name_numerology.dart';
import 'package:ankshastri/data/repositories/analysis_repository.dart';
import 'package:ankshastri/viewmodels/name_calculator_view_model.dart';

class _FakeAnalysisRepository implements AnalysisRepository {
  int? capturedScore;
  String? capturedType;
  Object? error;

  @override
  Future<AnalysisPrediction> predict({
    required int score,
    required String type,
  }) async {
    capturedScore = score;
    capturedType = type;
    if (error != null) throw error!;
    return AnalysisPrediction(
      docId: score,
      type: type,
      value: '$score',
      text: '<p>Insight for $score</p>',
    );
  }
}

void main() {
  group('calculateChaldeanName', () {
    test('sums letter values without reducing', () {
      // K=2, I=1, R=2, A=1, N=5 -> total 11
      final result = calculateChaldeanName('Kiran');
      expect(result.total, 11);
      expect(result.letters.map((l) => l.$1).join(), 'KIRAN');
    });

    test('ignores spaces and non-letter characters', () {
      final withSpace = calculateChaldeanName('A B');
      final withoutSpace = calculateChaldeanName('AB');
      expect(withSpace.total, withoutSpace.total);
      expect(withSpace.letters.length, 2);
    });
  });

  group('NameCalculatorViewModel', () {
    test('requires a non-empty, letters-only name before calculating',
        () async {
      final repo = _FakeAnalysisRepository();
      final vm = NameCalculatorViewModel(repository: repo);

      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.prediction, isNull);

      vm.setName('Asha2');
      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.errorMessage, contains('alphabets'));

      // A=1, S=3, H=5, A=1 -> score 10
      vm.setName('Asha');
      await vm.calculate();
      expect(vm.hasError, isFalse);
      expect(vm.score, 10);
      expect(repo.capturedScore, 10);
      expect(repo.capturedType, 'name');
      expect(vm.prediction, isNotNull);
      expect(vm.prediction!.text, contains('10'));
    });

    test('surfaces the repository error', () async {
      final repo = _FakeAnalysisRepository()..error = Exception('No match');
      final vm = NameCalculatorViewModel(repository: repo);
      vm.setName('Asha');

      await vm.calculate();
      expect(vm.hasError, isTrue);
      expect(vm.prediction, isNull);
    });

    test('editing the name after a result clears it', () async {
      final vm = NameCalculatorViewModel(repository: _FakeAnalysisRepository());
      vm.setName('Asha');
      await vm.calculate();
      expect(vm.prediction, isNotNull);

      vm.setName('Ashb');
      expect(vm.prediction, isNull);
      expect(vm.score, isNull);
    });
  });
}
