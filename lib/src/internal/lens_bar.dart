import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../liquid_glass.dart';
import '../liquid_glass_settings.dart';
import 'frame_loop.dart';
import 'glass_outline.dart';
import 'glass_surface.dart';
import 'lens_motion.dart';
import 'spring_value.dart';

/// A glass bar of equal cells, one of them selected.
///
/// This is what a tab bar and a segmented control have in common. At rest
/// the selected cell sits on a quiet pill. Press the bar and the pill lifts
/// into a clear lens while the whole bar swells a little. The lens follows
/// the finger and settles on the nearest cell.
///
/// The bar can have an [accessory]: a round button beside it. The two are
/// one piece of glass. They stand apart at rest, and melt together as the
/// held bar swells towards the button.
class LensBar extends StatefulWidget {
  const LensBar({
    super.key,
    required this.cellCount,
    required this.cellBuilder,
    required this.currentIndex,
    required this.onChanged,
    required this.height,
    required this.settings,
    required this.lensSettings,
    required this.pillColor,
    required this.pillInset,
    this.accessory,
    this.onAccessoryTap,
    this.accessorySemanticLabel,
  }) : assert(cellCount > 1);

  final int cellCount;

  /// Builds what is in a cell. `nearness` is 1 with the lens right on the
  /// cell and 0 with it a whole cell away or more.
  final Widget Function(int index, double nearness) cellBuilder;

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final double height;
  final LiquidGlassSettings settings;
  final LiquidGlassSettings lensSettings;
  final Color pillColor;
  final double pillInset;

  final Widget? accessory;
  final VoidCallback? onAccessoryTap;
  final String? accessorySemanticLabel;

  @override
  State<LensBar> createState() => _LensBarState();
}

class _LensBarState extends State<LensBar> with TickerProviderStateMixin {
  /// How much larger the bar is while it is held.
  static const _swellWhileHeld = 0.052;

  /// A press adds about this many pixels all round the accessory.
  static const _accessorySwellInPixels = 4.5;

  /// The neck between the bar and its accessory is rounded off over this
  /// many pixels, on top of whatever gap is left between them.
  static const _neckSmoothing = 8.0;

  /// A finger that moves less than this has tapped, not dragged.
  static const _dragThreshold = 6.0;

  /// How near its cell the lens has to be before it is lowered again.
  static const _nearEnoughToLower = 0.12;

  late final _lens = LensMotion(onTab: widget.currentIndex.toDouble());
  final _barPress = SpringValue(0); // 0 at rest, 1 held
  final _accessoryPress = SpringValue(0);
  late final FrameLoop _frames;
  final _frame = ValueNotifier<int>(0);

  /// How far the pill has lifted into a lens: 0 the pill, 1 the lens.
  late final AnimationController _lift;
  late final CurvedAnimation _lifted;

  _BarLayout _layout = const _BarLayout.unmeasured();
  late int _selected = widget.currentIndex;

  bool _fingerIsDown = false;
  bool _fingerHasDragged = false;
  double _fingerLandedAtX = 0;

  int get _lastCell => widget.cellCount - 1;

