// #if custom
import '../error/result.dart';

/// Who is asking. Whatever handles sign-in implements this, so the API client
/// doesn't care whether that is your server, Firebase or Supabase.
abstract interface class Credentials {
  /// The current access token, or null when signed out.
  Future<String?> token();

  /// A fresh token to replace [stale], which the server just refused. Signs out
  /// when it can't be renewed, but not when the phone is merely offline.
  Future<Result<String>> renew(String stale);
}
// #endif
