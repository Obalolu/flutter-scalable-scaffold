class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory NetworkException.noInternetConnection() {
    return NetworkException(
      message: 'No internet connection. Please check your network settings.',
      code: 'NO_INTERNET',
    );
  }

  factory NetworkException.timeout() {
    return NetworkException(
      message: 'Request timeout. Please try again.',
      code: 'TIMEOUT',
    );
  }

  factory NetworkException.serverError([String? details]) {
    return NetworkException(
      message: details ?? 'Server error occurred. Please try again later.',
      code: 'SERVER_ERROR',
    );
  }
}

class ApiException extends AppException {
  final int? statusCode;

  ApiException({
    required super.message,
    this.statusCode,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ApiException.badRequest([String? message]) {
    return ApiException(
      message: message ?? 'Invalid request. Please check your input.',
      statusCode: 400,
      code: 'BAD_REQUEST',
    );
  }

  factory ApiException.unauthorized() {
    return ApiException(
      message: 'Unauthorized. Please login again.',
      statusCode: 401,
      code: 'UNAUTHORIZED',
    );
  }

  factory ApiException.forbidden() {
    return ApiException(
      message: 'Access forbidden. You don\'t have permission.',
      statusCode: 403,
      code: 'FORBIDDEN',
    );
  }

  factory ApiException.notFound([String? resource]) {
    return ApiException(
      message: resource != null
          ? '$resource not found.'
          : 'Resource not found.',
      statusCode: 404,
      code: 'NOT_FOUND',
    );
  }

  factory ApiException.validationError(String message) {
    return ApiException(
      message: message,
      statusCode: 422,
      code: 'VALIDATION_ERROR',
    );
  }

  factory ApiException.serverError([String? message]) {
    return ApiException(
      message: message ?? 'Internal server error. Please try again later.',
      statusCode: 500,
      code: 'SERVER_ERROR',
    );
  }
}

class StorageException extends AppException {
  StorageException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory StorageException.readError() {
    return StorageException(
      message: 'Failed to read data from storage.',
      code: 'STORAGE_READ_ERROR',
    );
  }

  factory StorageException.writeError() {
    return StorageException(
      message: 'Failed to write data to storage.',
      code: 'STORAGE_WRITE_ERROR',
    );
  }
}

class ValidationException extends AppException {
  final Map<String, String>? errors;

  ValidationException({required super.message, this.errors, super.code});

  factory ValidationException.invalidEmail() {
    return ValidationException(
      message: 'Please enter a valid email address.',
      code: 'INVALID_EMAIL',
    );
  }

  factory ValidationException.invalidPassword() {
    return ValidationException(
      message: 'Password must be at least 8 characters long.',
      code: 'INVALID_PASSWORD',
    );
  }

  factory ValidationException.requiredField(String fieldName) {
    return ValidationException(
      message: '$fieldName is required.',
      code: 'REQUIRED_FIELD',
    );
  }
}

class AuthException extends AppException {
  AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory AuthException.invalidCredentials() {
    return AuthException(
      message: 'Invalid email or password.',
      code: 'INVALID_CREDENTIALS',
    );
  }

  factory AuthException.sessionExpired() {
    return AuthException(
      message: 'Your session has expired. Please login again.',
      code: 'SESSION_EXPIRED',
    );
  }
}

class CacheException extends AppException {
  CacheException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory CacheException.notFound() {
    return CacheException(
      message: 'Data not found in cache.',
      code: 'CACHE_NOT_FOUND',
    );
  }

  factory CacheException.expired() {
    return CacheException(
      message: 'Cached data has expired.',
      code: 'CACHE_EXPIRED',
    );
  }
}

class ParseException extends AppException {
  ParseException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });

  factory ParseException.invalidJson() {
    return ParseException(
      message: 'Failed to parse response data.',
      code: 'INVALID_JSON',
    );
  }
}
