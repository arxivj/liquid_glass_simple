import 'package:flutter/widgets.dart';

import 'internal/glass_thumb.dart';

/// A switch whose thumb turns into a lens while you hold it.
///
/// ```dart
/// LiquidGlassSwitch(
///   value: isOn,
///   onChanged: (value) => setState(() => isOn = value),
/// )
/// ```
///
/// Tap it to flip it. You can also drag the thumb across, and it settles on
/// whichever side it's closer to when you let go.
class LiquidGlassSwitch extends StatefulWidget {
  const LiquidGlassSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor = const Color(0xFF3046C0),
    this.trackColor = const Color(0xFFB7B9C1),
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /// The colour of the track when the switch is on, and when it is off.
  final Color activeColor;
  final Color trackColor;

  @override
  State<LiquidGlassSwitch> createState() => _LiquidGlassSwitchState();
}

class _LiquidGlassSwitchState extends State<LiquidGlassSwitch> {
  static const _track = Size(64, 28);
  static const _thumbMargin = 2.0;

  /// Tall enough to press comfortably, though the track is slimmer.
  static const _touchHeight = 44.0;

  /// How far the thumb travels from off to on.
  static final _thumbTravel =
      _track.width - GlassThumb.size.width - _thumbMargin * 2;

  bool _isHeld = false;

  /// Where a dragging finger has the thumb, from 0 (off) to 1 (on). Null
  /// when it is not being dragged.
  double? _draggedTo;

  /// Where the thumb is: under the finger while dragged, otherwise at the
  /// end its value says.
  double get _thumbPosition => _draggedTo ?? (widget.value ? 1 : 0);

  void _flip() {
    setState(() => _isHeld = false);
    widget.onChanged(!widget.value);
  }

  void _dragStarted(DragStartDetails _) => setState(() {
    _isHeld = true;
    _draggedTo = _thumbPosition;
  });

  void _dragged(DragUpdateDetails details) => setState(() {
    final moved = details.delta.dx / _thumbTravel;
    _draggedTo = (_draggedTo! + moved).clamp(0.0, 1.0);
  });

  void _dragEnded(DragEndDetails _) {
    final endsOn = _draggedTo! > 0.5;
    setState(() {
      _isHeld = false;
      _draggedTo = null;
    });
    if (endsOn != widget.value) widget.onChanged(endsOn);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: widget.value,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isHeld = true),
      onTapCancel: () => setState(() => _isHeld = false),
      onTap: _flip,
      onHorizontalDragStart: _dragStarted,
      onHorizontalDragUpdate: _dragged,
      onHorizontalDragEnd: _dragEnded,
      child: SizedBox(
        width: _track.width,
        height: _touchHeight,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _track.width,
              height: _track.height,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: Color.lerp(
                  widget.trackColor,
                  widget.activeColor,
                  _thumbPosition,
                ),
              ),
            ),
            AnimatedAlign(
              // Under a finger the thumb is where the finger is. Let go, and
              // it slides the rest of the way.
              duration:
                  _draggedTo == null
                      ? const Duration(milliseconds: 260)
                      : Duration.zero,
              curve: Curves.easeOutCubic,
              alignment: Alignment(_thumbPosition * 2 - 1, 0),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: _thumbMargin),
                child: GlassThumb(isHeld: _isHeld),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
