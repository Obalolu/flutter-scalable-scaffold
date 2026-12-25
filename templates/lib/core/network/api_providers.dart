// #if riverpod
// #if custom
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_env.dart';
import 'api_client.dart';
import 'credentials.dart';

/// Null means requests go out signed out. Bootstrap fills this in when the app
/// has sign-in, so that core never has to know about a feature.
final credentialsProvider = Provider<Credentials?>((ref) => null);

final apiProvider = Provider(
  (ref) => ApiClient(baseUrl: AppEnv.apiUrl, credentials: ref.watch(credentialsProvider)),
);
// #endif
// #endif
