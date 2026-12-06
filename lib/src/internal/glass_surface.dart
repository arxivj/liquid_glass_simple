import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../liquid_glass_settings.dart';
import 'finger_response.dart';
import 'glass_outline.dart';
import 'glass_shader.dart';

/// One pane of glass: it paints the glass over whatever was painted before
/// it, and then its child on top.
class GlassSurface extends SingleChildRenderObjectWidget {
  const GlassSurface({
    super.key,
    required this.settings,
    required this.radius,
    required this.sharesBackdrop,
    this.outline,
    this.touch,
    super.child,
  });

  final LiquidGlassSettings settings;

  /// The corner radius of a pane that is simply the widget's own box.
  final double radius;

  /// The outline of the glass, in the widget's own coordinates, when it is
  /// not simply the widget's box: a bar that swells past its box, or a bar
  /// and a button that melt together.
  final GlassOutline? outline;

  /// Whether the pane reads the copy of the screen that the nearest
  /// [BackdropGroup] took, instead of taking one of its own.
  final bool sharesBackdrop;

  /// The finger on the pane, if the pane reacts to touch.
  final ValueListenable<TouchOnGlass>? touch;

  BackdropKey? _sharedBackdrop(BuildContext context) =>
      sharesBackdrop ? BackdropGroup.of(context)?.backdropKey : null;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderGlassSurface(
    settings: settings,
    radius: radius,
    outline: outline,
    devicePixelRatio: View.of(context).devicePixelRatio,
    sharedBackdrop: _sharedBackdrop(context),
    touch: touch,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderGlassSurface renderObject,
  ) =>
      renderObject
        ..settings = settings
        ..radius = radius
        ..outline = outline
        ..devicePixelRatio = View.of(context).devicePixelRatio
        ..sharedBackdrop = _sharedBackdrop(context)
        ..touch = touch;
}

class RenderGlassSurface extends RenderProxyBox {
  RenderGlassSurface({
    required LiquidGlassSettings settings,
    required double radius,
    required double devicePixelRatio,
    GlassOutline? outline,
    BackdropKey? sharedBackdrop,
    ValueListenable<TouchOnGlass>? touch,
  }) : _settings = settings,
       _radius = radius,
       _devicePixelRatio = devicePixelRatio,
       _outline = outline,
       _sharedBackdrop = sharedBackdrop,
       _touch = touch;

  // ---- What the pane is given ---------------------------------------------

  LiquidGlassSettings _settings;
  set settings(LiquidGlassSettings value) {
    if (value == _settings) return;
    _settings = value;
    markNeedsPaint();
  }

  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  /// Null for a pane that is simply this box.
  GlassOutline? _outline;
  set outline(GlassOutline? value) {
    if (value == _outline) return;
    _outline = value;
    markNeedsPaint();
  }

  double _devicePixelRatio;
  set devicePixelRatio(double value) {
    if (value == _devicePixelRatio) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  BackdropKey? _sharedBackdrop;
  set sharedBackdrop(BackdropKey? value) {
    if (value == _sharedBackdrop) return;
    _sharedBackdrop = value;
    markNeedsPaint();
  }

  ValueListenable<TouchOnGlass>? _touch;
  set touch(ValueListenable<TouchOnGlass>? value) {
    if (identical(value, _touch)) return;
    if (attached) {
      _touch?.removeListener(markNeedsPaint);
      value?.addListener(markNeedsPaint);
    }
    _touch = value;
    markNeedsPaint();
  }

  // ---- What the pane keeps ------------------------------------------------

  ui.FragmentShader? _shader;
  final _backdropLayer = LayerHandle<BackdropFilterLayer>();

  @override
  bool get alwaysNeedsCompositing => true;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    GlassShader.isReady.addListener(markNeedsPaint);
    _touch?.addListener(markNeedsPaint);
    GlassShader.load();
  }

  @override
  void detach() {
    GlassShader.isReady.removeListener(markNeedsPaint);
    _touch?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void dispose() {
    _backdropLayer.layer = null;
    _shader?.dispose();
    super.dispose();
  }

  // ---- Painting -----------------------------------------------------------

  /// The outline of the glass: the one it was given, or else its own box
  /// with rounded corners. A radius of more than half the shorter side asks
  /// for a capsule.
  GlassOutline get _outlineOrOwnBox =>
      _outline ??
      GlassOutline(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(
            math.min(_radius, math.min(size.width, size.height) / 2),
          ),
        ),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.isEmpty) return;
    final outline = _outlineOrOwnBox;
    final onCanvas = outline.shift(offset);
    _paintShadow(context.canvas, onCanvas);
    _paintHairline(context.canvas, onCanvas);

    final shader = _freshShader();
    final filter = shader == null ? _plainFrost : _refraction(shader, outline);
    final content = shader == null ? _paintVeilThenChild : super.paint;

    void paintGlass(PaintingContext context, Offset offset) {
      final backdrop = _backdropLayer.layer ??= BackdropFilterLayer();
      backdrop
        ..filter = filter
        ..backdropKey = _sharedBackdrop;
      context.pushLayer(backdrop, content, offset);
    }

