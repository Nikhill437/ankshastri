import '../models/module_entry.dart';

/// Data-source contract for the Modules menu.
abstract class ModulesRepository {
  Future<List<ModuleEntry>> getModules();
}

/// Static menu structure. A real implementation could filter entries by the
/// signed-in user's permissions.
class InMemoryModulesRepository implements ModulesRepository {
  @override
  Future<List<ModuleEntry>> getModules() async => const [
        ModuleEntry(key: ModuleKey.dashboard, title: 'Dashboard'),
        ModuleEntry(
          key: ModuleKey.applicationSettings,
          title: 'Application Settings',
          children: [
            ModuleSubEntry(key: ModuleSubKey.userList, title: 'User List'),
            ModuleSubEntry(
                key: ModuleSubKey.preferences, title: 'Preferences'),
            ModuleSubEntry(
                key: ModuleSubKey.notifications, title: 'Notifications'),
          ],
        ),
        ModuleEntry(
            key: ModuleKey.generateReports, title: 'Generate Reports'),
        ModuleEntry(key: ModuleKey.purchase, title: 'Purchase'),
        ModuleEntry(key: ModuleKey.logout, title: 'Logout'),
      ];
}
