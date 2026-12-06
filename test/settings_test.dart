import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

void main() {
  test('flat glass has nothing left to see', () {
    final flat = LiquidGlassSettings.lens.flat;
    expect(flat.depth, 0);
    expect(flat.veil, 0);
    expect(flat.rimLight, 0);
    expect(flat.shadowColor.a, 0);
  });

  test('glass can be mixed from one look to another', () {
    const lens = LiquidGlassSettings.lens;
    expect(LiquidGlassSettings.lerp(lens.flat, lens, 0), lens.flat);
    expect(LiquidGlassSettings.lerp(lens.flat, lens, 1), lens);
    final halfway = LiquidGlassSettings.lerp(lens.flat, lens, 0.5);
    expect(halfway.depth, closeTo(lens.depth / 2, 1e-9));
    expect(halfway.zoom, closeTo((1 + lens.zoom) / 2, 1e-9));
  });

  test('settings with the same values are equal', () {
    const one = LiquidGlassSettings(frost: 3);
    const other = LiquidGlassSettings(frost: 3);
    expect(one, other);
    expect(one.hashCode, other.hashCode);
    expect(one, isNot(one.copyWith(frost: 4)));
  });
}
