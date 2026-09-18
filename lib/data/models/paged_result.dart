/// One page of a paginated list endpoint (`/reports/list`, `/users/list`, ...).
class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.totalRecords,
  });

  /// Parses `{currentPage, limit, totalRecords, totalPages, data}` from a list
  /// endpoint's raw response body.
  ///
  /// Tolerant of servers that send the numeric fields as strings (common with
  /// some backends), and of `totalPages` being missing entirely: it's then
  /// derived from `totalRecords`/`limit`, or — failing that — inferred from
  /// whether this page came back full (a partial page means it's the last
  /// one). Without this, a single unexpected field type/name silently makes
  /// [hasMore] false forever and pagination looks "stuck" after page 1.
  factory PagedResult.fromApiBody({
    required Map<String, dynamic> body,
    required List<T> items,
    required int requestedPage,
    required int requestedLimit,
  }) {
    final limit = _asInt(body['limit']) ?? requestedLimit;
    final totalRecords = _asInt(body['totalRecords']);
    final currentPage = _asInt(body['currentPage']) ?? requestedPage;
    final totalPages = _asInt(body['totalPages']) ??
        (totalRecords != null && limit > 0
            ? (totalRecords / limit).ceil()
            : (items.length >= limit ? requestedPage + 1 : requestedPage));

    return PagedResult(
      items: items,
      page: currentPage,
      totalPages: totalPages,
      totalRecords: totalRecords ?? items.length,
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  final List<T> items;
  final int page;
  final int totalPages;
  final int totalRecords;

  bool get hasMore => page < totalPages;
}
