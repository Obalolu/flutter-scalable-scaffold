// #if auth_supabase
import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../domain/auth_repository.dart';

class SupabaseAuthRepository extends AuthRepository {
  SupabaseAuthRepository([GoTrueClient? auth]) : _auth = auth ?? Supabase.instance.client.auth;

  final GoTrueClient _auth;
  StreamSubscription<AuthState>? _changes;

  @override
  bool get isSignedIn => _auth.currentSession != null;

  /// Supabase brings its own session back when it starts. This only listens.
  @override
  Future<void> restore() async {
    _changes ??= _auth.onAuthStateChange.listen(
      (_) => notifyListeners(),
      onError: (Object _) => notifyListeners(),
    );
  }

  @override
  Future<Result<void>> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithPassword(email: email, password: password);
      return const Ok(null);
    } on AuthRetryableFetchException {
      return const Err(Offline());
    } on AuthException catch (e) {
      return Err(switch (e.code) {
        'invalid_credentials' => const Rejected('That email and password don’t match.'),
        'email_not_confirmed' => const Rejected('Confirm your email first. Check your inbox.'),
        _ => Unexpected(e),
      });
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } on AuthException {
      // The server didn't hear, but this phone is signed out.
      notifyListeners();
    }
  }
  // #if custom

  /// Your API should verify this against your project's signing keys.
  @override
  Future<String?> token() async => _auth.currentSession?.accessToken;

  @override
  Future<Result<String>> renew(String stale) async {
    final now = _auth.currentSession?.accessToken;
    if (now != null && now != stale) return Ok(now);
    try {
      final fresh = (await _auth.refreshSession()).session?.accessToken;
      return fresh == null ? const Err(SignedOut()) : Ok(fresh);
    } on AuthRetryableFetchException {
      return const Err(Offline());
    } on AuthException {
      await signOut();
      return const Err(SignedOut());
    }
  }
  // #endif

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    super.dispose();
  }
}
// #endif
