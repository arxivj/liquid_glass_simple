import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'frame_loop.dart';
import 'spring_value.dart';

/// A finger resting on a pane of glass.
@immutable
class TouchOnGlass {
  const TouchOnGlass({required this.where, required this.glow});

  static const none = TouchOnGlass(where: Offset(0.5, 0.5), glow: 0);

  /// Where on the pane, as a share of its width and height: (0, 0) is the
  /// top left corner, (1, 1) the bottom right.
  final Offset where;

  /// How brightly the glass glows: 0 untouched, 1 held.
  final double glow;
}

/// Makes glass react to a finger the way something soft would.
///
/// Pressed, it swells and lights up where it is touched. Pulled, it leans
/// after the finger as far as a short leash lets it, stretching along the
/// pull. Let go, it wobbles back.
class FingerResponse extends StatefulWidget {
  const FingerResponse({
    super.key,
    required this.glassBuilder,
    this.onTap,
    this.semanticLabel,
  });

  /// Builds the glass. It is handed the touch so it can light up under it.
  final Widget Function(ValueListenable<TouchOnGlass> touch) glassBuilder;

  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  State<FingerResponse> createState() => _FingerResponseState();
}

class _FingerResponseState extends State<FingerResponse>
    with SingleTickerProviderStateMixin {
  /// A press adds about this many pixels all round, whatever the size of the
  /// glass: a small button swells visibly, a long bar only a little.
  static const _swellInPixels = 9.0;

  /// The furthest the glass leans after a finger.
  static const _leash = 22.0;

  /// How much longer the glass gets along a pull, and how much thinner
  /// across it, for a given lean.
  static const _stretchAlongPull = 0.9;
  static const _thinningAcrossPull = 0.45;

  final _press = SpringValue(0); // 0 at rest, 1 held
  final _glow = SpringValue(0);
  final _leanX = SpringValue(0);
  final _leanY = SpringValue(0);

  late final FrameLoop _frames;
  final _touch = ValueNotifier(TouchOnGlass.none);
  final _pose = ValueNotifier(Matrix4.identity());

  int? _finger;
  Offset _fingerLandedAt = Offset.zero;
  Offset _fingerOnGlass = const Offset(0.5, 0.5);
  Size _sizeAtRest = Size.zero;

  @override
  void initState() {
    super.initState();
    // Made here and not on first use: a ticker cannot be created while the
    // widget is being taken down, which is when an unused one would be.
    _frames = FrameLoop(vsync: this, onFrame: _moveOn);
  }

  @override
  void dispose() {
    _frames.dispose();
    _touch.dispose();
    _pose.dispose();
    super.dispose();
  }

  // ---- The finger ---------------------------------------------------------

  void _fingerDown(PointerDownEvent event) {
    if (_finger != null) return;
    _finger = event.pointer;
    _fingerLandedAt = event.position;
    _press.aim(1, SpringValue.quick);
    _glow.aim(1, SpringValue.quick);
    _noteWhereFingerIs(event);
    _frames.wake();
  }

  void _fingerMoved(PointerMoveEvent event) {
    if (event.pointer != _finger) return;
    final pull = event.position - _fingerLandedAt;
    _leanX.aim(_onLeash(pull.dx), SpringValue.following);
    _leanY.aim(_onLeash(pull.dy), SpringValue.following);
    _noteWhereFingerIs(event);
    _frames.wake();
  }

  void _fingerLifted(PointerEvent event) {
    if (event.pointer != _finger) return;
    _finger = null;
    _press.aim(0, SpringValue.wobbly);
    _glow.aim(0, SpringValue.fading);
    _leanX.aim(0, SpringValue.wobbly);
    _leanY.aim(0, SpringValue.wobbly);
    _frames.wake();
  }

  void _noteWhereFingerIs(PointerEvent event) {
    final size = _sizeAtRest = context.size ?? Size.zero;
    if (size.isEmpty) return;
    _fingerOnGlass = Offset(
      (event.localPosition.dx / size.width).clamp(0.0, 1.0),
      (event.localPosition.dy / size.height).clamp(0.0, 1.0),
    );
  }

  /// A pull, shortened: the further the finger goes, the less of it the
  /// glass follows, and never past the leash.
  static double _onLeash(double pull) =>
      pull.sign * _leash * (1 - 1 / (pull.abs() * 0.55 / _leash + 1));

  // ---- The glass ----------------------------------------------------------

  /// Moves the springs on and shows the result. Returns whether any of them
  /// is still moving.
  bool _moveOn(double seconds) {
    final stillMoving = [
      _press.step(seconds),
      _glow.step(seconds),
      _leanX.step(seconds),
      _leanY.step(seconds),
    ].contains(true);
    _touch.value = TouchOnGlass(
      where: _fingerOnGlass,
      glow: _glow.value.clamp(0.0, 1.0),
    );
    _pose.value = _currentPose();
    return stillMoving;
  }

  /// Where the glass is and how it is stretched right now.
  Matrix4 _currentPose() {
    final size = _sizeAtRest;
    if (size.isEmpty) return Matrix4.identity();
    final swell =
        1 +
        _press.value * _swellInPixels / math.sqrt(size.width * size.height + 1);
    // Leaning sideways makes the glass wider and a little shorter; leaning
    // up or down, taller and a little narrower.
    final pulledAcross =
        _leanX.value.abs() / (size.width + 90) * _stretchAlongPull;
    final pulledDown =
        _leanY.value.abs() / (size.height + 90) * _stretchAlongPull;
    return Matrix4.translationValues(_leanX.value, _leanY.value, 0) *
        Matrix4.diagonal3Values(
          swell * (1 + pulledAcross - pulledDown * _thinningAcrossPull),
          swell * (1 + pulledDown - pulledAcross * _thinningAcrossPull),
          1,
        );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: widget.onTap != null,
    label: widget.semanticLabel,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: Listener(
        // The glass takes a touch wherever it lands, not only on a child
        // that would take it anyway.
        behavior: HitTestBehavior.opaque,
        onPointerDown: _fingerDown,
        onPointerMove: _fingerMoved,
        onPointerUp: _fingerLifted,
        onPointerCancel: _fingerLifted,
        child: ValueListenableBuilder(
          valueListenable: _pose,
          builder:
              (context, pose, glass) => Transform(
                alignment: Alignment.center,
                transform: pose,
                child: glass,
              ),
          child: widget.glassBuilder(_touch),
        ),
      ),
    ),
  );
}
