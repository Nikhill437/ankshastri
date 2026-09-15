/// The modules shown on the Modules menu. The View maps each key to its icon,
/// accent colour and navigation target.
enum ModuleKey {
  dashboard,
  applicationSettings,
  generateReports,
  purchase,
  logout,
}

/// Expandable sub-items under a module (currently only Application Settings).
enum ModuleSubKey { userList, preferences, notifications }

class ModuleSubEntry {
  const ModuleSubEntry({required this.key, required this.title});

  final ModuleSubKey key;
  final String title;
}

class ModuleEntry {
  const ModuleEntry({
    required this.key,
    required this.title,
    this.children = const [],
  });

  final ModuleKey key;
  final String title;
  final List<ModuleSubEntry> children;

  bool get isExpandable => children.isNotEmpty;
}
