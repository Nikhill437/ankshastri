import '../core/base_view_model.dart';
import '../data/models/module_entry.dart';
import '../data/repositories/modules_repository.dart';

/// ViewModel for the Modules menu.
class ModulesViewModel extends BaseViewModel {
  ModulesViewModel({required this.repository});

  final ModulesRepository repository;

  List<ModuleEntry> _modules = const [];
  List<ModuleEntry> get modules => _modules;

  Future<void> load() async {
    setBusy();
    try {
      _modules = await repository.getModules();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }
}