  @override
  void initState() {
    super.initState();
    // Tickers are made here and not on first use: one cannot be created
    // while the widget is being taken down.
    _frames = FrameLoop(vsync: this, onFrame: _moveOn);
    _lift = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
      reverseDuration: const Duration(milliseconds: 340),
    );
    _lifted = CurvedAnimation(
      parent: _lift,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(LensBar old) {
    super.didUpdateWidget(old);
    final changedFromOutside = widget.currentIndex != _selected;
    if (changedFromOutside && !_fingerIsDown) {
      _selected = widget.currentIndex.clamp(0, _lastCell);
      _lens.travelTo(_selected.toDouble());
      _frames.wake();
    }
  }

  @override
  void dispose() {
    _lifted.dispose();
    _lift.dispose();
    _frames.dispose();
    _frame.dispose();
    super.dispose();
  }

  // ---- A finger on the bar --------------------------------------------------

  void _fingerDown(PointerDownEvent event) {
    _fingerIsDown = true;
    _fingerHasDragged = false;
    _fingerLandedAtX = event.localPosition.dx;
    _lift.forward();
    _barPress.aim(1, SpringValue.quick);
    _lens.fingerDown(_cellUnderFinger(_fingerLandedAtX));
    _frames.wake();
  }

  void _fingerMoved(PointerMoveEvent event) {
    if (!_fingerIsDown) return;
    final x = event.localPosition.dx;
    if ((x - _fingerLandedAtX).abs() > _dragThreshold) _fingerHasDragged = true;
    _lens.fingerMoved(_cellUnderFinger(x));
    _frames.wake();
  }

  void _fingerLifted(PointerEvent event) {
    if (!_fingerIsDown) return;
    _fingerIsDown = false;
    // A drag ends on the cell nearest to where the finger let go; a tap, on
    // the cell that was touched.
    final chosen = (_fingerHasDragged
            ? _layout.cellAt(event.localPosition.dx).round()
            : _layout.cellContaining(_fingerLandedAtX))
        .clamp(0, _lastCell);
    _selected = chosen;
    _barPress.aim(0, SpringValue.wobbly);
    _lens.travelTo(chosen.toDouble());
    _frames.wake();
    _lowerLensOnceItHasArrived();
    if (chosen != widget.currentIndex) widget.onChanged(chosen);
  }

  /// Where along the cells the finger is. Past either end of the bar the
  /// lens follows less and less, like something on a rubber band.
  double _cellUnderFinger(double x) {
    double give(double overshoot) => 0.42 * (1 - 1 / (overshoot * 1.6 + 1));
    final cell = _layout.cellAt(x);
    if (cell < 0) return -give(-cell);
    if (cell > _lastCell) return _lastCell + give(cell - _lastCell);
    return cell;
  }

  // ---- A finger on the accessory --------------------------------------------

  void _pressAccessory() {
    _accessoryPress.aim(1, SpringValue.quick);
    _frames.wake();
  }

  void _releaseAccessory() {
    _accessoryPress.aim(0, SpringValue.wobbly);
    _frames.wake();
  }

  // ---- The motion -----------------------------------------------------------

  bool _moveOn(double seconds) {
    final stillMoving = [
      _lens.step(seconds),
      _barPress.step(seconds),
      _accessoryPress.step(seconds),
    ].contains(true);
    _lowerLensOnceItHasArrived();
    _frame.value++;
    return stillMoving;
  }

  void _lowerLensOnceItHasArrived() {
    final isUp =
        _lift.status == AnimationStatus.forward ||
        _lift.status == AnimationStatus.completed;
    if (_fingerIsDown || !isUp) return;
    if (_lens.distanceTo(_selected.toDouble()) < _nearEnoughToLower) {
      _lift.reverse();
    }
  }

  // ---- The picture ----------------------------------------------------------

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _layout = _BarLayout(
        width: constraints.maxWidth,
        height: widget.height,
        pillInset: widget.pillInset,
        cellCount: widget.cellCount,
        hasAccessory: widget.accessory != null,
      );
      return SizedBox(
        width: _layout.width,
        height: _layout.height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_frame, _lifted]),
          builder: (context, _) => _buildBar(),
        ),
      );
    },
  );

  Widget _buildBar() {
    // The bar wobbles as it settles, so its swell may run a little past
    // either end.
    final barScale = 1 + _swellWhileHeld * _barPress.value.clamp(-0.3, 1.3);
    final accessoryScale =
        1 +
        _accessoryPress.value * _accessorySwellInPixels * 2 / _layout.height;
    final accessory = widget.accessory;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // The glass: the bar, and its accessory if it has one, as one piece.
        Positioned.fill(
          child: GlassSurface(
            settings: widget.settings,
            radius: double.infinity,
            sharesBackdrop: true,
            outline: _layout.outline(
              barScale: barScale,
              accessoryScale: accessoryScale,
              // The two melt together only as far as the bar is pressed.
              meldAmount: _barPress.value.clamp(0.0, 1.0),
              neckSmoothing: _neckSmoothing,
              barScaleWhenHeld: 1 + _swellWhileHeld,
            ),
          ),
        ),

        // What lies on the bar swells with it.
        Positioned.fromRect(
          rect: _layout.barBox,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _fingerDown,
            onPointerMove: _fingerMoved,
            onPointerUp: _fingerLifted,
            onPointerCancel: _fingerLifted,
            child: Transform.scale(scale: barScale, child: _buildBarContent()),
          ),
        ),

        if (accessory != null)
          Positioned.fromRect(
            rect: _layout.accessoryBox,
            child: Semantics(
              button: true,
              label: widget.accessorySemanticLabel,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => _pressAccessory(),
                onTapUp: (_) => _releaseAccessory(),
                onTapCancel: _releaseAccessory,
                onTap: widget.onAccessoryTap,
                child: Transform.scale(
                  scale: accessoryScale,
                  child: Center(child: accessory),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// The pill, the cells, and the lens over them.
  Widget _buildBarContent() {
    final lift = _lifted.value;
    final lensBox = _layout.lensBox(_lens, lift: lift);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        if (lift < 1)
          Positioned.fromRect(
            rect: lensBox,
            child: _RestingPill(color: widget.pillColor, lift: lift),
          ),
        Positioned.fill(
          left: widget.pillInset,
          right: widget.pillInset,
          child: Row(
            children: [
              for (var index = 0; index < widget.cellCount; index++)
                Expanded(
                  child: widget.cellBuilder(
                    index,
                    (1 - _lens.distanceTo(index.toDouble())).clamp(0.0, 1.0),
                  ),
                ),
            ],
          ),
        ),
        if (lift > 0)
          Positioned.fromRect(
            rect: lensBox,
            child: _Lens(settings: widget.lensSettings, lift: lift),
          ),
      ],
    );
  }
}

