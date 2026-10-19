/// Central place for API endpoints. Swap [baseUrl] per environment — the local
/// test server differs from staging / production.
class ApiConfig {
  ApiConfig._();

  /// Local test server. Change this for staging / production builds.
  static const String baseUrl = 'https://dev.ankshastrygurukul.com/AN-DEV-API';
  // static const String baseUrl = 'http://192.168.1.107:3003/';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // --- Routes ---------------------------------------------------------
  static const String verifyUser = '/auth/verifyUser';
  static const String reportsList = '/reports/list';
  static const String createCasePaper = '/reports/case-paper';
  static const String createMiniReport = '/reports/case-paper';
  static const String createMobileReport = '/reports/case-paper';
  static const String createMainReport = '/reports/case-paper';
  static const String usersList = '/users/list';
  static const String createUser = '/users/createUser';
  static const String updateUser = '/users/updateUser';
  static const String purchaseList = '/purchase/list';
  static const String dashboardReportsCount = '/dashboard/getReportsCount';
  static const String dashboardReportsCountAdmin =
      '/dashboard/getReportsCountAdmin';
  static const String userRoleList = '/lookups/userRole/list';
  static const String analysisPredict = '/analysis/predict';
  static const String searchCasePaper = '/reports/case-paper/search';
  static const String deleteCasePaper = '/reports/case-paper/delete';

  /// `GET /reports/generate/{recordType}/{reportId}?action=view&output=stream`
  /// — streams the generated report's PDF bytes.
  static String reportStreamPath(String recordType, String reportId) =>
      '/reports/generate/$recordType/$reportId';

  /// `GET /reports/case-paper/{id}/summary` — a case paper's full data plus
  /// its pre-rendered HTML preview, in one call. Used to prefill Main
  /// Report's linked Case Paper fields.
  static String caseSummaryPath(String id) => '$createCasePaper/$id/summary';

  /// Options `extra` flag that tells [AuthInterceptor] to skip the bearer
  /// header for a request (e.g. the login call itself).
  static const String skipAuthFlag = 'skipAuth';
}
