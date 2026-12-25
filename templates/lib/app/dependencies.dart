// #if bloc
import 'package:get_it/get_it.dart';

// #if custom
import '../core/config/app_env.dart';
import '../core/network/api_client.dart';
// #endif
// #if auth
import '../features/auth/auth_dependencies.dart';
import '../features/auth/domain/auth_repository.dart';
// #endif
import '../features/sample/sample_dependencies.dart';

final get = GetIt.instance;

/// Everything the app shares. Each feature registers its own.
Future<void> setUpDependencies() async {
  // Clean slate, for the "Try again" after a failed start.
  await get.reset();
  // #if auth
  registerAuth(get);
  await get<AuthRepository>().restore();
  // #endif
  // #if custom
  get.registerLazySingleton(
    // #if auth
    () => ApiClient(baseUrl: AppEnv.apiUrl, credentials: get<AuthRepository>()),
    // #endif
    // #if !auth
    () => ApiClient(baseUrl: AppEnv.apiUrl),
    // #endif
  );
  // #endif
  registerSample(get);
}
// #endif
