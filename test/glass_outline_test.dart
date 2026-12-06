import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/src/internal/glass_outline.dart';

void main() {
  RRect capsule(double left, double width) => RRect.fromRectAndRadius(
    Rect.fromLTWH(left, 0, width, 60),
    const Radius.circular(30),
  );

  test('a single shape covers itself and nothing more', () {
    final outline = GlassOutline(capsule(0, 200));
    expect(outline.toPath().contains(const Offset(100, 30)), isTrue);
    expect(outline.toPath().contains(const Offset(210, 30)), isFalse);
    expect(outline.bounds, const Rect.fromLTWH(0, 0, 200, 60));
  });

  test('two shapes without any meld stay apart, however close', () {
    final outline = GlassOutline(capsule(0, 200), partner: capsule(201, 60));
    expect(outline.toPath().contains(const Offset(200.5, 30)), isFalse);
  });

  test('two shapes melt across a gap narrower than half the meld', () {
    final close = GlassOutline(
      capsule(0, 200),
      partner: capsule(202, 60),
      meld: 6,
    );
    expect(close.toPath().contains(const Offset(201, 30)), isTrue);
    // The neck is short: the round ends are well apart higher up.
    expect(close.toPath().contains(const Offset(201, 5)), isFalse);

    // Further apart than the meld, they do not even reach for each other.
    final far = GlassOutline(
      capsule(0, 200),
      partner: capsule(207, 60),
      meld: 6,
    );
    expect(far.toPath().contains(const Offset(203.5, 30)), isFalse);
  });

  test('the partner may be on either side', () {
    final outline = GlassOutline(
      capsule(62, 200),
      partner: capsule(0, 60),
      meld: 6,
    );
    expect(outline.toPath().contains(const Offset(61, 30)), isTrue);
  });

  test('what is outside the glass excludes both shapes', () {
    final outline = GlassOutline(capsule(0, 200), partner: capsule(210, 60));
    final outside = outline.outsideWithin(outline.bounds.inflate(20));
    expect(outside.contains(const Offset(100, 30)), isFalse);
    expect(outside.contains(const Offset(240, 30)), isFalse);
    expect(outside.contains(const Offset(205, 30)), isTrue);
    expect(outside.contains(const Offset(-10, 30)), isTrue);
  });
}
