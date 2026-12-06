import 'package:flutter/widgets.dart';

/// The few colours of the playground.
const paper = Color(0xFFF3F2EE);
const night = Color(0xFF101116);
const ink = Color(0xFF15161A);
const inkOnNight = Color(0xFFF1F0EA);
const quiet = Color(0xFF85868D);

/// The one accent: whatever is on, filled or selected.
const accent = Color(0xFF3046C0);

/// The grey of a `LiquidGlassSlider`'s track past its thumb.
const sliderTrack = Color(0xFFD3D5DB);

/// A soft sweep of pastels, from violet through pink and peach to sky blue.
const aurora = LinearGradient(
  colors: [
    Color(0xFFB9B4FF),
    Color(0xFFC9A8FF),
    Color(0xFFFFB3D1),
    Color(0xFFFFD8B5),
    Color(0xFFBBD6FF),
  ],
  stops: [0, 0.22, 0.5, 0.78, 1],
);
