import 'package:flutter/foundation.dart';

/// Lightweight structured logger.
///
/// Output format (one line per entry):
///   HH:mm:ss.mmm | LEVEL | tag | message
///   HH:mm:ss.mmm | ERROR | tag | message | error: <err> | stack: <first frame>
///
/// All methods are no-ops in release builds — zero overhead in production.
///
/// Usage:
///   AppLogger.i('Repository', 'fetchPosts offset=0 limit=10');
///   AppLogger.e('Controller', 'loadInitial failed', error, stackTrace);
abstract final class AppLogger {
  // ── Public API ─────────────────────────────────────────────────────────────

  static void d(String tag, String message) =>
      _log('DEBUG', tag, message);

  static void i(String tag, String message) =>
      _log(' INFO', tag, message);

  static void w(String tag, String message, [Object? error]) =>
      _log(' WARN', tag, message, error: error);

  static void e(String tag, String message, [Object? error, StackTrace? stack]) =>
      _log('ERROR', tag, message, error: error, stack: stack);

  // ── Internal ───────────────────────────────────────────────────────────────

  static void _log(
    String level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stack,
  }) {
    if (kReleaseMode) return;

    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';

    final buffer = StringBuffer('$ts | $level | $tag | $message');

    if (error != null) {
      buffer.write(' | error: $error');
    }

    if (stack != null) {
      // Only the first meaningful frame keeps the log scannable.
      final firstFrame = stack
          .toString()
          .split('\n')
          .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '')
          .trim();
      if (firstFrame.isNotEmpty) {
        buffer.write(' | stack: $firstFrame');
      }
    }

    debugPrint(buffer.toString());
  }
}
