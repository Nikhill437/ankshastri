import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/analysis_prediction.dart';

/// Data-source contract for the Analysis / Calculator feature (Dashboard ›
/// Name / Business Name / Mobile Number).
abstract class AnalysisRepository {
  /// Looks up the numerology insight for a previously-computed [score]
  /// ("doc_id" on the wire). [type] is one of `name`, `businessName`,
  /// `mobile`.
  Future<AnalysisPrediction> predict({required int score, required String type});
}

/// Static fallback so the calculators still show *something* before
/// [Locator.init] wires up the real API. No insight copy is available
/// locally, so `text` is empty.
class InMemoryAnalysisRepository implements AnalysisRepository {
  @override
  Future<AnalysisPrediction> predict({
    required int score,
    required String type,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return AnalysisPrediction(docId: score, type: type, value: '$score', text: '');
  }
}

/// Talks to `/analysis/predict` with Dio.
class ApiAnalysisRepository implements AnalysisRepository {
  ApiAnalysisRepository({required this.dio});

  final Dio dio;

  @override
  Future<AnalysisPrediction> predict({
    required int score,
    required String type,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.analysisPredict,
        data: {'doc_id': score, 'type': type},
      );
      final body = response.data ?? const {};
      if (body['success'] != true) {
        throw Exception(
          body['message'] as String? ??
              'Prediction not found for the given input.',
        );
      }
      final data = body['data'] as Map<String, dynamic>?;
      final prediction =
          data == null ? null : AnalysisPrediction.fromApiJson(data);
      if (prediction == null) {
        throw Exception('Prediction not found for the given input.');
      }
      return prediction;
    } on DioException catch (e) {
      throw Exception(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The server took too long to respond. Try again.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your connection.';
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final serverMsg = (e.response?.data is Map)
            ? (e.response!.data['message'] as String?)
            : null;
        return serverMsg ?? 'Could not get a prediction (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
