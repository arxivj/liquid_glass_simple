import 'dart:math' as math;

/// The rim of a pane of glass, as a lens.
///
/// A pane is flat in the middle and rounds off towards its edge. A ray of
/// light coming straight down meets that sloping shoulder, bends (Snell's
/// law) and lands a little further in than it entered. That shift is all the
/// rim does to the picture behind it. The fragment shader works out the same
/// thing for every pixel; this is the arithmetic in one place.
class RimOptics {
  const RimOptics({
    required this.width,
    required this.depth,
    required this.curve,
    required this.refractiveIndex,
  });

  /// How far the rim reaches in from the edge.
  final double width;

  /// How thick the glass is in the middle. At the very edge it is half this.
  final double depth;

  /// The shape of the shoulder: 2 is round; larger values stay flat for
  /// longer and turn sharply at the edge.
  final double curve;

  final double refractiveIndex;

  /// How far further in a ray lands when it enters the glass
  /// [distanceFromEdge] in from the edge. Past the rim the glass is flat and
  /// the answer is 0.
  double shiftAt(double distanceFromEdge) {
    if (distanceFromEdge >= width || width <= 0) return 0;
    // 1 at the edge, 0 where the rim meets the flat middle.
    final towardsEdge = 1 - distanceFromEdge / width;
    final drop = depth / 2;
    final thickness = depth - drop * math.pow(towardsEdge, curve);
    final slope = drop / width * curve * math.pow(towardsEdge, curve - 1);
    final incident = math.atan(slope);
    final refracted = math.asin(math.sin(incident) / refractiveIndex);
    return thickness * math.tan(incident - refracted);
  }

  /// This rim, made shallower if it has to be so that rays entering side by
  /// side never cross. Where they cross, the rim stops bending the picture
  /// and shows a folded, mirrored strip of it instead.
  RimOptics withoutCrossing() {
    if (width <= 0 || depth <= 0 || refractiveIndex <= 1) return this;
    if (!_raysCross) return this;
    var shallowEnough = 0.0, tooDeep = depth;
    for (var i = 0; i < 12; i++) {
      final between = (shallowEnough + tooDeep) / 2;
      if (_withDepth(between)._raysCross) {
        tooDeep = between;
      } else {
        shallowEnough = between;
      }
    }
    return _withDepth(shallowEnough);
  }

  RimOptics _withDepth(double depth) => RimOptics(
    width: width,
    depth: depth,
    curve: curve,
    refractiveIndex: refractiveIndex,
  );

  /// Whether two rays entering next to each other land the wrong way round
  /// anywhere along the rim.
  bool get _raysCross {
    const samples = 96;
    // Of two rays a step apart, the inner one must land at least this share
    // of a step further in than the outer one.
    const leastGap = 0.1;
    final step = width / samples;
    var outer = shiftAt(0);
    for (var i = 1; i <= samples; i++) {
      final inner = shiftAt(step * i);
      if (1 + (inner - outer) / step < leastGap) return true;
      outer = inner;
    }
    return false;
  }
}
