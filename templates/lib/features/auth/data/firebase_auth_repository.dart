// #if auth_firebase
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository extends AuthRepository {
  FirebaseAuthRepository([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  StreamSubscription<User?>? _changes;

  @override
  bool get isSignedIn => _auth.currentUser != null;

  @override
  Future<void> restore() async {
    // The first event says whether the last session is still good.
    final ready = Completer<void>();
    _changes ??= _auth.authStateChanges().listen((_) {
      if (!ready.isCompleted) ready.complete();
      notifyListeners();
    });
    await ready.future;
  }

  @override
  Future<Result<void>> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return const Ok(null);
    } on FirebaseAuthException catch (e) {
      return Err(_failureFrom(e));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();
  // #if custom

  /// Your API should verify this with the Firebase Admin SDK.
  @override
  Future<String?> token() async {
    try {
      return await _auth.currentUser?.getIdToken();
    } on FirebaseAuthException {
      // Offline with an old token. The request itself will say so.
      return null;
    }
  }

  @override
  Future<Result<String>> renew(String stale) async {
    try {
      final fresh = await _auth.currentUser?.getIdToken(true);
      return fresh == null ? const Err(SignedOut()) : Ok(fresh);
    } on FirebaseAuthException catch (e) {
      final failure = _failureFrom(e);
      if (failure is Offline) return Err(failure);
      await signOut();
      return const Err(SignedOut());
    }
  }
  // #endif

  static Failure _failureFrom(FirebaseAuthException e) => switch (e.code) {
    'network-request-failed' => const Offline(),
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => const Rejected('That email and password don’t match.'),
    'invalid-email' => const Rejected('Enter a valid email address.'),
    'user-disabled' => const Rejected('This account is closed.'),
    'too-many-requests' => const Rejected('Too many tries. Wait a few minutes.'),
    _ => Unexpected(e),
  };

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }
}
// #endif
