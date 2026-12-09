import 'package:flutter/widgets.dart';

import 'internal/glass_thumb.dart';
import 'internal/glass_touch.dart';

/// A slider whose thumb turns into a lens while you hold it.
///
/// ```dart
/// LiquidGlassSlider(
///   value: volume,
///   onChanged: (value) => setState(() => volume = value),
/// )
/// ```
///
/// [value] goes from 0 to 1 unless you set [min] and [max]. Press anywhere
/// on the slider and the thumb jumps to your finger.
///
/// In a scrolling list, a drag up or down on the slider scrolls the list and
/// leaves the value alone.
class LiquidGlassSlider extends StatefulWidget {
  const LiquidGlassSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.activeColor = const Color(0xFF3046C0),
    this.trackColor = const Color(0xFFD3D5DB),
  }) : assert(max > min);

  /// Between [min] and [max].
  final double value;
  final ValueChanged<double> onChanged;

  /// The values at the left and the right end of the track.
  final double min;
  final double max;

  /// The colour of the track up to the thumb, and past it.
  final Color activeColor;
  final Color trackColor;

  @override
  State<LiquidGlassSlider> createState() => _LiquidGlassSliderState();
}

class _LiquidGlassSliderState extends State<LiquidGlassSlider> {
  static const _trackHeight = 6.0;

  /// Tall enough to press comfortably, though the track is slimmer.
  static const _touchHeight = 44.0;

  /// A tap or a drag along the track sets the value, so neither scrolls a
  /// list the slider is in. A drag up or down is left for the list.
  static const _gesturesOfTheSlider = {
    GlassGesture.tap,
    GlassGesture.horizontalDrag,
  };

  bool _isHeld = false;

  /// Where on the slider the finger is.
  Offset _fingerAt = Offset.zero;

  /// Whether the finger is the slider's own. Until it is, it may be about to
  /// scroll a list, and the thumb waits.
  bool _fingerIsOurs = false;

  /// How far the thumb's left edge can run along the track.
  double _thumbTravel = 0;

  /// Where the thumb is along the track, from 0 at the left end to 1 at the
  /// right.
  double get _fraction =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  // ---- A finger on the slider -----------------------------------------------

  void _fingerDown(PointerDownEvent event) {
    _fingerAt = event.localPosition;
    _fingerIsOurs = false;
    setState(() => _isHeld = true);
  }

  void _fingerClaimed() {
    _fingerIsOurs = true;
    _bringThumbToFinger();
  }

  void _fingerMoved(PointerMoveEvent event) {
    _fingerAt = event.localPosition;
    if (_fingerIsOurs) _bringThumbToFinger();
  }

  /// The finger is gone: lifted, or taken by a list that began to scroll.
  void _fingerGone() => setState(() => _isHeld = false);

  /// The thumb goes where the finger is: its middle under the finger.
  void _bringThumbToFinger() {
    final middleOfThumb = GlassThumb.size.width / 2;
    final fraction = ((_fingerAt.dx - middleOfThumb) / _thumbTravel).clamp(
      0.0,
      1.0,
    );
    widget.onChanged(widget.min + fraction * (widget.max - widget.min));
  }

  // ---- The picture ----------------------------------------------------------

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final thumbWidth = GlassThumb.size.width;
      _thumbTravel = constraints.maxWidth - thumbWidth;

      return Semantics(
        slider: true,
        value: '${(_fraction * 100).round()}%',
        child: GlassTouch(
          keeps: _gesturesOfTheSlider,
          onDown: _fingerDown,
          onClaimed: _fingerClaimed,
          onMove: _fingerMoved,
          onUp: (_) => _fingerGone(),
          onCancel: _fingerGone,
          child: SizedBox(
            height: _touchHeight,
            child: Stack(
              alignment: Alignment.centerLeft,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  child: _Track(color: widget.trackColor),
                ),
                Positioned(
                  left: 0,
                  // Up to the middle of the thumb.
                  width: thumbWidth / 2 + _fraction * _thumbTravel,
                  child: _Track(color: widget.activeColor),
                ),
                Positioned(
                  left: _fraction * _thumbTravel,
                  child: GlassThumb(isHeld: _isHeld),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Track extends StatelessWidget {
  const _Track({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _LiquidGlassSliderState._trackHeight,
    child: DecoratedBox(
      decoration: ShapeDecoration(shape: const StadiumBorder(), color: color),
    ),
  );
}
