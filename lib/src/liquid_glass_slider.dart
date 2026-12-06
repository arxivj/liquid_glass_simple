import 'package:flutter/widgets.dart';

import 'internal/glass_thumb.dart';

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

  bool _isHeld = false;

  /// Where the thumb is along the track, from 0 at the left end to 1 at the
  /// right.
  double get _fraction =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final thumbWidth = GlassThumb.size.width;
      // The thumb's left edge runs from 0 to this.
      final thumbTravel = constraints.maxWidth - thumbWidth;

      // The thumb goes where the finger is: its middle under the finger.
      void bringThumbTo(Offset finger) {
        final fraction = ((finger.dx - thumbWidth / 2) / thumbTravel).clamp(
          0.0,
          1.0,
        );
        widget.onChanged(widget.min + fraction * (widget.max - widget.min));
      }

      return Semantics(
        slider: true,
        value: '${(_fraction * 100).round()}%',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragDown: (details) {
            setState(() => _isHeld = true);
            bringThumbTo(details.localPosition);
          },
          onHorizontalDragUpdate:
              (details) => bringThumbTo(details.localPosition),
          onHorizontalDragEnd: (_) => setState(() => _isHeld = false),
          onHorizontalDragCancel: () => setState(() => _isHeld = false),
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
                  width: thumbWidth / 2 + _fraction * thumbTravel,
                  child: _Track(color: widget.activeColor),
                ),
                Positioned(
                  left: _fraction * thumbTravel,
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
