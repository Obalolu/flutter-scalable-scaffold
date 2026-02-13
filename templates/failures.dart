import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, [this.code]);

  @override
  List<Object?> get props => [message, code];
}

class NetworkFailure extends Failure {
  const NetworkFailure([
    String message = 'Network error occurred',
    String? code,
  ]) : super(message, code);
}

class ServerFailure extends Failure {
  const ServerFailure([String message = 'Server error occurred', String? code])
    : super(message, code);
}

class CacheFailure extends Failure {
  const CacheFailure([String message = 'Cache error occurred', String? code])
    : super(message, code);
}

class ValidationFailure extends Failure {
  const ValidationFailure([
    String message = 'Validation error occurred',
    String? code,
  ]) : super(message, code);
}

class AuthFailure extends Failure {
  const AuthFailure([
    String message = 'Authentication error occurred',
    String? code,
  ]) : super(message, code);
}

class UnknownFailure extends Failure {
  const UnknownFailure([
    String message = 'An unknown error occurred',
    String? code,
  ]) : super(message, code);
}
