import 'package:dio/dio.dart';

import '../../core/network/api_config.dart';
import '../models/app_user.dart';

/// Data-source contract for small reference lists ("lookups") used by forms.
abstract class LookupRepository {
  Future<List<UserRoleOption>> getUserRoles();
}

/// Static fallback so a dropdown has something to show before [Locator.init]
/// wires up the real API.
class InMemoryLookupRepository implements LookupRepository {
  @override
  Future<List<UserRoleOption>> getUserRoles() async => const [
        UserRoleOption(roleId: 1, roleName: 'Admin'),
        UserRoleOption(roleId: 11, roleName: 'Counsellor'),
      ];
}

/// Talks to `/lookups/userRole/list` with Dio.
class ApiLookupRepository implements LookupRepository {
  ApiLookupRepository({required this.dio});

  final Dio dio;

  @override
  Future<List<UserRoleOption>> getUserRoles() async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        ApiConfig.userRoleList,
      );
      final rows = (response.data?['data'] as List?) ?? const [];
      return rows
          .cast<Map<String, dynamic>>()
          .map(UserRoleOption.fromApiJson)
          .toList();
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
        return serverMsg ?? 'Could not load user roles (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
