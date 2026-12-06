import 'package:flutter/widgets.dart';

import '../liquid_glass.dart';
import '../liquid_glass_settings.dart';

/// The part of a switch or a slider that a finger moves.
///
/// At rest it is a plain white pill. While it is held it swells into a clear
/// lens, and the track shows through it, bent at the rim.
class GlassThumb extends StatelessWidget {
  const GlassThumb({super.key, required this.isHeld});
  final bool isHeld;

  static const size = Size(38, 24);

  /// How much larger the thumb is while it is held.
  static const _swellWhileHeld = 0.5;

  /// The lens a held thumb turns into. A zoom below 1 shows the track a
  /// little smaller inside it.
  static final _lens = LiquidGlassSettings.lens.copyWith(
    rimWidth: 10,
    depth: 30,
    zoom: 0.86,
    dispersion: 0.04,
  );

  /// The same glass with the lens taken out of it: a white body.
  static final _whiteBody = _lens.flat.copyWith(
    veil: 1,
    shadowColor: _shadowColor,
  );

  static const _shadowColor = Color(0x33141830);

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: isHeld ? 1 : 0),
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
    builder:
        (context, lift, _) => Transform.scale(
          scale: 1 + _swellWhileHeld * lift,
          child: SizedBox.fromSize(
            size: size,
            // Glass is only needed while the thumb is a lens. At rest a painted
            // pill looks the same and costs nothing.
            child: lift == 0 ? const _WhitePill() : _LensFromPill(lift: lift),
          ),
        ),
  );
}

class _WhitePill extends StatelessWidget {
  const _WhitePill();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: ShapeDecoration(
      shape: StadiumBorder(),
      color: Color(0xFFFFFFFF),
      shadows: [
        BoxShadow(
          color: GlassThumb._shadowColor,
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ],
    ),
  );
}

class _LensFromPill extends StatelessWidget {
  const _LensFromPill({required this.lift});

  /// 0 the white pill, 1 the lens.
  final double lift;

  @override
  Widget build(BuildContext context) => LiquidGlass(
    // The thumb lies on its track and has to show it, so it reads the screen
    // for itself instead of sharing a copy taken before the track was there.
    grouped: false,
    settings: LiquidGlassSettings.lerp(
      GlassThumb._whiteBody,
      GlassThumb._lens,
      lift,
    ),
  );
}
