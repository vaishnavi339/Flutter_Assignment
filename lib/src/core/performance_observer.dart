import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Attaches to [WidgetsBinding] and logs frame-timing data to the console.
///
/// Only active in debug/profile builds — stripped in release.
/// Register once in main() via [PerformanceObserver.attach].
///
/// Output format (every [_reportIntervalFrames] frames):
///   [Perf] avg 60.2 fps | worst frame 18.3 ms | jank frames: 2/60
class PerformanceObserver with WidgetsBindingObserver {
  PerformanceObserver._();

  static const _reportIntervalFrames = 60;
  static const _jankThresholdMs = 16.67; // one frame budget at 60 Hz

  final List<FrameTiming> _buffer = [];

  static PerformanceObserver? _instance;

  static void attach() {
    if (!kDebugMode && !kProfileMode) return;
    _instance ??= PerformanceObserver._();
    WidgetsBinding.instance.addObserver(_instance!);
    SchedulerBinding.instance.addTimingsCallback(_instance!._onTimings);
    debugPrint('[Perf] PerformanceObserver attached — reporting every $_reportIntervalFrames frames');
  }

  static void detach() {
    final obs = _instance;
    if (obs == null) return;
    WidgetsBinding.instance.removeObserver(obs);
    SchedulerBinding.instance.removeTimingsCallback(obs._onTimings);
    _instance = null;
  }

  void _onTimings(List<FrameTiming> timings) {
    _buffer.addAll(timings);
    if (_buffer.length < _reportIntervalFrames) return;

    final sample = _buffer.take(_reportIntervalFrames).toList();
    _buffer.removeRange(0, _reportIntervalFrames);

    final totalMs = sample.fold<double>(
      0,
      (sum, t) => sum + t.totalSpan.inMicroseconds / 1000,
    );
    final avgFps = (1000 / (totalMs / sample.length)).clamp(0, 120);

    final worstMs = sample
        .map((t) => t.totalSpan.inMicroseconds / 1000)
        .reduce((a, b) => a > b ? a : b);

    final jankCount = sample
        .where((t) => t.totalSpan.inMicroseconds / 1000 > _jankThresholdMs)
        .length;

    final rasterWorstMs = sample
        .map((t) => t.rasterDuration.inMicroseconds / 1000)
        .reduce((a, b) => a > b ? a : b);

    debugPrint(
      '[Perf] avg ${avgFps.toStringAsFixed(1)} fps | '
      'worst frame ${worstMs.toStringAsFixed(1)} ms | '
      'jank frames: $jankCount/${sample.length} | '
      'worst raster: ${rasterWorstMs.toStringAsFixed(1)} ms',
    );
  }
}
