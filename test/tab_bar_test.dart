import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple/src/internal/glass_outline.dart';
import 'package:liquid_glass_simple/src/internal/glass_surface.dart';

void main() {
  Future<List<int>> pump(WidgetTester tester, {int current = 0}) async {
    final picked = <int>[];
    var index = current;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 320,
            child: StatefulBuilder(
              builder:
                  (context, setState) => LiquidGlassTabBar(
                    currentIndex: index,
                    onChanged: (i) {
                      picked.add(i);
                      setState(() => index = i);
                    },
                    tabs: const [
                      LiquidGlassTab(
                        icon: SizedBox.square(dimension: 24),
                        label: 'One',
                      ),
                      LiquidGlassTab(
                        icon: SizedBox.square(dimension: 24),
                        label: 'Two',
                      ),
                      LiquidGlassTab(
                        icon: SizedBox.square(dimension: 24),
                        label: 'Three',
                      ),
                      LiquidGlassTab(
                        icon: SizedBox.square(dimension: 24),
                        label: 'Four',
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
    return picked;
  }

  testWidgets('a tap selects the tab under it', (tester) async {
    final picked = await pump(tester);
    await tester.tap(find.text('Three'));
    await tester.pumpAndSettle();
    expect(picked, [2]);
  });

  testWidgets('a tap on the selected tab reports nothing', (tester) async {
    final picked = await pump(tester, current: 1);
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
  });

  testWidgets('a drag selects the tab it is released over', (tester) async {
    final picked = await pump(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('One')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The lens is up while the bar is held.
    expect(find.byType(LiquidGlass), findsOneWidget);
    await gesture.moveTo(tester.getCenter(find.text('Four')));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(picked, [3]);
    // And it has dropped back into the pill.
    expect(find.byType(LiquidGlass), findsNothing);
  });

  testWidgets('a drag past the end settles on the last tab', (tester) async {
    final picked = await pump(tester, current: 2);
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Three')),
    );
    await gesture.moveBy(const Offset(400, 0));
    await tester.pump(const Duration(milliseconds: 50));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(picked, [3]);
  });

  testWidgets('the lens keeps up with a finger that never stops moving', (
    tester,
  ) async {
    await pump(tester);
    final start = tester.getCenter(find.text('One'));
    final gesture = await tester.startGesture(start);
    await tester.pump();
    // A move on every frame, as a real finger sends them.
    for (var i = 0; i < 40; i++) {
      await gesture.moveBy(const Offset(5, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    final finger = start.dx + 200;
    final lens = tester.getCenter(find.byType(LiquidGlass).last).dx;
    // It trails on its spring, but the finger stays inside it (half a lens is
    // 50 here).
    expect((lens - finger).abs(), lessThan(50));
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the whole bar swells while it is held', (tester) async {
    await pump(tester);
    double spread() =>
        tester.getCenter(find.text('Four')).dx -
        tester.getCenter(find.text('One')).dx;
    final rest = spread();
    final middle = tester.getCenter(find.byType(LiquidGlassTabBar));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Two')),
    );
    await tester.pump();
    // Frame by frame: a single long frame is stepped as a short one.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(spread() / rest, closeTo(1.052, 0.004));
    // The glass under the tabs has grown by as much, about its middle.
    final glass = tester.widget<GlassSurface>(find.byType(GlassSurface).first);
    expect(glass.outline!.body.width / 320, closeTo(1.052, 0.004));
    expect(
      tester.getTopLeft(find.byType(LiquidGlassTabBar)) +
          glass.outline!.body.center,
      middle,
    );
    await gesture.up();
    await tester.pumpAndSettle();
    expect(spread(), rest);
  });

  testWidgets('a tap far away carries the lens there, not at once', (
    tester,
  ) async {
    final picked = await pump(tester);
    final from = tester.getCenter(find.text('One')).dx;
    final to = tester.getCenter(find.text('Four')).dx;
    await tester.tap(find.text('Four'));
    await tester.pump();
    // A tenth of a second in, the lens is up and under way but far short.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final early = tester.getCenter(find.byType(LiquidGlass).last).dx;
    expect(early, greaterThan(from + 5));
    expect(early, lessThan(from + (to - from) * 0.5));
    // A quarter of a second in, it is still travelling.
    for (var i = 0; i < 9; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final later = tester.getCenter(find.byType(LiquidGlass).last).dx;
    expect(later, greaterThan(early));
    expect(later, lessThan(to - 4));
    await tester.pumpAndSettle();
    expect(picked, [3]);
  });

  group('with an accessory', () {
    Future<List<String>> pumpWithAccessory(WidgetTester tester) async {
      final events = <String>[];
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 320,
              child: LiquidGlassTabBar(
                currentIndex: 0,
                onChanged: (index) => events.add('tab $index'),
                tabs: const [
                  LiquidGlassTab(icon: SizedBox(), label: 'One'),
                  LiquidGlassTab(icon: SizedBox(), label: 'Two'),
                ],
                accessory: const Text('+'),
                onAccessoryTap: () => events.add('accessory'),
              ),
            ),
          ),
        ),
      );
      return events;
    }

    GlassOutline outline(WidgetTester tester) =>
        tester.widget<GlassSurface>(find.byType(GlassSurface).first).outline!;

    testWidgets('the button sits beside the bar, as tall as the bar', (
      tester,
    ) async {
      await pumpWithAccessory(tester);
      final glass = outline(tester);
      expect(glass.partner!.width, 62);
      expect(glass.partner!.right, 320);
      // Eight pixels apart, and not melted.
      expect(glass.partner!.left - glass.body.right, 8);
      expect(glass.meld, 0);
    });

    testWidgets('a tap on the button is the button\'s, not a tab\'s', (
      tester,
    ) async {
      final events = await pumpWithAccessory(tester);
      await tester.tap(find.text('+'));
      await tester.pumpAndSettle();
      expect(events, ['accessory']);
    });

    testWidgets('the bar and the button melt together while the bar is held', (
      tester,
    ) async {
      await pumpWithAccessory(tester);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('One')),
      );
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final held = outline(tester);
      // The bar has grown towards the button and the gap between them is
      // narrow enough for the smoothing to close.
      final gap = held.partner!.left - held.body.right;
      expect(gap, lessThan(8));
      expect(gap, lessThan(held.meld / 2));
      // The glass covers the middle of what is left of the gap.
      final middleOfGap = Offset(
        held.body.right + gap / 2,
        held.body.center.dy,
      );
      expect(held.toPath().contains(middleOfGap), isTrue);

      await finger.up();
      await tester.pumpAndSettle();
      expect(outline(tester).meld, 0);
      expect(outline(tester).toPath().contains(const Offset(254, 31)), isFalse);
    });
  });
}
