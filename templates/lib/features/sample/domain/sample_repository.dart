import '../../../core/error/result.dart';
import 'sample_item.dart';

/// What the feature needs, without saying where it comes from.
abstract interface class SampleRepository {
  Future<Result<List<SampleItem>>> all();
  Future<Result<SampleItem>> add(String title);
  Future<Result<void>> remove(String id);
}
