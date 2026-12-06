import 'dart:ui';

import 'package:flutter/foundation.dart';

/// How a piece of glass looks. Lengths are in logical pixels.
///
/// Pick a preset ([regular], [clear], [dark] or [lens]) and override whatever
/// you need with [copyWith].
@immutable
class LiquidGlassSettings {
  const LiquidGlassSettings({
    // The bend
    this.rimWidth = 20,
    this.depth = 34,
    this.curve = 3.6,
    this.refractiveIndex = 1.5,
    this.zoom = 1,
    this.dispersion = 0,
    // The body
    this.frost = 1.2,
    this.tint = const Color(0xFFFFFFFF),
    this.veil = 0.16,
    this.veilAdapt = 0.4,
    this.saturation = 1.25,
    // The light
    this.rimLight = 0.5,
    this.rimLightWidth = 1.1,
    this.innerGlow = 0.04,
    this.lightAngle = -2.2,
    // The shadow
    this.shadowColor = const Color(0x24141830),
    this.shadowBlur = 20,
    this.shadowOffset = const Offset(0, 8),
    this.outline = const Color(0x14141830),
  });

  /// A bar or a button: clear glass that bends strongly at the rim, under a
  /// veil that thickens over dark content.
  static const regular = LiquidGlassSettings();

  /// Nothing but the bend, the rim and the shadow.
  static const clear = LiquidGlassSettings(
    frost: 0,
    veil: 0,
    veilAdapt: 0,
    saturation: 1.1,
  );

  /// A dark body, for a control that should stand apart from light glass.
  static const dark = LiquidGlassSettings(
    tint: Color(0xFF14161F),
    veil: 0.62,
    veilAdapt: -0.25,
    rimLight: 0.32,
    innerGlow: 0.03,
    shadowColor: Color(0x3D141830),
  );

  /// The lens a selection lifts into: clear, deep, a little magnifying.
  static const lens = LiquidGlassSettings(
    rimWidth: 14,
    depth: 56,
    curve: 3.2,
    zoom: 1.14,
    dispersion: 0.08,
    frost: 0.6,
    veil: 0.04,
    veilAdapt: 0,
    saturation: 1.1,
    rimLight: 0.6,
    innerGlow: 0.07,
    shadowColor: Color(0x33141830),
    shadowBlur: 22,
    shadowOffset: Offset(0, 9),
    outline: Color(0x1F141830),
  );

  // ---- The bend -----------------------------------------------------------

  /// How far in from the edge the glass bends what is behind it. Never more
  /// than the corner radius.
  final double rimWidth;

  /// How thick the glass is. Thicker glass bends further.
  final double depth;

  /// The shape of the rim: 2 is a round shoulder; larger values keep the
  /// glass flat for longer and turn sharply at the very edge.
  final double curve;

  /// 1 does not bend at all; 1.5 is window glass.
  final double refractiveIndex;

  /// How much larger everything looks through the glass. 1 is life size.
  final double zoom;

  /// How far red and blue part at the rim, as a share of the bend. 0 is none.
  final double dispersion;

  // ---- The body -----------------------------------------------------------

  /// The radius of the blur under the glass. 0 is perfectly clear.
  final double frost;

  /// The colour of the glass itself.
  final Color tint;

  /// How much of [tint] lies over what is behind, from 0 to 1.
  final double veil;

  /// Extra veil where the content would swallow what sits on the glass.
  /// Positive thickens it over dark content (for light glass), negative over
  /// bright content (for dark glass).
  final double veilAdapt;

  /// How vivid what shows through is. 1 leaves it alone.
  final double saturation;

  // ---- The light ----------------------------------------------------------

  /// How bright the line of light along the rim is.
  final double rimLight;

  /// How wide that line is.
  final double rimLightWidth;

  /// A faint brightening across the whole rim.
  final double innerGlow;

  /// Where the light comes from, as the direction pointing at it, in
  /// radians. The default is the upper left.
  final double lightAngle;

  // ---- The shadow ---------------------------------------------------------

  final Color shadowColor;
  final double shadowBlur;
  final Offset shadowOffset;

  /// A hairline round the glass, so it keeps an edge on a pale page.
  final Color outline;

