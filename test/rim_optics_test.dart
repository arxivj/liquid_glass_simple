import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/src/internal/rim_optics.dart';

void main() {
  const rim = RimOptics(width: 14, depth: 16, curve: 2.6, refractiveIndex: 1.5);

  test('the rim bends most at the edge and not at all past its width', () {
    expect(rim.shiftAt(0), greaterThan(rim.shiftAt(7)));
    expect(rim.shiftAt(7), greaterThan(0));
    expect(rim.shiftAt(14), 0);
    expect(rim.shiftAt(20), 0);
  });

  test('glass that does not refract does not bend', () {
    const air = RimOptics(width: 14, depth: 16, curve: 2.6, refractiveIndex: 1);
    expect(air.shiftAt(2), closeTo(0, 1e-9));
  });

  test('a rim too deep is made shallower until no rays cross', () {
    const tooDeep = RimOptics(
      width: 14,
      depth: 400,
      curve: 2.6,
      refractiveIndex: 1.5,
    );
    final safe = tooDeep.withoutCrossing();
    expect(safe.depth, lessThan(400));
    expect(safe.depth, greaterThan(0));
    // A ray that enters further in must also land further in.
    const samples = 200;
    var outerLands = safe.shiftAt(0);
    for (var i = 1; i <= samples; i++) {
      final entersAt = safe.width * i / samples;
      final lands = entersAt + safe.shiftAt(entersAt);
      expect(lands, greaterThan(outerLands - 1e-9));
      outerLands = lands;
    }
  });

  test('a shallow rim is left as it is', () {
    const shallow = RimOptics(
      width: 14,
      depth: 4,
      curve: 2.6,
      refractiveIndex: 1.5,
    );
    expect(shallow.withoutCrossing().depth, 4);
  });
}
