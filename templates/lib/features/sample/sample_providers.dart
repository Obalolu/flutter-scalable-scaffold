// #if riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';

// #if remote_items
import '../../core/config/app_env.dart';
// #endif
// #if custom
import '../../core/network/api_providers.dart';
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

final sampleRepositoryProvider = Provider<SampleRepository>(
  // #if custom
  (ref) => AppEnv.fakeData ? MemorySampleRepository() : ApiSampleRepository(ref.watch(apiProvider)),
  // #endif
  // #if firestore
  (ref) => AppEnv.fakeData ? MemorySampleRepository() : FirestoreSampleRepository(),
  // #endif
  // #if supabase_items
  (ref) => AppEnv.fakeData ? MemorySampleRepository() : SupabaseSampleRepository(),
  // #endif
  // #if !remote_items
  (ref) => MemorySampleRepository(),
  // #endif
);
// #endif
