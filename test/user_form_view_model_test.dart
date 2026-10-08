import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/app_user.dart';
import 'package:ankshastri/data/models/paged_result.dart';
import 'package:ankshastri/data/models/picked_image.dart';
import 'package:ankshastri/data/repositories/lookup_repository.dart';
import 'package:ankshastri/data/repositories/user_repository.dart';
import 'package:ankshastri/viewmodels/user_form_view_model.dart';

class _CapturingRepository implements UserRepository {
  AppUser? added;
  AppUser? updated;
  PickedImage? capturedPhoto;
  PickedImage? capturedLogo;
  PickedImage? capturedCoverImage;

  @override
  Future<PagedResult<AppUser>> getUsers({int page = 1, int limit = 20}) async =>
      const PagedResult(items: [], page: 1, totalPages: 1, totalRecords: 0);

  @override
  Future<AppUser> addUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async {
    added = user;
    capturedPhoto = photo;
    capturedLogo = logo;
    capturedCoverImage = coverImage;
    return user.copyWith(id: 'u-new');
  }

  @override
  Future<AppUser> updateUser(
    AppUser user, {
    PickedImage? photo,
    PickedImage? logo,
    PickedImage? coverImage,
  }) async {
    updated = user;
    capturedPhoto = photo;
    capturedLogo = logo;
    capturedCoverImage = coverImage;
    return user;
  }
}

class _FakeLookupRepository implements LookupRepository {
  @override
  Future<List<UserRoleOption>> getUserRoles() async => const [
        UserRoleOption(roleId: 1, roleName: 'Admin'),
        UserRoleOption(roleId: 11, roleName: 'Counsellor'),
      ];
}

final _existing = AppUser(
  id: 'u1',
  name: 'Kiran Malve',
  email: 'kiran@ankshastry.com',
  role: UserRole.admin,
  roleId: 1,
  isActive: true,
  joinedOn: DateTime(2023, 1, 1),
  username: 'kiran',
  company: 'Ankshastry Gurukul',
  companyId: 1,
  mobileNumber: '9800000000',password: ""
);

void _fillRequired(UserFormViewModel vm) {
  vm.setName('Asha Rao');
  vm.setUsername('asha');
  vm.setRoleOption(const UserRoleOption(roleId: 11, roleName: 'Counsellor'));
  vm.setCompanyOption(UserFormViewModel.companyOptions[2]);
  vm.setMobileNumber('9811111111');
  vm.setEmail('asha@ankshastry.com');
}

void main() {
  test('create mode validates required fields before saving', () async {
    final repo = _CapturingRepository();
    final vm = UserFormViewModel.create(
      repository: repo,
      lookupRepository: _FakeLookupRepository(),
    );

    expect(await vm.save(), isFalse);
    expect(vm.hasError, isTrue);
    expect(repo.added, isNull);

    _fillRequired(vm);
    vm.setMobileExt('+971');
    vm.setBloodGroup('O+');

    expect(await vm.save(), isTrue);
    expect(repo.added!.name, 'Asha Rao');
    expect(repo.added!.roleId, 11);
    expect(repo.added!.roleName, 'Counsellor');
    expect(repo.added!.companyId, 3);
    expect(repo.added!.mobileExt, '+971');
    expect(vm.saved!.id, 'u-new');
  });

  test('create mode rejects an invalid email', () async {
    final vm = UserFormViewModel.create(
      repository: _CapturingRepository(),
      lookupRepository: _FakeLookupRepository(),
    );
    _fillRequired(vm);
    vm.setEmail('nope');

    expect(await vm.save(), isFalse);
    expect(vm.hasError, isTrue);
  });

  test('loadUserRoles preselects the option matching the user\'s roleId',
      () async {
    final vm = UserFormViewModel.edit(
      repository: _CapturingRepository(),
      lookupRepository: _FakeLookupRepository(),
      user: _existing,
    );

    await vm.loadUserRoles();

    expect(vm.roleOptions, hasLength(2));
    expect(vm.roleOption?.roleName, 'Admin');
  });

  test('edit mode preloads the user and persists changes', () async {
    final repo = _CapturingRepository();
    final vm = UserFormViewModel.edit(
      repository: repo,
      lookupRepository: _FakeLookupRepository(),
      user: _existing,
    );

    expect(vm.isEdit, isTrue);
    expect(vm.name, 'Kiran Malve');
    expect(vm.companyOption?.name, 'Ankshastry Gurukul');

    vm.setName('Kiran M');
    vm.setStatus(false);
    vm.setRoleOption(const UserRoleOption(roleId: 1, roleName: 'Admin'));

    expect(await vm.save(), isTrue);
    expect(repo.updated!.id, 'u1');
    expect(repo.updated!.name, 'Kiran M');
    expect(repo.updated!.isActive, isFalse);
    // The legacy placeholder role is preserved from the original user, not
    // reset — only roleId/roleName (the real role) reflect this form.
    expect(repo.updated!.role, UserRole.admin);
  });

  test('save forwards only the images that were actually picked', () async {
    final repo = _CapturingRepository();
    final vm = UserFormViewModel.create(
      repository: repo,
      lookupRepository: _FakeLookupRepository(),
    );
    _fillRequired(vm);

    // pickPhoto()/pickLogo()/pickCoverImage() call the real image_picker
    // plugin (platform channels unavailable in a unit test), so simulate a
    // selection by assigning the plain fields directly, same as the picker
    // methods do internally after reading the file's bytes.
    vm.photo = PickedImage(
      bytes: Uint8List.fromList([1, 2, 3]),
      filename: 'photo.jpg',
    );

    expect(await vm.save(), isTrue);
    expect(repo.capturedPhoto?.filename, 'photo.jpg');
    expect(repo.capturedLogo, isNull);
    expect(repo.capturedCoverImage, isNull);
  });
}
