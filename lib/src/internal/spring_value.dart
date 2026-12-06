import 'package:flutter/physics.dart';

/// A number on a spring.
///
/// It keeps its value and its velocity when it is aimed somewhere new, so a
/// finger can re-aim it on every frame without it ever starting over.
class SpringValue {
  SpringValue(this.value) : _target = value;

  /// A quick, firm answer to a press.
  static const quick = SpringDescription(mass: 1, stiffness: 520, damping: 30);

  /// Close behind a moving finger.
  static const following = SpringDescription(
    mass: 1,
    stiffness: 640,
    damping: 34,
  );

  /// The way back after a release: loose enough to wobble once or twice.
  static const wobbly = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 13.5,
  );

  /// The way back for light, which should fade and not flicker.
  static const fading = SpringDescription(mass: 1, stiffness: 300, damping: 26);

  double value;
  double velocity = 0;
  double _target;
  SpringDescription _spring = quick;

  void aim(double target, SpringDescription spring) {
    _target = target;
    _spring = spring;
  }

  /// Moves the value [seconds] on. Returns whether it is still moving.
  bool step(double seconds) {
    if (seconds > 0) {
      final motion = SpringSimulation(_spring, value, _target, velocity);
      value = motion.x(seconds);
      velocity = motion.dx(seconds);
    }
    if (_hasSettled) {
      value = _target;
      velocity = 0;
      return false;
    }
    return true;
  }

  bool get _hasSettled =>
      (value - _target).abs() < 0.0008 && velocity.abs() < 0.016;
}
