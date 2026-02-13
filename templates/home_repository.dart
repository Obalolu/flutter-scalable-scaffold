import '../../domain/repositories/home_repository.dart';
import '../../core/errors/failures.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<HomeEntity>>> getItems();
  Future<Either<Failure, HomeEntity>> getItem(String id);
  Future<Either<Failure, void>> createItem(HomeEntity item);
  Future<Either<Failure, void>> updateItem(HomeEntity item);
  Future<Either<Failure, void>> deleteItem(String id);
}
