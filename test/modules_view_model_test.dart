import 'package:flutter_test/flutter_test.dart';

import 'package:ankshastri/data/models/module_entry.dart';
import 'package:ankshastri/data/repositories/modules_repository.dart';
import 'package:ankshastri/viewmodels/modules_view_model.dart';

class _FakeModulesRepository implements ModulesRepository {
  @override
  Future<List<ModuleEntry>> getModules() async => const [
        ModuleEntry(key: ModuleKey.dashboard, title: 'Dashboard'),
        
      ];
}

void main() {
  test('load exposes the module list', () async {
    final vm = ModulesViewModel(repository: _FakeModulesRepository());
    await vm.load();

    expect(vm.isSuccess, isTrue);
  });

  test('an entry with children is expandable', () async {
    final vm = ModulesViewModel(repository: _FakeModulesRepository());
    await vm.load();

    expect(vm.modules.first.isExpandable, isFalse);
    expect(vm.modules[1].isExpandable, isTrue);
    expect(vm.modules[1].children.single.key, ModuleSubKey.userList);
  });
}
