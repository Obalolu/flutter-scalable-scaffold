// #if custom
import '../../../core/error/result.dart';
import '../../../core/network/api_client.dart';
import '../domain/sample_item.dart';
import '../domain/sample_repository.dart';

/// Expects `GET /sample`, `POST /sample` and `DELETE /sample/:id`.
class ApiSampleRepository implements SampleRepository {
  ApiSampleRepository(this._api);

  final ApiClient _api;

  @override
  Future<Result<List<SampleItem>>> all() =>
      _api.get('/sample', parse: (json) => [for (final item in json! as List) _item(item)]);

  @override
  Future<Result<SampleItem>> add(String title) =>
      _api.post('/sample', body: {'title': title}, parse: _item);

  @override
  Future<Result<void>> remove(String id) => _api.delete('/sample/${Uri.encodeComponent(id)}');

  /// Throws when a field is missing, which [ApiClient] turns into a failure.
  static SampleItem _item(Object? json) {
    final {'id': Object id, 'title': String title} = json! as Map;
    return SampleItem(id: '$id', title: title);
  }
}
// #endif
