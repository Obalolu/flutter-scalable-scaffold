// #if auth_custom
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/logging/log.dart';
import '../../../core/network/api_client.dart';
import '../domain/auth_repository.dart';

typedef _Tokens = ({String access, String refresh});

/// Email and password against your own API, with tokens in the Keychain or
/// Keystore. Expects both calls to answer `{accessToken, refreshToken}`:
///
/// - `POST /auth/login` with `{email, password}`
/// - `POST /auth/refresh` with `{refreshToken}`
class ApiAuthRepository extends AuthRepository {
  /// [api] must be a client without credentials, or renewing would wait on itself.
  ApiAuthRepository(this._api, [this._storage = const FlutterSecureStorage()]);

  static const _key = 'session';

  final ApiClient _api;
  final FlutterSecureStorage _storage;
  _Tokens? _tokens;
  Future<Result<String>>? _renewing;

  @override
  bool get isSignedIn => _tokens != null;

  @override
  Future<String?> token() async => _tokens?.access;

  @override
  Future<void> restore() async {
    try {
      final saved = await _storage.read(key: _key);
      if (saved != null) _tokens = _parse(jsonDecode(saved));
    } on Exception catch (e) {
      // A backup restored to a new phone can't be decrypted. Start signed out.
      Log.info('No usable session: ${e.runtimeType}');
      await _forget();
    }
  }

  @override
  Future<Result<void>> signIn({required String email, required String password}) async {
    final result = await _api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      parse: _parse,
    );
    switch (result) {
      case Ok(:final value):
        await _keep(value);
        notifyListeners();
        return const Ok(null);
      case Err(failure: SignedOut()):
        return const Err(Rejected('That email and password don’t match.', status: 401));
      case Err(:final failure):
        return Err(failure);
    }
  }

  @override
  Future<void> signOut() async {
    if (_tokens == null) return;
    _tokens = null;
    notifyListeners();
    await _forget();
  }

  /// Ten requests can be refused at once. They all wait for the same renewal,
  /// since most servers accept a refresh token only once.
  @override
  Future<Result<String>> renew(String stale) {
    final now = _tokens;
    if (now == null) return Future.value(const Err(SignedOut()));
    if (now.access != stale) return Future.value(Ok(now.access));
    return _renewing ??= _renew(now).whenComplete(() => _renewing = null);
  }

  Future<Result<String>> _renew(_Tokens old) async {
    final result = await _api.post(
      '/auth/refresh',
      body: {'refreshToken': old.refresh},
      parse: _parse,
    );
    // Signed out, or in as someone else, while waiting.
    if (_tokens != old) return const Err(SignedOut());
    switch (result) {
      case Ok(:final value):
        await _keep(value);
        return Ok(value.access);
      case Err(failure: SignedOut() || Rejected()):
        await signOut();
        return const Err(SignedOut());
      case Err(:final failure):
        return Err(failure);
    }
  }

  Future<void> _keep(_Tokens tokens) async {
    _tokens = tokens;
    await _storage.write(
      key: _key,
      value: jsonEncode({'accessToken': tokens.access, 'refreshToken': tokens.refresh}),
    );
  }

  Future<void> _forget() async {
    try {
      await _storage.delete(key: _key);
    } on PlatformException catch (e) {
      Log.info('Could not clear the session: ${e.code}');
    }
  }

  static _Tokens _parse(Object? json) {
    if (json case {'accessToken': final String access, 'refreshToken': final String refresh}) {
      return (access: access, refresh: refresh);
    }
    throw const FormatException('Expected accessToken and refreshToken');
  }
}
// #endif
