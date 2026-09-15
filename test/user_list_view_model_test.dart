import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/core/base_view_model.dart';
import 'package:ankshastri/data/models/app_user.dart';
import 'package:ankshastri/data/repositories/user_repository.dart';
import 'package:ankshastri/viewmodels/user_list_view_model.dart';

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this.users);
  final List<AppUser> users;
  @override
  Future<List<AppUser>> getUsers() async => users;
  @override
  Future<AppUser> addUser(AppUser user) async => user.copyWith(id: 'new');
  @override
  Future<AppUser> updateUser(AppUser user) async => user;
}

AppUser _user(String name, {bool active = true}) => AppUser(
      id: name,
      name: name,
      email: '${name.toLowerCase()}@test.com',
      role: UserRole.member,
      isActive: active,
      joinedOn: DateTime(2025, 1, 1),
    );

void main() {
  test('load() moves to success and exposes all users', () async {
    final vm = UserListViewModel(
      repository: _FakeUserRepository([_user('Asha'), _user('Bala')]),
    );

    expect(vm.state, ViewState.idle);
    await vm.load();

    expect(vm.isSuccess, isTrue);
    expect(vm.totalCount, 2);
    expect(vm.users.map((u) => u.name), ['Asha', 'Bala']);
  });

  test('search and filter narrow the visible list', () async {
    final vm = UserListViewModel(
      repository: _FakeUserRepository([
        _user('Asha', active: true),
        _user('Bala', active: false),
        _user('Chetan', active: true),
      ]),
    );
    await vm.load();

    vm.setFilter(UserFilter.active);
    expect(vm.users.map((u) => u.name), ['Asha', 'Chetan']);

    vm.search('che');
    expect(vm.users.single.name, 'Chetan');

    vm.search('');
    vm.setFilter(UserFilter.inactive);
    expect(vm.users.single.name, 'Bala');
  });

  test('role filter and applyUpdatedUser', () async {
    final vm = UserListViewModel(
      repository: _FakeUserRepository([
        _user('Asha').copyWith(role: UserRole.admin),
        _user('Bala').copyWith(role: UserRole.member),
      ]),
    );
    await vm.load();

    vm.setRoleFilter(UserRole.admin);
    expect(vm.users.single.name, 'Asha');

    vm.setRoleFilter(null);
    final renamed = vm.users.first.copyWith(name: 'Asha Rao');
    vm.applyUpdatedUser(renamed);
    expect(vm.users.any((u) => u.name == 'Asha Rao'), isTrue);
  });

  test('applyNewUser prepends a registered user', () async {
    final vm = UserListViewModel(
      repository: _FakeUserRepository([_user('Bala')]),
    );
    await vm.load();

    vm.applyNewUser(_user('Asha').copyWith(id: 'new'));
    expect(vm.totalCount, 2);
    expect(vm.users.first.name, 'Asha');
  });

  test('surfaces an error when the repository throws', () async {
    final vm = UserListViewModel(repository: _ThrowingRepository());
    await vm.load();
    expect(vm.hasError, isTrue);
    expect(vm.errorMessage, isNotNull);
  });
}

class _ThrowingRepository implements UserRepository {
  @override
  Future<List<AppUser>> getUsers() async => throw Exception('boom');
  @override
  Future<AppUser> addUser(AppUser user) async => throw Exception('boom');
  @override
  Future<AppUser> updateUser(AppUser user) async => throw Exception('boom');
}
