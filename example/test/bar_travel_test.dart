import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple_example/main.dart';

void main() {
  // Tapping a tab far away must show the lens on its way there, on every
  // pair of tabs: a page once added and removed chrome around the bar, which
  // rebuilt the bar from nothing and made the lens jump.
  for (final (from, to) in const [
    ('Shelf', 'Glass'),
    ('Shelf', 'Controls'),
    ('Controls', 'Patterns'),
    ('Controls', 'Shelf'),
  ]) {
    testWidgets('the lens travels from $from to $to', (tester) async {
      tester.view
        ..physicalSize = const Size(384, 832) * 3
        ..devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const PlaygroundApp());
      await tester.pumpAndSettle();
      final bar = find.byType(LiquidGlassTabBar);
      // A page may have the same word in its title, so look inside the bar.
      Finder tab(String label) =>
          find.descendant(of: bar, matching: find.text(label));
      if (from != 'Shelf') {
        await tester.tap(tab(from));
        await tester.pumpAndSettle();
      }
      // The part of the bar that remembers where the lens is.
      final memory =
          find
              .descendant(
                of: bar,
                matching: find.byWidgetPredicate((w) => w is StatefulWidget),
              )
              .first;
      final state = tester.state(memory);
      final start = tester.getCenter(tab(from)).dx;
      final end = tester.getCenter(tab(to)).dx;

      // A finger down for about 90 ms, as a tap on a phone is.
      final finger = await tester.startGesture(tester.getCenter(tab(to)));
      final seen = <double>[];
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 8));
        if (frame == 10) await finger.up();
        final glass = find.descendant(
          of: bar,
          matching: find.byType(LiquidGlass),
        );
        // The lens starts lifting on the frame after the touch.
        if (frame < 2) continue;
        expect(glass, findsOneWidget, reason: 'the lens is up at frame $frame');
        seen.add((tester.getCenter(glass.last).dx - start) / (end - start));
      }
      // It is the same bar throughout, and the lens passes through the
      // middle of its journey instead of appearing at the end.
      expect(tester.state(memory), same(state));
      expect(
        seen.where((share) => share > 0.25 && share < 0.75).length,
        greaterThan(6),
      );
      for (var i = 1; i < seen.length; i++) {
        expect(
          seen[i] - seen[i - 1],
          lessThan(0.08),
          reason: 'no jump at frame $i',
        );
      }
      await tester.pumpAndSettle();
    });
  }
}
