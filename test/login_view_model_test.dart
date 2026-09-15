import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/auth_session.dart';
import 'package:ankshastri/data/repositories/auth_repository.dart';
import 'package:ankshastri/viewmodels/login_view_model.dart';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.error});
  final String? error;
  String? lastEmail;
  String? lastPassword;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    lastEmail = email;
    lastPassword = password;
    if (error != null) throw AuthException(error!);
    return const AuthSession(
      status: true,
      message: 'Login successful',
      user: AuthUser(email: 'k@x.com', name: 'Kiran'),
      accessToken: 'jwt-123',
      refreshToken: 'refresh-456',
      raw: {},
    );
  }

  @override
  Future<void> logout() async {}

  @override
  bool get isAuthenticated => false;

  @override
  AuthUser? get currentUser => null;
}

void main() {
  test('rejects empty fields before calling the repository', () async {
    final repo = _FakeAuthRepository();
    final vm = LoginViewModel(repository: repo);

    expect(await vm.login(), isFalse);
    expect(vm.hasError, isTrue);
    expect(repo.lastEmail, isNull);

    vm.setEmail('admin');
    expect(await vm.login(), isFalse); // still no password
  });

  test('trims the email and reports success', () async {
    final repo = _FakeAuthRepository();
    final vm = LoginViewModel(repository: repo)
      ..setEmail('  admin  ')
      ..setPassword('Pass@123');

    expect(await vm.login(), isTrue);
    expect(vm.isSuccess, isTrue);
    expect(vm.session!.accessToken, 'jwt-123');
    expect(repo.lastEmail, 'admin');
    expect(repo.lastPassword, 'Pass@123');
  });

  test('surfaces the AuthException message on failure', () async {
    final vm = LoginViewModel(
      repository: _FakeAuthRepository(error: 'Incorrect email or password.'),
    )
      ..setEmail('admin')
      ..setPassword('wrong');

    expect(await vm.login(), isFalse);
    expect(vm.hasError, isTrue);
    expect(vm.errorMessage, 'Incorrect email or password.');
  });

  test('editing a field clears a prior error', () async {
    final vm = LoginViewModel(
      repository: _FakeAuthRepository(error: 'boom'),
    )
      ..setEmail('admin')
      ..setPassword('x');
    await vm.login();
    expect(vm.hasError, isTrue);

    vm.setPassword('Pass@123');
    expect(vm.hasError, isFalse);
  });
}
