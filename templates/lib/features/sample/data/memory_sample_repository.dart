import '../../../core/error/result.dart';
import '../domain/sample_item.dart';
import '../domain/sample_repository.dart';

/// Sample data for building screens and running tests. Forgets on restart.
class MemorySampleRepository implements SampleRepository {
  final _items = [
    const SampleItem(id: '1', title: 'Pick a colour in app_theme.dart'),
    const SampleItem(id: '2', title: 'Point env/dev.json at your backend'),
  ];
  var _next = 3;

  @override
  Future<Result<List<SampleItem>>> all() async => Ok([..._items]);

  @override
  Future<Result<SampleItem>> add(String title) async {
    final item = SampleItem(id: '${_next++}', title: title);
    _items.add(item);
    return Ok(item);
  }

  @override
  Future<Result<void>> remove(String id) async {
    _items.removeWhere((item) => item.id == id);
    return const Ok(null);
  }
}
