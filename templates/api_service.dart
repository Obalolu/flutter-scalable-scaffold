import 'package:dio/dio.dart';
import '../network/network_client.dart';
import '../../core/utils/error_handler.dart';
import '../../core/errors/failures.dart';

abstract class ApiService {
  final NetworkClient _networkClient;

  ApiService(this._networkClient);

  Dio get dio => _networkClient.dio;

  Future<Either<Failure, T>> handleResponse<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      final response = await request();
      return Right(response.data as T);
    } catch (e, stackTrace) {
      final failure = ErrorHandler.handleException(e, stackTrace);
      return Left(failure);
    }
  }
}

class Either<L, R> {
  final L? left;
  final R? right;

  const Either._(this.left, this.right);

  factory Either.left(L value) => Either._(value, null);
  factory Either.right(R value) => Either._(null, value);

  bool get isLeft => left != null;
  bool get isRight => right != null;

  T fold<T>(T Function(L) onLeft, T Function(R) onRight) {
    if (isLeft) return onLeft(left as L);
    return onRight(right as R);
  }
}
