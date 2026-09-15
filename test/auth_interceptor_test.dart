import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ankshastri/core/network/api_config.dart';
import 'package:ankshastri/core/network/auth_interceptor.dart';
import 'package:ankshastri/core/storage/token_storage.dart';

/// Captures the outgoing request and returns a canned 200 JSON response.
class _CapturingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"ok":true}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(Dio, _CapturingAdapter, TokenStorage)> buildDio() async {
    final storage = await TokenStorage.create();
    final dio = Dio(BaseOptions(baseUrl: 'http://test.local'));
    final adapter = _CapturingAdapter();
    dio.httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(storage));
    return (dio, adapter, storage);
  }

  test('adds Authorization: Bearer <jwt> to every request', () async {
    final (dio, adapter, storage) = await buildDio();
    await storage.saveSession(
      response: const {'accessToken': 'jwt-abc'},
      accessToken: 'jwt-abc',
    );

    await dio.get<dynamic>('/anything');

    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer jwt-abc');
  });

  test('sends no Authorization header when signed out', () async {
    final (dio, adapter, _) = await buildDio();

    await dio.get<dynamic>('/anything');

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });

  test('skips the header when the skipAuth flag is set', () async {
    final (dio, adapter, storage) = await buildDio();
    await storage.saveSession(
      response: const {'accessToken': 'jwt-abc'},
      accessToken: 'jwt-abc',
    );

    await dio.post<dynamic>(
      '/auth/verifyUser',
      options: Options(extra: {ApiConfig.skipAuthFlag: true}),
    );

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });
}
