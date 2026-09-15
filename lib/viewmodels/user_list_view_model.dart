import '../core/base_view_model.dart';
import '../data/models/app_user.dart';
import '../data/repositories/user_repository.dart';

enum UserFilter { all, active, inactive }

extension UserFilterLabel on UserFilter {
  String get label => switch (this) {
        UserFilter.all => 'All',
        UserFilter.active => 'Active',
        UserFilter.inactive => 'Inactive',
      };
}

/// ViewModel for the User List screen (Application Settings › User List).
class UserListViewModel extends BaseViewModel {
  UserListViewModel({required this.repository});

  final UserRepository repository;

  List<AppUser> _all = const [];
  String _query = '';
  UserFilter _filter = UserFilter.all;
  UserRole? _roleFilter;

  String get query => _query;
  UserFilter get filter => _filter;

  /// `null` means "any role".
  UserRole? get roleFilter => _roleFilter;

  int get totalCount => _all.length;
  int get activeCount => _all.where((u) => u.isActive).length;

  bool get hasActiveFilters =>
      _filter != UserFilter.all || _roleFilter != null || _query.trim().isNotEmpty;

  /// Users after the search text, status filter and role filter are applied.
  List<AppUser> get users {
    Iterable<AppUser> result = _all;

    switch (_filter) {
      case UserFilter.active:
        result = result.where((u) => u.isActive);
      case UserFilter.inactive:
        result = result.where((u) => !u.isActive);
      case UserFilter.all:
        break;
    }

    if (_roleFilter != null) {
      result = result.where((u) => u.role == _roleFilter);
    }

    if (_query.trim().isNotEmpty) {
      final q = _query.trim().toLowerCase();
      result = result.where((u) =>
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.role.label.toLowerCase().contains(q));
    }

    final list = result.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  bool get isEmptyResult => isSuccess && users.isEmpty;

  Future<void> load() async {
    setBusy();
    try {
      _all = await repository.getUsers();
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();

  void search(String value) {
    if (value == _query) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(UserFilter value) {
    if (value == _filter) return;
    _filter = value;
    notifyListeners();
  }

  void setRoleFilter(UserRole? value) {
    if (value == _roleFilter) return;
    _roleFilter = value;
    notifyListeners();
  }

  void clearFilters() {
    _filter = UserFilter.all;
    _roleFilter = null;
    _query = '';
    notifyListeners();
  }

  /// Replaces one user in-place after it was edited elsewhere (the form screen
  /// already persisted it through the shared repository).
  void applyUpdatedUser(AppUser user) {
    _all = [
      for (final u in _all)
        if (u.id == user.id) user else u,
    ];
    notifyListeners();
  }

  /// Prepends a newly registered user (already persisted by the form screen).
  void applyNewUser(AppUser user) {
    _all = [user, ..._all];
    notifyListeners();
  }
}
