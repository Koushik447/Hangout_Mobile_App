import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

enum LogLevel { i, w, e, d }

class Log {
  static const String _tag = "APP";

  static const _levelEmojis = {
    LogLevel.i: "🟢",
    LogLevel.w: "🟡",
    LogLevel.e: "🔴",
    LogLevel.d: "🔵",
  };

  static void i(String message, {String? tag}) {
    _log(LogLevel.i, message, tag: tag);
  }

  static void w(String message, {String? tag}) {
    _log(LogLevel.w, message, tag: tag);
  }

  static void e(
      String message, {
        Object? error,
        StackTrace? stackTrace,
        String? tag,
      }) {
    _log(
      LogLevel.e,
      message,
      error: error,
      stackTrace: stackTrace,
      tag: tag,
    );
  }

  static void d(String message, {String? tag}) {
    if (kDebugMode) {
      _log(LogLevel.d, message, tag: tag);
    }
  }

  static void _log(
      LogLevel level,
      String message, {
        Object? error,
        StackTrace? stackTrace,
        String? tag,
      }) {
    if (kReleaseMode) return;

    final logTag = tag ?? _tag;
    final emoji = _levelEmojis[level] ?? "";
    final time = DateTime.now().toIso8601String();

    final buffer = StringBuffer();

    buffer.writeln("$emoji [$logTag] ${level.name.toUpperCase()}");
    buffer.writeln("🕒 $time");
    buffer.writeln("💬 $message");

    if (error != null) {
      buffer.writeln("❗ Error: $error");
    }

    if (stackTrace != null) {
      buffer.writeln("📚 StackTrace:");
      buffer.writeln(stackTrace.toString());
    }

    final formattedMessage = buffer.toString();

    developer.log(
      formattedMessage,
      name: logTag,
      error: error,
      stackTrace: stackTrace,
    );
  }
}