import 'package:flutter/physics.dart';

import 'spring_value.dart';

/// Where the lens of a tab bar is, and how it gets from one tab to another.
///
/// Positions are counted in tabs: 0 is the middle of the first tab, 1 the
/// middle of the second.
///
/// The lens is two edges, each on a spring of its own. The edge facing the
/// way the lens is going runs ahead and the other trails, so the lens
/// stretches as it sets off. The trailing edge is the looser of the two, so
/// it arrives late and overshoots, and the lens is squeezed for a moment as
/// it lands.
class LensMotion {
  LensMotion({required double onTab})
    : _leftEdge = SpringValue(onTab - 0.5),
      _rightEdge = SpringValue(onTab + 0.5);

  /// From tab to tab: unhurried, so the lens is seen to flow there however
  /// far it has to go.
  static final _travelling = _EdgeSprings(
    leading: SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 190,
      ratio: 0.86,
    ),
    trailing: SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 105,
      ratio: 0.62,
    ),
  );

  /// Under a finger: close behind it.
  static final _clinging = _EdgeSprings(
    leading: SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 1100,
      ratio: 0.95,
    ),
    trailing: SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 430,
      ratio: 0.7,
    ),
  );

  /// How near the lens has to be to count as having reached a finger.
  static const _withinReach = 0.2;

  final SpringValue _leftEdge;
  final SpringValue _rightEdge;

  /// The finger on the bar, if there is one, and whether the lens has caught
  /// up with it. A press far from the lens does not snatch the lens over: it
  /// travels there first, and clings to the finger once it has arrived.
  double? _finger;
  bool _hasCaughtFinger = false;

  double get centre => (_leftEdge.value + _rightEdge.value) / 2;

  /// The width of the lens as a share of its width at rest: more while it
  /// stretches along its way, less while it is squeezed on landing.
  double get widthShare =>
      (_rightEdge.value - _leftEdge.value).clamp(0.72, 1.45);

  /// Its height likewise. Like a drop, it thins as it stretches and bulges
  /// as it is squeezed.
  double get heightShare =>
      widthShare > 1 ? 1 - (widthShare - 1) * 0.5 : 1 + (1 - widthShare) * 0.45;

  double distanceTo(double tab) => (centre - tab).abs();

  /// Sends the lens to [tab] at its own pace.
  void travelTo(double tab) {
    _finger = null;
    _aimAt(tab, _travelling);
  }

  /// A finger has landed on the bar at [tab].
  void fingerDown(double tab) {
    _hasCaughtFinger = distanceTo(tab) < _withinReach;
    fingerMoved(tab);
  }

  /// The finger on the bar is now at [tab].
  void fingerMoved(double tab) {
    _finger = tab;
    _aimAt(tab, _hasCaughtFinger ? _clinging : _travelling);
  }

  /// Moves the lens [seconds] on. Returns whether it is still moving.
  bool step(double seconds) {
    final edgesMoving = [
      _leftEdge.step(seconds),
      _rightEdge.step(seconds),
    ].contains(true);
    return _catchFingerIfReached() || edgesMoving;
  }

  bool _catchFingerIfReached() {
    final finger = _finger;
    if (finger == null || _hasCaughtFinger) return false;
    if (distanceTo(finger) >= _withinReach) return false;
    _hasCaughtFinger = true;
    _aimAt(finger, _clinging);
    return true;
  }

  void _aimAt(double tab, _EdgeSprings springs) {
    final goingRight = tab >= centre;
    _rightEdge.aim(tab + 0.5, goingRight ? springs.leading : springs.trailing);
    _leftEdge.aim(tab - 0.5, goingRight ? springs.trailing : springs.leading);
  }
}

/// The springs of the two edges of the lens: the one in front and the one
/// behind.
class _EdgeSprings {
  const _EdgeSprings({required this.leading, required this.trailing});
  final SpringDescription leading;
  final SpringDescription trailing;
}
