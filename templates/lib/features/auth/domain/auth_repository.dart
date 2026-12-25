// #if auth
import 'package:flutter/foundation.dart';

import '../../../core/error/result.dart';
// #if custom
import '../../../core/network/credentials.dart';
// #endif

/// Who is signed in. It notifies on every change, which is what moves people
/// between the sign-in screen and the app (see `app/router.dart`).
// #if custom
abstract class AuthRepository extends ChangeNotifier implements Credentials {
// #endif
// #if !custom
abstract class AuthRepository extends ChangeNotifier {
// #endif
  bool get isSignedIn;

  /// Picks up the last session. Called once, before the first screen.
  Future<void> restore();

  Future<Result<void>> signIn({required String email, required String password});

  Future<void> signOut();
}
// #endif
