// #if bloc
import 'package:get_it/get_it.dart';

// #if remote_items
import '../../core/config/app_env.dart';
// #endif
// #if custom
import 'data/api_sample_repository.dart';
// #endif
// #if firestore
import 'data/firestore_sample_repository.dart';
// #endif
import 'data/memory_sample_repository.dart';
// #if supabase_items
import 'data/supabase_sample_repository.dart';
// #endif
import 'domain/sample_repository.dart';

void registerSample(GetIt get) => get.registerLazySingleton<SampleRepository>(
  // #if custom
  () => AppEnv.fakeData ? MemorySampleRepository() : ApiSampleRepository(get()),
  // #endif
  // #if firestore
  () => AppEnv.fakeData ? MemorySampleRepository() : FirestoreSampleRepository(),
  // #endif
  // #if supabase_items
  () => AppEnv.fakeData ? MemorySampleRepository() : SupabaseSampleRepository(),
  // #endif
  // #if !remote_items
  MemorySampleRepository.new,
  // #endif
);
// #endif
