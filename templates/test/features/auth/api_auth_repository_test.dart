// #if auth_custom
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaffold_app/core/error/failure.dart';
import 'package:scaffold_app/core/error/result.dart';
import 'package:scaffold_app/core/network/api_client.dart';
import 'package:scaffold_app/features/auth/data/api_auth_repository.dart';

import '../../support/fake_server.dart';

Map<String, String> tokens(int n) => {'accessToken': 'access$n', 'refreshToken': 'refresh$n'};

void main() {
  late FakeServer server;
  late FutureOr<ResponseBody> Function(RequestOptions) answer;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    answer = (_) => json(200, tokens(1));
    server = FakeServer((request) => answer(request));
  });

  ApiAuthRepository create() =>
      ApiAuthRepository(ApiClient(baseUrl: 'https://api.test', adapter: server));

  Future<ApiAuthRepository> signedIn() async {
    final auth = create();
    await auth.signIn(email: 'ada@mail.com', password: 'secret');
    server.asked.clear();
    return auth;
  }

  test('signing in survives a restart, signing out doesn’t come back', () async {
    final auth = await signedIn();
    final next = create();
    await next.restore();
    expect(await next.token(), 'access1');

    await auth.signOut();
    final last = create();
    await last.restore();
    expect(last.isSignedIn, isFalse);
  });

  test('a wrong password says so', () async {
    answer = (_) => json(401, {});
    final result = await create().signIn(email: 'ada@mail.com', password: 'nope');
    expect((result as Err).failure.message, contains('don’t match'));
  });

  test('many refused requests share one renewal', () async {
    final auth = await signedIn();
    answer = (_) => json(200, tokens(2));
    final results = await Future.wait([for (var i = 0; i < 10; i++) auth.renew('access1')]);
    expect(results.every((r) => r is Ok<String> && r.value == 'access2'), isTrue);
    expect(server.asked, hasLength(1));

    // A straggler that was refused with the old token gets the new one.
    expect((await auth.renew('access1') as Ok<String>).value, 'access2');
    expect(server.asked, hasLength(1));
  });

  test('a dead session signs out, a lost connection doesn’t', () async {
    final auth = await signedIn();
    answer = (request) => throw DioException.connectionError(requestOptions: request, reason: '');
    expect((await auth.renew('access1') as Err).failure, isA<Offline>());
    expect(auth.isSignedIn, isTrue);

    answer = (_) => json(401, {});
    expect((await auth.renew('access1') as Err).failure, isA<SignedOut>());
    expect(auth.isSignedIn, isFalse);
  });

  test('signing out during a renewal stays signed out', () async {
    final auth = await signedIn();
    final late = Completer<ResponseBody>();
    answer = (_) => late.future;
    final renewal = auth.renew('access1');
    await auth.signOut();
    late.complete(json(200, tokens(2)));
    expect((await renewal as Err).failure, isA<SignedOut>());
    expect(auth.isSignedIn, isFalse);
  });
}
// #endif
