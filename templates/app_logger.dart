import 'package:logger/logger.dart';
import '../constants/env_config.dart';
import '../../flavors/flavor_config.dart';

class AppLogger {
  static final AppLogger _instance = AppLogger._internal();
  late Logger _logger;

  factory AppLogger() => _instance;

  AppLogger._internal() {
    _logger = Logger(
      filter: ProductionFilter(),
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        printTime: true,
      ),
      level: FlavorConfig.isDev ? Level.debug : Level.warning,
    );
  }

  void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  void warning(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }

  void fatal(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.f(message, error: error, stackTrace: stackTrace);
  }

  void logRequest(String method, String url, Map<String, dynamic>? data) {
    if (FlavorConfig.isDev) {
      info('REQUEST [$method] => $url');
      if (data != null) debug('Data: $data');
    }
  }

  void logResponse(int statusCode, String url, dynamic data) {
    if (FlavorConfig.isDev) {
      info('RESPONSE [$statusCode] => $url');
      debug('Data: $data');
    }
  }

  void logError(String url, dynamic error, StackTrace? stackTrace) {
    this.error('ERROR => $url', error, stackTrace);
  }
}

final appLogger = AppLogger();
