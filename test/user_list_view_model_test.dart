import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/core/base_view_model.dart';
import 'package:ankshastri/data/models/app_user.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/models/picked_image.dart';
import 'package:ankshastri/data/repositories/user_repository.dart';
import 'package:ankshastri/viewmodels/user_list_view_model.dart';

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this.users);
  final List<AppUser> users;
  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async =>
      PagedResult(items: users, page: 1, totalPages: 1, totalRecords: users.length);
  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user.copyWith(id: 'new');
  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user;
}

AppUser _user(String name, {bool active = true}) => AppUser(
      id: name,
      name: name,
      email: '${name.toLowerCase()}@test.com',
      role: UserRole.member,
      isActive: active,
      joinedOn: DateTime(2025, 1, 1),
      password: ""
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

  test('loadMore appends pages, dedupes overlaps, and stops at totalPages',
      () async {
    final vm = UserListViewModel(
      repository: _PagedFakeUserRepository(
        pages: {
          1: [_user('Asha'), _user('Bala')],
          // Server repeats "Bala" across pages (unstable offset pagination) —
          // it must not appear twice in the merged list.
          2: [_user('Bala'), _user('Chetan')],
        },
        totalPages: 2,
        totalRecords: 3,
      ),
    );
    await vm.load();

    expect(vm.hasMore, isTrue);
    expect(vm.totalCount, 3);
    expect(vm.users.map((u) => u.name), ['Asha', 'Bala']);

    await vm.loadMore();

    expect(vm.users.map((u) => u.name), ['Asha', 'Bala', 'Chetan']);
    expect(vm.hasMore, isFalse);

    // hasMore is already false, so a further call is a no-op.
    await vm.loadMore();
    expect(vm.users.length, 3);
  });

  test('loadMore appends page 2 after page 1 rather than re-sorting the '
      'combined list alphabetically', () async {
    final vm = UserListViewModel(
      repository: _PagedFakeUserRepository(
        // Page 1's names sort *after* page 2's alphabetically ("Zara" > "Amit")
        // — an alphabetical re-sort would put page 2 above page 1.
        pages: {
          1: [_user('Zara'), _user('Yusuf')],
          2: [_user('Amit'), _user('Bina')],
        },
        totalPages: 2,
        totalRecords: 4,
      ),
    );
    await vm.load();
    await vm.loadMore();

    expect(vm.users.map((u) => u.name), ['Zara', 'Yusuf', 'Amit', 'Bina']);
  });

  test('loadMore failure surfaces loadMoreError and keeps the loaded page',
      () async {
    final repo = _PagedFakeUserRepository(
      pages: {
        1: [_user('Asha')],
      },
      totalPages: 2,
      totalRecords: 2,
    );
    final vm = UserListViewModel(repository: repo);
    await vm.load();

    repo.failNextPage = true;
    await vm.loadMore();

    expect(vm.loadMoreError, isNotNull);
    expect(vm.isLoadingMore, isFalse);
    expect(vm.users.map((u) => u.name), ['Asha']);

    vm.clearLoadMoreError();
    expect(vm.loadMoreError, isNull);
  });
}

class _PagedFakeUserRepository implements UserRepository {
  _PagedFakeUserRepository({
    required this.pages,
    required this.totalPages,
    required this.totalRecords,
  });

  final Map<int, List<AppUser>> pages;
  final int totalPages;
  final int totalRecords;
  bool failNextPage = false;

  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async {
    if (failNextPage) {
      failNextPage = false;
      throw Exception('server error');
    }
    return PagedResult(
      items: pages[page] ?? const [],
      page: page,
      totalPages: totalPages,
      totalRecords: totalRecords,
    );
  }

  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user.copyWith(id: 'new');

  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      user;
}

class _ThrowingRepository implements UserRepository {
  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async =>
      throw Exception('boom');
  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      throw Exception('boom');
  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async =>
      throw Exception('boom');
}
