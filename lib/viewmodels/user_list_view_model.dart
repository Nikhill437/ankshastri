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

  int _page = 0;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  int _totalRecords = 0;
  String? _loadMoreError;

  String get query => _query;
  UserFilter get filter => _filter;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  /// Set when fetching an additional page fails; the already-loaded list is
  /// kept visible. The View shows this once (e.g. a SnackBar) then calls
  /// [clearLoadMoreError].
  String? get loadMoreError => _loadMoreError;

  /// `null` means "any role".
  UserRole? get roleFilter => _roleFilter;

  /// Total records reported by the API (not just what's been loaded so far).
  int get totalCount => _totalRecords;

  /// Active users among those loaded so far — grows towards the true total as
  /// more pages are fetched (the API has no aggregate active count).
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

    // Preserve load order (page 1's rows, then page 2's, ...) rather than
    // re-sorting alphabetically — sorting here would reshuffle newly appended
    // pages above already-visible ones instead of keeping them below.
    return result.toList();
  }

  bool get isEmptyResult => isSuccess && users.isEmpty;

  Future<void> load() async {
    setBusy();
    try {
      const requestedPage = 1;
      final result = await repository.getUsers(page: requestedPage);
      _all = result.items;
      // Track the page *we asked for*, not the server's echoed `currentPage`
      // — a backend that ignores/misreports that field would otherwise reset
      // our counter to the same value every time and pagination would never
      // advance past page 2.
      _page = requestedPage;
      _hasMore = requestedPage < result.totalPages;
      _totalRecords = result.totalRecords;
      setSuccess();
    } catch (e) {
      setError(e);
    }
  }

  Future<void> refresh() => load();

  /// Fetches the next page and appends it, for infinite scroll. A no-op while
  /// already loading or once the API says there's nothing left.
  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || !isSuccess) return;
    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();
    final requestedPage = _page + 1;
    try {
      final result = await repository.getUsers(page: requestedPage);
      // Defensive: offset-based pagination on the server can return a row
      // already seen on an earlier page (e.g. an unstable sort order), so
      // de-duplicate by id rather than trusting pages are disjoint.
      final seenIds = _all.map((u) => u.id).toSet();
      final newItems =
          result.items.where((u) => seenIds.add(u.id)).toList();
      _all = [..._all, ...newItems];
      _page = requestedPage;
      _hasMore = requestedPage < result.totalPages;
      _totalRecords = result.totalRecords;
    } catch (e) {
      // Keep the already-loaded page visible; surface the failure so the
      // user knows why the list stopped growing, and let them retry by
      // scrolling again (isLoadingMore resets below, hasMore is untouched).
      _loadMoreError = e is Exception ? '$e' : e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  /// Clears [loadMoreError] once the View has shown it.
  void clearLoadMoreError() {
    _loadMoreError = null;
  }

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
    _totalRecords++;
    notifyListeners();
  }
}
