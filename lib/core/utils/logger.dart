import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight logger that:
///   - routes through `dart:developer` in debug builds (visible in DevTools)
///   - is a no-op in release builds (keeps the binary small and avoids
///     leaking diagnostic information to logcat, a known Android security
///     concern when logs include user-identifying data).
abstract final class AppLogger {
  static void debug(String tag, String message) {
    if (kDebugMode) {
      developer.log(message, name: tag);
    }
  }

  static void info(String tag, String message) {
    if (kDebugMode) {
      developer.log(message, name: tag, level: 800);
    }
  }

  static void warn(String tag, String message) {
    if (kDebugMode) {
      developer.log(message, name: tag, level: 900);
    }
  }

  static void error(
    String tag,
    String message, [
    StackTrace? stackTrace,
    Object? error,
  ]) {
    if (kDebugMode) {
      developer.log(
        message,
        name: tag,
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
