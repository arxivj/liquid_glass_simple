import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';

/// The outline of a piece of glass.
///
/// Usually it is one rounded rectangle, the [body]. It can have a [partner]
/// beside it, such as a button beside a bar. The two are then one piece of
/// glass, and with some [meld] they melt into each other where they come
/// close, joined by a smooth neck.
@immutable
class GlassOutline {
  const GlassOutline(this.body, {this.partner, this.meld = 0});

  final RRect body;

  /// A second shape to the left or the right of the [body], level with it.
  final RRect? partner;

  /// How many pixels of smoothing join the body and its partner. With 0 they
  /// are two separate shapes, however close they are.
  final double meld;

  bool get hasPartner => partner != null;

  GlassOutline shift(Offset offset) => GlassOutline(
    body.shift(offset),
    partner: partner?.shift(offset),
    meld: meld,
  );

  @override
  bool operator ==(Object other) =>
      other is GlassOutline &&
      other.body == body &&
      other.partner == partner &&
      other.meld == meld;

  @override
  int get hashCode => Object.hash(body, partner, meld);

  /// The smallest box round all of it.
  Rect get bounds =>
      partner == null
          ? body.outerRect
          : body.outerRect.expandToInclude(partner!.outerRect);

  /// The one or two rounded rectangles it is made of.
  List<RRect> get shapes => [body, if (partner != null) partner!];

  /// Everything the glass covers, made [grownBy] larger all round: its
  /// shapes, and the box in which a neck can form between them.
  Path toPath({double grownBy = 0}) {
    final path = Path();
    // The shapes are all drawn the same way round, so where they overlap
    // they simply add up to one area.
    for (final shape in shapes) {
      path.addRRect(shape.inflate(grownBy));
    }
    final neck = _neckBox;
    if (neck != null) path.addRect(neck.inflate(grownBy));
    return path;
  }

  /// The part of [box] that the glass does not cover.
  Path outsideWithin(Rect box) {
    if (!hasPartner) {
      return Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(box)
        ..addRRect(body);
    }
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(box),
      toPath(),
    );
  }

  /// The box in which the body and its partner reach for each other, or null
  /// when they are too far apart to.
  ///
  /// The smoothing swells each shape towards the other wherever the gap
  /// between them is narrower than the [meld], and closes the gap where it
  /// is narrower than half of that. Two round ends draw apart quickly above
  /// and below the line through their middles (by about y²/r at a height of
  /// y), so the box is short, and the rounder the ends the shorter it is.
  Rect? get _neckBox {
    final partner = this.partner;
    if (partner == null || meld <= 0) return null;
    final partnerIsOnTheRight = partner.center.dx > body.center.dx;
    final leftShape = partnerIsOnTheRight ? body : partner;
    final rightShape = partnerIsOnTheRight ? partner : body;
    final gap = rightShape.left - leftShape.right;
    if (gap >= meld) return null;
    final flattestEnd = math.max(leftShape.trRadiusX, rightShape.tlRadiusX);
    final halfHeight = math.sqrt(flattestEnd * (meld - gap)) + 1;
    final middle = (leftShape.center.dy + rightShape.center.dy) / 2;
    return Rect.fromLTRB(
      math.min(leftShape.right, rightShape.left) - meld,
      middle - halfHeight,
      math.max(leftShape.right, rightShape.left) + meld,
      middle + halfHeight,
    );
  }
}