/// The measurements of a bar, and where things on it are.
@immutable
class _BarLayout {
  const _BarLayout({
    required this.width,
    required this.height,
    required this.pillInset,
    required this.cellCount,
    required this.hasAccessory,
  });

  const _BarLayout.unmeasured()
    : width = 0,
      height = 0,
      pillInset = 0,
      cellCount = 1,
      hasAccessory = false;

  /// How much wider than a cell, and taller than the bar, the lifted lens is.
  static const _lensWidthInCells = 1.27;
  static const _lensHeightInBars = 1.13;

  /// The space between the bar and its accessory at rest.
  static const _accessoryGap = 8.0;

  /// The whole widget: the bar and, to its right, the accessory.
  final double width;
  final double height;
  final double pillInset;
  final int cellCount;
  final bool hasAccessory;

  /// The accessory is a circle as tall as the bar.
  Rect get accessoryBox => Rect.fromLTWH(width - height, 0, height, height);

  Rect get barBox => Rect.fromLTWH(
    0,
    0,
    hasAccessory ? width - height - _accessoryGap : width,
    height,
  );

  /// The cells sit inside the bar by the pill's inset, so the pill on the
  /// first or the last cell nests in the bar's round end.
  double get cellWidth => (barBox.width - pillInset * 2) / cellCount;

  /// Where along the cells the point [x] of the bar is: 0 at the middle of
  /// the first cell, 1 at the middle of the second.
  double cellAt(double x) => (x - pillInset) / cellWidth - 0.5;

  /// The cell that the point [x] of the bar is on.
  int cellContaining(double x) => ((x - pillInset) / cellWidth).floor();

  /// The box of the selection: the pill at rest, the lens when lifted, and
  /// everything in between.
  Rect lensBox(LensMotion lens, {required double lift}) {
    final pill = Size(cellWidth, height - pillInset * 2);
    final lifted = Size(
      cellWidth * _lensWidthInCells,
      height * _lensHeightInBars,
    );
    return Rect.fromCenter(
      center: Offset(pillInset + (lens.centre + 0.5) * cellWidth, height / 2),
      width: lerpDouble(pill.width, lifted.width, lift)! * lens.widthShare,
      height: lerpDouble(pill.height, lifted.height, lift)! * lens.heightShare,
    );
  }

  /// The outline of the glass: the bar, grown by [barScale] about its own
  /// middle, and the accessory likewise.
  GlassOutline outline({
    required double barScale,
    required double accessoryScale,
    required double meldAmount,
    required double neckSmoothing,
    required double barScaleWhenHeld,
  }) {
    final bar = _capsule(barBox, barScale);
    if (!hasAccessory) return GlassOutline(bar);
    // Enough smoothing to bridge the gap that is left when the bar is fully
    // grown, and then some for the neck itself.
    final gapWhenHeld = math.max(
      accessoryBox.left - _capsule(barBox, barScaleWhenHeld).right,
      0.0,
    );
    return GlassOutline(
      bar,
      partner: _capsule(accessoryBox, accessoryScale),
      meld: (gapWhenHeld * 2 + neckSmoothing) * meldAmount,
    );
  }

  static RRect _capsule(Rect box, double scale) {
    final grown = Rect.fromCenter(
      center: box.center,
      width: box.width * scale,
      height: box.height * scale,
    );
    return RRect.fromRectAndRadius(grown, Radius.circular(grown.height / 2));
  }
}

/// The quiet pill under the selected cell. It clears as the lens lifts out
/// of it, a little ahead of the lens.
class _RestingPill extends StatelessWidget {
  const _RestingPill({required this.color, required this.lift});
  final Color color;
  final double lift;

  @override
  Widget build(BuildContext context) {
    final cleared = Curves.easeInOut.transform((lift * 1.4).clamp(0.0, 1.0));
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: color.withValues(alpha: color.a * (1 - cleared)),
      ),
    );
  }
}

/// The lens the selection lifts into. It grows out of nothing as it lifts.
class _Lens extends StatelessWidget {
  const _Lens({required this.settings, required this.lift});
  final LiquidGlassSettings settings;
  final double lift;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LiquidGlass(
      // The lens lies on the bar and has to show it, so it reads the screen
      // for itself, after the bar is painted.
      grouped: false,
      settings: LiquidGlassSettings.lerp(settings.flat, settings, lift),
    ),
  );
}
