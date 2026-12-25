// #if custom
import 'package:flutter_test/flutter_test.dart';
import 'package:scaffold_app/core/error/failure.dart';
import 'package:scaffold_app/core/error/result.dart';
import 'package:scaffold_app/core/network/api_client.dart';
import 'package:scaffold_app/features/sample/data/api_sample_repository.dart';
import 'package:scaffold_app/features/sample/domain/sample_item.dart';

import '../../support/fake_server.dart';

void main() {
  (ApiSampleRepository, FakeServer) at(Object body) {
    final server = FakeServer((_) => json(200, body));
    final api = ApiClient(baseUrl: 'https://api.test', adapter: server);
    return (ApiSampleRepository(api), server);
  }

  test('reads a list, whether ids are numbers or text', () async {
    final (repository, _) = at([
      {'id': 1, 'title': 'One'},
      {'id': 'b', 'title': 'Two'},
    ]);
    expect((await repository.all() as Ok<List<SampleItem>>).value, const [
      SampleItem(id: '1', title: 'One'),
      SampleItem(id: 'b', title: 'Two'),
    ]);
  });

  test('a missing field is a failure, not a crash', () async {
    final (repository, _) = at([
      {'id': 1},
    ]);
    expect((await repository.all() as Err).failure, isA<Unexpected>());
  });

  test('remove uses the right address', () async {
    final (repository, server) = at({});
    await repository.remove('a/b');
    expect('${server.asked.single.method} ${server.asked.single.path}', 'DELETE /sample/a%2Fb');
  });
}
// #endif
