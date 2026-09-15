import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/user_profile.dart';
import 'package:ankshastri/data/repositories/settings_repository.dart';
import 'package:ankshastri/viewmodels/settings_view_model.dart';

class _FakeSettingsRepository implements SettingsRepository {
  _FakeSettingsRepository({this.failLogout = false});
  final bool failLogout;
  bool loggedOut = false;

  @override
  Future<UserProfile> getProfile() async => const UserProfile(
        name: 'Kiran Malve',
        organization: 'Ankshastry Gurukul',
      );

  @override
  Future<void> logout() async {
    if (failLogout) throw Exception('network');
    loggedOut = true;
  }
}

void main() {
  test('UserProfile.initials takes first + last initial', () {
    expect(
      const UserProfile(name: 'Kiran Malve', organization: 'x').initials,
      'KM',
    );
  });

  test('load exposes the profile', () async {
    final vm = SettingsViewModel(repository: _FakeSettingsRepository());
    await vm.load();

    expect(vm.isSuccess, isTrue);
    expect(vm.profile!.name, 'Kiran Malve');
  });

  test('logout succeeds and flips loggedOut', () async {
    final repo = _FakeSettingsRepository();
    final vm = SettingsViewModel(repository: repo);
    await vm.load();

    expect(await vm.logout(), isTrue);
    expect(vm.loggedOut, isTrue);
    expect(repo.loggedOut, isTrue);
  });

  test('logout failure returns false without crashing', () async {
    final vm = SettingsViewModel(
      repository: _FakeSettingsRepository(failLogout: true),
    );
    await vm.load();

    expect(await vm.logout(), isFalse);
    expect(vm.loggedOut, isFalse);
    expect(vm.isLoggingOut, isFalse);
  });
}
