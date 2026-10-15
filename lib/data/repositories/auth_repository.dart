import 'package:dio/dio.dart';

import '../../core/device/device_id.dart';
import '../../core/network/api_config.dart';
import '../../core/storage/token_storage.dart';
import '../models/auth_session.dart';

/// A user-facing failure that the ViewModel can surface directly.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Data-source contract for authentication.
abstract class AuthRepository {
  Future<AuthSession> login({required String email, required String password});

  Future<void> logout();

  bool get isAuthenticated;

  /// The signed-in user rebuilt from the stored login response, or `null`.
  AuthUser? get currentUser;
}

/// Talks to `/auth/verifyUser` with Dio, then stores the complete response and
/// the extracted JWT via [TokenStorage].
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository({required this.dio, required this.tokenStorage});

  final Dio dio;
  final TokenStorage tokenStorage;

  @override
  bool get isAuthenticated => tokenStorage.isAuthenticated;

  @override
  AuthUser? get currentUser {
    final user = tokenStorage.readSession()?['user'];
    if (user is Map) {
      return AuthUser.fromJson(user.cast<String, dynamic>());
    }
    return null;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final deviceId = await currentDeviceId();
      final response = await dio.post<Map<String, dynamic>>(
        ApiConfig.verifyUser,
        data: {
          'validemail': email,
          'validPass': password,
          'device_id': deviceId,
        },
        options: Options(extra: {ApiConfig.skipAuthFlag: true}),
      );

      final body = response.data ?? const {};
      final session = AuthSession.fromJson(body);

      if (!session.status || session.accessToken.isEmpty) {
        throw AuthException(
          session.message.isEmpty ? 'Invalid credentials.' : session.message,
        );
      }

      // Persist the complete response + the extracted JWT.
      await tokenStorage.saveSession(
        response: body,
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
      );

      return session;
    } on DioException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  @override
  Future<void> logout() => tokenStorage.clear();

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
        if (code == 401 || code == 403) {
          return serverMsg ?? 'Incorrect email or password.';
        }
        return serverMsg ?? 'Login failed (error $code).';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