    // The glass is clipped to its outline, not to its box. Under a
    // BackdropGroup the copy of the screen is older than this pane's own
    // shadow, so repainting the corners of the box from that copy would wipe
    // the shadow off them.
    if (outline.hasPartner) {
      // The shader draws the edge of a melted shape itself, so the clip
      // stands a pixel clear of it.
      layer = context.pushClipPath(
        true,
        offset,
        outline.bounds.inflate(1),
        outline.toPath(grownBy: 1 / _devicePixelRatio),
        paintGlass,
        oldLayer: layer is ClipPathLayer ? layer as ClipPathLayer : null,
      );
    } else {
      layer = context.pushClipRRect(
        true,
        offset,
        outline.bounds,
        outline.body,
        paintGlass,
        oldLayer: layer is ClipRRectLayer ? layer as ClipRRectLayer : null,
      );
    }
  }

  /// A shader for this paint alone.
  ///
  /// On older versions of Flutter, two filters made from the same shader
  /// object count as the same filter, whatever numbers the shader holds, and
  /// a layer that is handed "the same" filter goes on drawing the old one.
  /// The glass would then stay as it was first painted while it swells and
  /// moves. A new shader object for every paint makes every filter a new one.
  ui.FragmentShader? _freshShader() {
    _shader?.dispose();
    return _shader = GlassShader.create();
  }

  /// The glass proper: the shader, told where this glass is on screen.
  ui.ImageFilter _refraction(ui.FragmentShader shader, GlassOutline outline) {
    final toScreen = getTransformTo(null);
    _rememberPlace(toScreen);
    ShapeOnScreen onScreen(RRect shape) => ShapeOnScreen.measure(
      shape: shape,
      toScreen: toScreen,
      devicePixelRatio: _devicePixelRatio,
    );
    final touch = _touch?.value ?? TouchOnGlass.none;
    final bodySize = outline.body.outerRect.size;
    final finger = Offset(
      touch.where.dx * bodySize.width,
      touch.where.dy * bodySize.height,
    );
    return refractionFilter(
      shader,
      body: onScreen(outline.body),
      partner: outline.hasPartner ? onScreen(outline.partner!) : null,
      meld: outline.meld,
      softensOwnEdge: outline.hasPartner,
      settings: _settings,
      fingerAt: outline.body.outerRect.topLeft + finger,
      fingerGlow: touch.glow,
      fingerGlowReach: glowReach(finger, bodySize),
    );
  }

  /// What glass falls back to without the shader: a blur under its veil.
  static final _plainFrost = ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14);

  void _paintVeilThenChild(PaintingContext context, Offset offset) {
    final veil = math.max(_settings.veil, 0.5);
    context.canvas.drawRect(
      offset & size,
      Paint()..color = _settings.tint.withValues(alpha: veil),
    );
    super.paint(context, offset);
  }

  /// The shadow, painted only outside the glass: under clear glass it would
  /// show through as a grey body.
  void _paintShadow(Canvas canvas, GlassOutline outline) {
    final settings = _settings;
    if (settings.shadowColor.a == 0) return;
    final reach = settings.shadowBlur * 2 + settings.shadowOffset.distance + 2;
    final shadow =
        Paint()
          ..color = settings.shadowColor
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            Shadow.convertRadiusToSigma(settings.shadowBlur),
          );
    canvas
      ..save()
      ..clipPath(outline.outsideWithin(outline.bounds.inflate(reach)));
    for (final shape in outline.shapes) {
      canvas.drawRRect(shape.shift(settings.shadowOffset), shadow);
    }
    canvas.restore();
  }

  void _paintHairline(Canvas canvas, GlassOutline outline) {
    if (_settings.outline.a == 0) return;
    final hairline =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = _settings.outline;
    for (final shape in outline.shapes) {
      canvas.drawRRect(shape.inflate(0.5), hairline);
    }
  }

  // ---- Keeping up with a pane that is moved without being repainted --------
  //
  // The shader is told the pane's place on the screen. When an ancestor
  // slides the pane without repainting it (a scrolling list, a page
  // transition), that place goes stale. So after every frame the pane checks
  // whether it has moved, and for as long as it keeps moving it repaints on
  // every frame.

  Matrix4? _paintedAt;
  bool _movedSinceLastPaint = false;
  bool _isWatching = false;

  void _rememberPlace(Matrix4 toScreen) {
    _movedSinceLastPaint = _paintedAt != null && toScreen != _paintedAt;
    _paintedAt = toScreen;
    _watchNextFrame();
  }

  void _watchNextFrame() {
    if (_isWatching) return;
    _isWatching = true;
    SchedulerBinding.instance.addPostFrameCallback(_repaintIfMoving);
  }

  void _repaintIfMoving(Duration _) {
    _isWatching = false;
    if (!attached || _paintedAt == null) return;
    final hasMovedSincePaint = getTransformTo(null) != _paintedAt;
    if (hasMovedSincePaint || _movedSinceLastPaint) {
      markNeedsPaint();
    } else {
      _watchNextFrame();
    }
  }
}
