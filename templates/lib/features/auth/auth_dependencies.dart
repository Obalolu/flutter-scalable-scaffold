// #if bloc
// #if auth
import 'package:get_it/get_it.dart';

import '../../core/config/app_env.dart';
// #if auth_custom
import '../../core/network/api_client.dart';
import 'data/api_auth_repository.dart';
// #endif
// #if auth_firebase
import 'data/firebase_auth_repository.dart';
// #endif
import 'data/memory_auth_repository.dart';
// #if auth_supabase
import 'data/supabase_auth_repository.dart';
// #endif
import 'domain/auth_repository.dart';

void registerAuth(GetIt get) =>
    get.registerSingleton<AuthRepository>(_create(), dispose: (auth) => auth.dispose());

AuthRepository _create() {
  if (AppEnv.fakeData) return MemoryAuthRepository();
  // #if auth_custom
  // Its own client, without a token, so signing in never waits on itself.
  return ApiAuthRepository(ApiClient(baseUrl: AppEnv.apiUrl));
  // #endif
  // #if auth_firebase
  return FirebaseAuthRepository();
  // #endif
  // #if auth_supabase
  return SupabaseAuthRepository();
  // #endif
}
// #endif
// #endif