  /// This glass with nothing left to see. Animating from [flat] to the full
  /// settings makes glass appear in place.
  LiquidGlassSettings get flat => copyWith(
    depth: 0,
    zoom: 1,
    dispersion: 0,
    frost: 0,
    veil: 0,
    veilAdapt: 0,
    saturation: 1,
    rimLight: 0,
    innerGlow: 0,
    shadowColor: shadowColor.withValues(alpha: 0),
    outline: outline.withValues(alpha: 0),
  );

  LiquidGlassSettings copyWith({
    double? rimWidth,
    double? depth,
    double? curve,
    double? refractiveIndex,
    double? zoom,
    double? dispersion,
    double? frost,
    Color? tint,
    double? veil,
    double? veilAdapt,
    double? saturation,
    double? rimLight,
    double? rimLightWidth,
    double? innerGlow,
    double? lightAngle,
    Color? shadowColor,
    double? shadowBlur,
    Offset? shadowOffset,
    Color? outline,
  }) => LiquidGlassSettings(
    rimWidth: rimWidth ?? this.rimWidth,
    depth: depth ?? this.depth,
    curve: curve ?? this.curve,
    refractiveIndex: refractiveIndex ?? this.refractiveIndex,
    zoom: zoom ?? this.zoom,
    dispersion: dispersion ?? this.dispersion,
    frost: frost ?? this.frost,
    tint: tint ?? this.tint,
    veil: veil ?? this.veil,
    veilAdapt: veilAdapt ?? this.veilAdapt,
    saturation: saturation ?? this.saturation,
    rimLight: rimLight ?? this.rimLight,
    rimLightWidth: rimLightWidth ?? this.rimLightWidth,
    innerGlow: innerGlow ?? this.innerGlow,
    lightAngle: lightAngle ?? this.lightAngle,
    shadowColor: shadowColor ?? this.shadowColor,
    shadowBlur: shadowBlur ?? this.shadowBlur,
    shadowOffset: shadowOffset ?? this.shadowOffset,
    outline: outline ?? this.outline,
  );

  /// The glass [amount] of the way from [from] to [to].
  static LiquidGlassSettings lerp(
    LiquidGlassSettings from,
    LiquidGlassSettings to,
    double amount,
  ) {
    if (amount <= 0) return from;
    if (amount >= 1) return to;
    double between(double a, double b) => a + (b - a) * amount;
    return LiquidGlassSettings(
      rimWidth: between(from.rimWidth, to.rimWidth),
      depth: between(from.depth, to.depth),
      curve: between(from.curve, to.curve),
      refractiveIndex: between(from.refractiveIndex, to.refractiveIndex),
      zoom: between(from.zoom, to.zoom),
      dispersion: between(from.dispersion, to.dispersion),
      frost: between(from.frost, to.frost),
      tint: Color.lerp(from.tint, to.tint, amount)!,
      veil: between(from.veil, to.veil),
      veilAdapt: between(from.veilAdapt, to.veilAdapt),
      saturation: between(from.saturation, to.saturation),
      rimLight: between(from.rimLight, to.rimLight),
      rimLightWidth: between(from.rimLightWidth, to.rimLightWidth),
      innerGlow: between(from.innerGlow, to.innerGlow),
      lightAngle: between(from.lightAngle, to.lightAngle),
      shadowColor: Color.lerp(from.shadowColor, to.shadowColor, amount)!,
      shadowBlur: between(from.shadowBlur, to.shadowBlur),
      shadowOffset: Offset.lerp(from.shadowOffset, to.shadowOffset, amount)!,
      outline: Color.lerp(from.outline, to.outline, amount)!,
    );
  }

  List<Object> get _everything => [
    rimWidth,
    depth,
    curve,
    refractiveIndex,
    zoom,
    dispersion,
    frost,
    tint,
    veil,
    veilAdapt,
    saturation,
    rimLight,
    rimLightWidth,
    innerGlow,
    lightAngle,
    shadowColor,
    shadowBlur,
    shadowOffset,
    outline,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiquidGlassSettings &&
          listEquals(other._everything, _everything);

  @override
  int get hashCode => Object.hashAll(_everything);
}
