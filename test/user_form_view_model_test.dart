import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/app_user.dart';
import 'package:ankshastri/data/repositories/user_repository.dart';
import 'package:ankshastri/viewmodels/user_form_view_model.dart';

class _CapturingRepository implements UserRepository {
  AppUser? added;
  AppUser? updated;

  @override
  Future<List<AppUser>> getUsers() async => const [];

  @override
  Future<AppUser> addUser(AppUser user) async {
    added = user;
    return user.copyWith(id: 'u-new');
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    updated = user;
    return user;
  }
}

final _existing = AppUser(
  id: 'u1',
  name: 'Kiran Malve',
  email: 'kiran@ankshastry.com',
  role: UserRole.admin,
  isActive: true,
  joinedOn: DateTime(2023, 1, 1),
  username: 'kiran',
  company: 'Ankshastry Gurukul',
  mobileNumber: '9800000000',
);

void _fillRequired(UserFormViewModel vm) {
  vm.setName('Asha Rao');
  vm.setUsername('asha');
  vm.setRole(UserRole.astrologer);
  vm.setCompany('Ankshastry Digital');
  vm.setMobileNumber('9811111111');
  vm.setEmail('asha@ankshastry.com');
}

void main() {
  test('create mode validates required fields before saving', () async {
    final repo = _CapturingRepository();
    final vm = UserFormViewModel.create(repository: repo);

    expect(await vm.save(), isFalse);
    expect(vm.hasError, isTrue);
    expect(repo.added, isNull);

    _fillRequired(vm);
    vm.setMobileExt('+971');
    vm.setBloodGroup('O+');

    expect(await vm.save(), isTrue);
    expect(repo.added!.name, 'Asha Rao');
    expect(repo.added!.role, UserRole.astrologer);
    expect(repo.added!.mobileExt, '+971');
    expect(vm.saved!.id, 'u-new');
  });

  test('create mode rejects an invalid email', () async {
    final vm = UserFormViewModel.create(repository: _CapturingRepository());
    _fillRequired(vm);
    vm.setEmail('nope');

    expect(await vm.save(), isFalse);
    expect(vm.hasError, isTrue);
  });

  test('edit mode preloads the user and persists changes', () async {
    final repo = _CapturingRepository();
    final vm =
        UserFormViewModel.edit(repository: repo, user: _existing);

    expect(vm.isEdit, isTrue);
    expect(vm.name, 'Kiran Malve');
    expect(vm.company, 'Ankshastry Gurukul');

    vm.setName('Kiran M');
    vm.setStatus(false);

    expect(await vm.save(), isTrue);
    expect(repo.updated!.id, 'u1');
    expect(repo.updated!.name, 'Kiran M');
    expect(repo.updated!.isActive, isFalse);
  });
}
