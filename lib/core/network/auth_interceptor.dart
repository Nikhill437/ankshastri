import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_config.dart';

/// Adds `Authorization: Bearer <JWT>` to every request automatically, reading
/// the token from [TokenStorage]. Individual API methods never pass the token.
///
/// A request can opt out by setting `Options(extra: {ApiConfig.skipAuthFlag: true})`
/// (used by the login call itself).
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final skipAuth = options.extra[ApiConfig.skipAuthFlag] == true;
    final token = _tokenStorage.accessToken;

    if (!skipAuth && token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
