import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ankshastri/core/storage/token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('stores the full response and caches the access token', () async {
    final storage = await TokenStorage.create();
    expect(storage.isAuthenticated, isFalse);

    const response = {
      'status': true,
      'message': 'Login successful',
      'user': {'email': 'k@x.com', 'name': 'Kiran'},
      'accessToken': 'jwt-123',
      'refreshToken': 'refresh-456',
    };

    await storage.saveSession(
      response: response,
      accessToken: 'jwt-123',
      refreshToken: 'refresh-456',
    );

    expect(storage.isAuthenticated, isTrue);
    expect(storage.accessToken, 'jwt-123');
    expect(storage.refreshToken, 'refresh-456');
    expect(storage.readSession(), equals(response));
  });

  test('survives a fresh instance (persisted) and clears', () async {
    final first = await TokenStorage.create();
    await first.saveSession(
      response: const {'accessToken': 'jwt-123'},
      accessToken: 'jwt-123',
    );

    final second = await TokenStorage.create();
    expect(second.accessToken, 'jwt-123');

    await second.clear();
    expect(second.isAuthenticated, isFalse);
    expect(second.readSession(), isNull);
  });
}
