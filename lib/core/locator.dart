import 'package:dio/dio.dart';

import '../data/repositories/analysis_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/lookup_repository.dart';
import '../data/repositories/modules_repository.dart';
import '../data/repositories/purchase_repository.dart';
import '../data/repositories/report_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/user_repository.dart';
import 'network/dio_client.dart';
import 'storage/token_storage.dart';

/// Tiny manual service locator — the composition root for the app.
///
/// ViewModels depend on repository *interfaces*; this is the one place that
/// picks concrete implementations, so tests (or a future backend) can swap them
/// by assigning new instances before `runApp`.
class Locator {
  Locator._();

  // --- Networking / auth (async — call [init] before runApp) ----------
  static late TokenStorage tokenStorage;
  static late Dio dio;
  static late AuthRepository authRepository;

  /// Wires up the pieces that need async setup (SharedPreferences).
  static Future<void> init() async {
    tokenStorage = await TokenStorage.create();
    dio = DioClient(tokenStorage).dio;
    authRepository = ApiAuthRepository(dio: dio, tokenStorage: tokenStorage);
    userRepository = ApiUserRepository(dio: dio);
    reportRepository = ApiReportRepository(dio: dio);
    purchaseRepository = ApiPurchaseRepository(dio: dio);
    dashboardRepository =
        ApiDashboardRepository(dio: dio, tokenStorage: tokenStorage);
    lookupRepository = ApiLookupRepository(dio: dio);
    settingsRepository = InMemorySettingsRepository(tokenStorage: tokenStorage);
    analysisRepository = ApiAnalysisRepository(dio: dio);
  }

  // --- Feature repositories ------------------------------------------
  static UserRepository userRepository = InMemoryUserRepository();
  static DashboardRepository dashboardRepository = InMemoryDashboardRepository();
  static ReportRepository reportRepository = InMemoryReportRepository();
  static PurchaseRepository purchaseRepository = InMemoryPurchaseRepository();
  static ModulesRepository modulesRepository = InMemoryModulesRepository();
  static SettingsRepository settingsRepository = InMemorySettingsRepository();
  static LookupRepository lookupRepository = InMemoryLookupRepository();
  static AnalysisRepository analysisRepository = InMemoryAnalysisRepository();
}
