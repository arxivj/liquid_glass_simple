import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/src/internal/lens_motion.dart';

void main() {
  /// Steps the lens a frame at a time for [seconds], or until it rests.
  void run(LensMotion lens, {required double seconds}) {
    for (var t = 0.0; t < seconds; t += 1 / 120) {
      if (!lens.step(1 / 120)) return;
    }
  }

  test('at rest the lens sits on its tab at its own size', () {
    final lens = LensMotion(onTab: 2);
    expect(lens.centre, 2);
    expect(lens.widthShare, 1);
    expect(lens.heightShare, 1);
    expect(lens.step(1 / 120), isFalse);
  });

  test('it flows to a far tab instead of jumping there', () {
    final lens = LensMotion(onTab: 0)..travelTo(3);
    run(lens, seconds: 0.1);
    expect(lens.centre, inExclusiveRange(0.1, 1.5));
    run(lens, seconds: 0.15);
    expect(lens.centre, inExclusiveRange(1.5, 2.95));
    run(lens, seconds: 5);
    expect(lens.centre, closeTo(3, 0.001));
    expect(lens.widthShare, closeTo(1, 0.001));
  });

  test('it stretches on the way and thins as it does', () {
    final lens = LensMotion(onTab: 0)..travelTo(3);
    run(lens, seconds: 0.12);
    expect(lens.widthShare, greaterThan(1.1));
    expect(lens.heightShare, lessThan(1));
  });

  test(
    'a finger far from the lens is reached first, then followed closely',
    () {
      final lens = LensMotion(onTab: 0)..fingerDown(3);
      run(lens, seconds: 0.1);
      // Still on its way: it was not snatched over.
      expect(lens.distanceTo(3), greaterThan(1.5));
      run(lens, seconds: 2);
      expect(lens.distanceTo(3), lessThan(0.01));
      // Now it clings: a finger moving a tenth of a tab is caught up with in
      // well under a tenth of a second.
      lens.fingerMoved(2.9);
      run(lens, seconds: 0.08);
      expect(lens.distanceTo(2.9), lessThan(0.03));
    },
  );

  test('a finger that lands on the lens is followed closely at once', () {
    final lens = LensMotion(onTab: 1)..fingerDown(1.1);
    lens.fingerMoved(2);
    run(lens, seconds: 0.12);
    expect(lens.distanceTo(2), lessThan(0.25));
  });
}
