import 'package:get_it/get_it.dart';
import '../api/http_manager.dart';
import '../auth/auth_repository.dart';
import '../config/app_config.dart';
import '../router/app_router.dart';
import '../../Features/dashboard/data/remote_dashboard_repository.dart';
import '../../Features/dashboard/domain/dashboard_repository.dart';
import '../../Features/dashboard/presentation/dashboard_controller.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  sl.registerSingleton<AppConfig>(AppConfig.current);
  sl.registerLazySingleton<HttpManager>(() => HttpManager(sl<AppConfig>()));
  sl.registerLazySingleton<AuthRepository>(() => AuthRepository(sl<HttpManager>()));
  sl.registerLazySingleton<DashboardRepository>(() => RemoteDashboardRepository(sl<HttpManager>()));
  sl.registerFactory<DashboardController>(() => DashboardController(sl<DashboardRepository>()));
  sl.registerLazySingleton<AppRouter>(() => AppRouter(sl<AuthRepository>()));
}
