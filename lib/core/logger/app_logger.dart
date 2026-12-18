import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Lightweight development logger that avoids `print` in production builds.
abstract final class AppLogger {
  static const String _tag = 'Deliverzler';

  static void debug(String message, {String? name}) {
    if (kDebugMode) {
      developer.log(message, name: name ?? _tag, level: 500);
    }
  }

  static void info(String message, {String? name}) {
    if (kDebugMode) {
      developer.log(message, name: name ?? _tag, level: 800);
    }
  }

  static void warning(String message, {String? name, Object? error}) {
    if (kDebugMode) {
      developer.log(message, name: name ?? _tag, level: 900, error: error);
    }
  }

  static void error(
    String message, {
    String? name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: name ?? _tag,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
