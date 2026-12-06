import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../liquid_glass_settings.dart';
import 'rim_optics.dart';

/// The fragment shader that draws glass (`shaders/liquid_glass.frag`), loaded
/// once for the whole app.
abstract final class GlassShader {
  static ui.FragmentProgram? _program;
  static Future<void>? _loading;

  /// Turns true when the shader has arrived, so glass already on screen can
  /// repaint with it.
  static final isReady = ValueNotifier<bool>(false);

  /// False where the engine cannot run a shader over the picture behind a
  /// widget (Skia, the web). Glass is then drawn as a blur under its veil.
  static bool get isSupported => ui.ImageFilter.isShaderFilterSupported;

  static Future<void> load() => _loading ??= _load();

  static Future<void> _load() async {
    if (!isSupported) return;
    _program = await ui.FragmentProgram.fromAsset(
      'packages/liquid_glass_simple/shaders/liquid_glass.frag',
    );
    isReady.value = true;
  }

  /// A shader for one pane to keep. Null until [isReady].
  static ui.FragmentShader? create() => _program?.fragmentShader();
}

/// Where a rounded rectangle of glass is on screen, in the pixels the shader
/// works in.
@immutable
class ShapeOnScreen {
  const ShapeOnScreen({
    required this.centre,
    required this.halfSize,
    required this.cornerRadius,
    required this.pixelsPerUnit,
    required this.toScreenPixels,
  });

  /// Measures [shape], given in the coordinates of a render object that
  /// [toScreen] places on the screen.
  factory ShapeOnScreen.measure({
    required RRect shape,
    required Matrix4 toScreen,
    required double devicePixelRatio,
  }) {
    final toScreenPixels =
        Matrix4.diagonal3Values(devicePixelRatio, devicePixelRatio, 1) *
        toScreen;
    // How long one logical pixel is on screen, along each axis. The two
    // differ while the glass is stretched.
    final m = toScreenPixels.storage;
    final across = math.sqrt(m[0] * m[0] + m[1] * m[1]);
    final down = math.sqrt(m[4] * m[4] + m[5] * m[5]);
    final pixelsPerUnit = math.min(across, down);
    return ShapeOnScreen(
      centre: MatrixUtils.transformPoint(toScreenPixels, shape.center),
      halfSize: Size(shape.width / 2 * across, shape.height / 2 * down),
      cornerRadius: shape.tlRadiusX * pixelsPerUnit,
      pixelsPerUnit: pixelsPerUnit,
      toScreenPixels: toScreenPixels,
    );
  }

  final Offset centre;
  final Size halfSize;
  final double cornerRadius;

  /// How many screen pixels one logical pixel covers.
  final double pixelsPerUnit;

  final Matrix4 toScreenPixels;

  /// A point given in the render object's coordinates, on screen.
  Offset place(Offset point) =>
      MatrixUtils.transformPoint(toScreenPixels, point);
}

/// Hands the shader everything it needs to draw one piece of glass, and
/// returns it as a filter over the picture behind.
///
/// The uniforms are written in the order `liquid_glass.frag` declares them.
ui.ImageFilter refractionFilter(
  ui.FragmentShader shader, {
  required ShapeOnScreen body,
  required ShapeOnScreen? partner,
  required double meld,
  required bool softensOwnEdge,
  required LiquidGlassSettings settings,
  required Offset fingerAt,
  required double fingerGlow,
  required double fingerGlowReach,
}) {
  final scale = body.pixelsPerUnit;
  final rim =
      RimOptics(
        // A rim wider than the corner would bend across the corner's centre.
        width: math.min(settings.rimWidth * scale, body.cornerRadius),
        depth: settings.depth * scale,
        curve: settings.curve,
        refractiveIndex: math.max(settings.refractiveIndex, 1.0001),
      ).withoutCrossing();
  final tint = settings.tint;
  final finger = body.place(fingerAt);

  _UniformWriter(shader)
    // uPane
    ..write(
      body.centre.dx,
      body.centre.dy,
      body.halfSize.width,
      body.halfSize.height,
    )
    // uRim
    ..write(body.cornerRadius, rim.width, rim.depth, rim.curve)
    // uLens
    ..write(
      rim.refractiveIndex,
      settings.zoom,
      settings.dispersion,
      settings.frost * scale,
    )
    // uBody
    ..write(tint.r, tint.g, tint.b, settings.veil * tint.a)
    // uFinish
    ..write(
      settings.veilAdapt,
      settings.saturation,
      settings.rimLight,
      settings.rimLightWidth * scale,
    )
    // uLight
    ..write(
      math.cos(settings.lightAngle),
      math.sin(settings.lightAngle),
      settings.innerGlow,
      0,
    )
    // uTouch
    ..write(
      finger.dx,
      finger.dy,
      fingerGlow * _brightestGlow,
      fingerGlowReach * scale,
    )
    // uPartner
    ..write(
      partner?.centre.dx ?? 0,
      partner?.centre.dy ?? 0,
      partner?.halfSize.width ?? 0,
      partner?.halfSize.height ?? 0,
    )
    // uMeld
    ..write(
      partner?.cornerRadius ?? 0,
      meld * scale,
      softensOwnEdge ? 1 : 0,
      0,
    );
  return ui.ImageFilter.shader(shader);
}

/// How much light a held finger adds at its brightest.
const _brightestGlow = 0.22;

/// The glow under a finger fades out by the time it reaches the nearest
/// corner of the glass, but never sooner than a fingertip's width.
double glowReach(Offset finger, Size glassSize) => math.max(
  Offset(
    math.min(finger.dx, glassSize.width - finger.dx),
    math.min(finger.dy, glassSize.height - finger.dy),
  ).distance,
  28,
);

/// Fills in a shader's `vec4` uniforms one after another.
class _UniformWriter {
  _UniformWriter(this._shader);

  final ui.FragmentShader _shader;

  /// The first two floats are `uSize`, which the engine fills in.
  int _next = 2;

  void write(double x, double y, double z, double w) {
    _shader
      ..setFloat(_next, x)
      ..setFloat(_next + 1, y)
      ..setFloat(_next + 2, z)
      ..setFloat(_next + 3, w);
    _next += 4;
  }
}
