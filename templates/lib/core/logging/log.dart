import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// The one way to log. Never pass it tokens, passwords or personal details.
abstract final class Log {
  /// Where errors go in a released app, such as Crashlytics. Set in bootstrap.
  static void Function(Object error, StackTrace? stack)? report;

  static void info(String message) {
    if (kDebugMode) developer.log(message, name: 'app');
  }

  static void error(String message, Object error, [StackTrace? stack]) {
    if (kDebugMode) {
      developer.log(message, name: 'app', level: 1000, error: error, stackTrace: stack);
    }
    report?.call(error, stack);
  }
}
