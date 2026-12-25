// #if custom
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scaffold_app/core/error/failure.dart';
import 'package:scaffold_app/core/error/result.dart';
import 'package:scaffold_app/core/network/api_client.dart';
import 'package:scaffold_app/core/network/credentials.dart';

import '../support/fake_server.dart';

class FakeCredentials implements Credentials {
  String? current = 'old';
  Result<String> next = const Ok('new');
  int renewals = 0;

  @override
  Future<String?> token() async => current;

  @override
  Future<Result<String>> renew(String stale) async {
    renewals++;
    return next;
  }
}

void main() {
  late FakeCredentials credentials;

  setUp(() => credentials = FakeCredentials());

  Future<Result<String>> ask(FakeServer server) => ApiClient(
    baseUrl: 'https://api.test',
    credentials: credentials,
    adapter: server,
  ).get('/name', parse: (json) => (json! as Map)['name'] as String);

  test('sends the token and parses the answer', () async {
    final server = FakeServer((_) => json(200, {'name': 'Ada'}));
    expect((await ask(server) as Ok<String>).value, 'Ada');
    expect(server.asked.single.headers['Authorization'], 'Bearer old');
  });

  test('renews a refused token and asks again', () async {
    final server = FakeServer(
      (request) => request.headers['Authorization'] == 'Bearer new'
          ? json(200, {'name': 'Ada'})
          : json(401, {}),
    );
    expect(await ask(server), isA<Ok<String>>());
    expect(server.asked, hasLength(2));
  });

  test('gives up after one renewal', () async {
    final server = FakeServer((_) => json(401, {}));
    expect((await ask(server) as Err).failure, isA<SignedOut>());
    expect(credentials.renewals, 1);
    expect(server.asked, hasLength(2));
  });

  test('a rejection keeps the server’s words', () async {
    final result = await ask(FakeServer((_) => json(422, {'message': 'Name is taken.'})));
    expect((result as Err).failure.message, 'Name is taken.');
  });

  test('server errors, lost connections and odd answers become failures', () async {
    final broken = await ask(FakeServer((_) => json(500, {'message': 'NullPointerException'})));
    expect((broken as Err).failure.message, isNot(contains('NullPointer')));

    final offline = await ask(
      FakeServer(
        (request) => throw DioException.connectionError(requestOptions: request, reason: 'none'),
      ),
    );
    expect((offline as Err).failure, isA<Offline>());

    final odd = await ask(FakeServer((_) => json(200, {'title': 1})));
    expect((odd as Err).failure, isA<Unexpected>());
  });

  test('never sends the token to another server', () {
    final api = ApiClient(baseUrl: 'https://api.test', credentials: credentials);
    expect(() => api.get('https://evil.test/', parse: (_) {}), throwsArgumentError);
    expect(() => api.get('//evil.test/', parse: (_) {}), throwsArgumentError);
  });
}
// #endif
