import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'palette.dart';

/// A small panel of sliders that change the glass while you watch it.
///
/// It is compact so that it fits at the head of the page, over the title,
/// and leaves the glass it changes in view.
class TuningPanel extends StatelessWidget {
  const TuningPanel({super.key, required this.glass, required this.onChanged});

  final LiquidGlassSettings glass;
  final ValueChanged<LiquidGlassSettings> onChanged;

  /// The panel is glass too, with enough veil to read its labels whatever
  /// the sliders say.
  static const _leastVeil = 0.82;

  @override
  Widget build(BuildContext context) {
    final dials = [
      _Dial(
        name: 'Rim',
        value: glass.rimWidth,
        max: 31,
        onChanged: (value) => onChanged(glass.copyWith(rimWidth: value)),
      ),
      _Dial(
        name: 'Depth',
        value: glass.depth,
        max: 60,
        onChanged: (value) => onChanged(glass.copyWith(depth: value)),
      ),
      _Dial(
        name: 'Curve',
        value: glass.curve,
        min: 1.2,
        max: 8,
        onChanged: (value) => onChanged(glass.copyWith(curve: value)),
      ),
      _Dial(
        name: 'Frost',
        value: glass.frost,
        max: 12,
        onChanged: (value) => onChanged(glass.copyWith(frost: value)),
      ),
      _Dial(
        name: 'Veil',
        value: glass.veil,
        max: 0.9,
        onChanged: (value) => onChanged(glass.copyWith(veil: value)),
      ),
      _Dial(
        name: 'Split',
        value: glass.dispersion,
        max: 0.5,
        onChanged: (value) => onChanged(glass.copyWith(dispersion: value)),
      ),
    ];
    return LiquidGlass(
      radius: 24,
      // The panel may lie over other glass and should show it, so it reads
      // the screen for itself.
      grouped: false,
      settings: glass.copyWith(veil: math.max(glass.veil, _leastVeil)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        // Two dials to a row.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var left = 0; left < dials.length; left += 2)
              Row(
                children: [
                  Expanded(child: dials[left]),
                  const SizedBox(width: 16),
                  Expanded(child: dials[left + 1]),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One setting: its name and its value in figures, over a slider.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.name,
    required this.value,
    required this.max,
    required this.onChanged,
    this.min = 0,
  });

  final String name;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  /// The slider wears the colours of `LiquidGlassSlider`: the accent up to
  /// the thumb, grey past it, a white thumb.
  static final _sliderTheme = SliderThemeData(
    trackHeight: 4,
    activeTrackColor: accent,
    inactiveTrackColor: sliderTrack,
    thumbColor: Colors.white,
    thumbShape: const RoundSliderThumbShape(
      enabledThumbRadius: 8,
      elevation: 2,
      pressedElevation: 3,
    ),
    overlayShape: SliderComponentShape.noOverlay,
  );

  @override
  Widget build(BuildContext context) {
    // Small ranges need a second decimal to show a change at all.
    final figures = value.toStringAsFixed(max <= 1 ? 2 : 1);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(name, style: const TextStyle(fontSize: 12.5, color: ink)),
            Text(figures, style: const TextStyle(fontSize: 12, color: quiet)),
          ],
        ),
        SizedBox(
          height: 20,
          child: SliderTheme(
            data: _sliderTheme,
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
