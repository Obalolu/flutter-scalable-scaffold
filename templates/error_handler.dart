import 'dart:io';
import 'package:dio/dio.dart';
import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../utils/app_logger.dart';

class ErrorHandler {
  static Failure handleException(dynamic error, [StackTrace? stackTrace]) {
    appLogger.error('Handling error', error, stackTrace);

    if (error is AppException) {
      return _handleAppException(error);
    } else if (error is DioException) {
      return _handleDioException(error);
    } else if (error is SocketException) {
      return const NetworkFailure('No internet connection');
    } else if (error is FormatException) {
      return const NetworkFailure('Invalid data format');
    } else {
      return UnknownFailure(error.toString());
    }
  }

  static Failure _handleAppException(AppException exception) {
    if (exception is NetworkException) {
      return NetworkFailure(exception.message, exception.code);
    } else if (exception is ApiException) {
      return ServerFailure(exception.message, exception.code);
    } else if (exception is AuthException) {
      return AuthFailure(exception.message, exception.code);
    } else if (exception is ValidationException) {
      return ValidationFailure(exception.message, exception.code);
    } else if (exception is CacheException) {
      return CacheFailure(exception.message, exception.code);
    }
    return UnknownFailure(exception.message, exception.code);
  }

  static Failure _handleDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure('Connection timeout', 'TIMEOUT');

      case DioExceptionType.badResponse:
        return _handleStatusCode(
          error.response?.statusCode,
          error.response?.data,
        );

      case DioExceptionType.cancel:
        return const NetworkFailure('Request cancelled', 'CANCELLED');

      case DioExceptionType.connectionError:
        return const NetworkFailure('Connection error', 'CONNECTION_ERROR');

      case DioExceptionType.badCertificate:
        return const NetworkFailure('Certificate error', 'BAD_CERTIFICATE');

      case DioExceptionType.unknown:
        if (error.error is SocketException) {
          return const NetworkFailure('No internet connection', 'NO_INTERNET');
        }
        return NetworkFailure(error.message ?? 'Unknown error', 'UNKNOWN');
    }
  }

  static Failure _handleStatusCode(int? statusCode, dynamic data) {
    final message = _extractErrorMessage(data);

    switch (statusCode) {
      case 400:
        return ServerFailure(message ?? 'Bad request', 'BAD_REQUEST');
      case 401:
        return AuthFailure(message ?? 'Unauthorized', 'UNAUTHORIZED');
      case 403:
        return AuthFailure(message ?? 'Forbidden', 'FORBIDDEN');
      case 404:
        return ServerFailure(message ?? 'Not found', 'NOT_FOUND');
      case 422:
        return ValidationFailure(
          message ?? 'Validation error',
          'VALIDATION_ERROR',
        );
      case 429:
        return ServerFailure(
          message ?? 'Too many requests',
          'TOO_MANY_REQUESTS',
        );
      case 500:
        return ServerFailure(
          message ?? 'Internal server error',
          'SERVER_ERROR',
        );
      case 503:
        return ServerFailure(
          message ?? 'Service unavailable',
          'SERVICE_UNAVAILABLE',
        );
      default:
        return ServerFailure(
          message ?? 'Server error (code: $statusCode)',
          'SERVER_ERROR',
        );
    }
  }

  static String? _extractErrorMessage(dynamic data) {
    if (data == null) return null;

    try {
      if (data is Map) {
        return data['message'] ??
            data['error'] ??
            data['detail'] ??
            data['msg'];
      }
      return data.toString();
    } catch (e) {
      return null;
    }
  }
}
