// #if custom
import 'package:dio/dio.dart';

import '../error/failure.dart';
import '../error/result.dart';
import '../logging/log.dart';
import 'credentials.dart';

/// The only place that knows about HTTP. Repositories ask it for typed values
/// and get a [Result] back.
class ApiClient {
  ApiClient({required String baseUrl, this.credentials, HttpClientAdapter? adapter})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Credentials? credentials;
  final Dio _dio;

  Future<Result<T>> get<T>(
    String path, {
    Map<String, Object?>? query,
    required T Function(Object? json) parse,
  }) => _send('GET', path, query: query, parse: parse);

  Future<Result<T>> post<T>(String path, {Object? body, required T Function(Object? json) parse}) =>
      _send('POST', path, body: body, parse: parse);

  Future<Result<T>> put<T>(String path, {Object? body, required T Function(Object? json) parse}) =>
      _send('PUT', path, body: body, parse: parse);

  Future<Result<void>> delete(String path) => _send('DELETE', path, parse: (_) {});

  Future<Result<T>> _send<T>(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    required T Function(Object? json) parse,
  }) async {
    // A full URL would carry the token to someone else's server.
    if (!path.startsWith('/') || path.startsWith('//')) {
      throw ArgumentError.value(path, 'path', 'must start with a single /');
    }
    try {
      var token = await credentials?.token();
      for (var renewed = false; ; renewed = true) {
        try {
          final response = await _dio.request<Object?>(
            path,
            data: body,
            queryParameters: query,
            options: Options(
              method: method,
              headers: {if (token != null) 'Authorization': 'Bearer $token'},
            ),
          );
          // Address and status only. Bodies and headers hold private things.
          Log.info('$method $path ${response.statusCode}');
          return Ok(parse(response.data));
        } on DioException catch (e) {
          Log.info('$method $path ${e.response?.statusCode ?? e.type.name}');
          final refused = e.response?.statusCode == 401;
          if (!refused || token == null || renewed) {
            return Err(_failureFrom(e));
          }
          // The token ran out. Get another and ask once more.
          switch (await credentials!.renew(token)) {
            case Ok(:final value):
              token = value;
            case Err(:final failure):
              return Err(failure);
          }
        }
      }
    } catch (e, stack) {
      // `parse` met something it didn't expect.
      Log.error('$method $path could not be read', e, stack);
      return Err(Unexpected(e));
    }
  }

  static Failure _failureFrom(DioException e) {
    final status = e.response?.statusCode;
    if (status == 401) return const SignedOut();
    if (status != null && status >= 400 && status < 500) {
      return Rejected(
        _messageIn(e.response?.data) ?? 'That didn’t work. Check it and try again.',
        status: status,
      );
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => const TimedOut(),
      DioExceptionType.connectionError => const Offline(),
      _ => Unexpected(e),
    };
  }

  /// Change this to match how your API words its errors.
  static String? _messageIn(Object? data) => switch (data) {
    {'message': final String message} => message,
    {'error': {'message': final String message}} => message,
    {'error': final String message} => message,
    _ => null,
  };
}
// #endif
