import 'dart:math' as math;

import 'package:flutter/scheduler.dart';

/// Calls [onFrame] once a frame for as long as something is moving, and
/// sleeps the rest of the time.
class FrameLoop {
  FrameLoop({required TickerProvider vsync, required this.onFrame}) {
    _ticker = vsync.createTicker(_tick);
  }

  /// Moves everything [seconds] on. Returns whether anything is still moving;
  /// once nothing is, the loop sleeps until [wake].
  final bool Function(double seconds) onFrame;

  /// A frame that took longer than this is treated as if it had not: after a
  /// stall things fall a little behind instead of jumping ahead.
  static const _longestStep = 1 / 30;

  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  /// Starts the loop if it is asleep. Call it whenever something was aimed.
  void wake() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final seconds = math.min(
      (elapsed - _lastTick).inMicroseconds / 1e6,
      _longestStep,
    );
    _lastTick = elapsed;
    final stillMoving = onFrame(seconds);
    if (!stillMoving) _ticker.stop();
  }

  void dispose() => _ticker.dispose();
}
