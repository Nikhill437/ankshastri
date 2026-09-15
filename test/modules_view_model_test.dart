import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/module_entry.dart';
import 'package:ankshastri/data/repositories/modules_repository.dart';
import 'package:ankshastri/viewmodels/modules_view_model.dart';

class _FakeModulesRepository implements ModulesRepository {
  @override
  Future<List<ModuleEntry>> getModules() async => const [
        ModuleEntry(key: ModuleKey.dashboard, title: 'Dashboard'),
        ModuleEntry(
          key: ModuleKey.applicationSettings,
          title: 'Application Settings',
          children: [
            ModuleSubEntry(key: ModuleSubKey.userList, title: 'User List'),
          ],
        ),
      ];
}

void main() {
  test('load exposes the module list', () async {
    final vm = ModulesViewModel(repository: _FakeModulesRepository());
    await vm.load();

    expect(vm.isSuccess, isTrue);
    expect(vm.modules.map((m) => m.key),
        [ModuleKey.dashboard, ModuleKey.applicationSettings]);
  });

  test('an entry with children is expandable', () async {
    final vm = ModulesViewModel(repository: _FakeModulesRepository());
    await vm.load();

    expect(vm.modules.first.isExpandable, isFalse);
    expect(vm.modules[1].isExpandable, isTrue);
    expect(vm.modules[1].children.single.key, ModuleSubKey.userList);
  });
}
