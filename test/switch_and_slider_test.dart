import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple/src/internal/glass_thumb.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget control) => tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 238, child: control)),
    ),
  );

  testWidgets('the switch flips on a tap', (tester) async {
    final changes = <bool>[];
    await pump(tester, LiquidGlassSwitch(value: false, onChanged: changes.add));
    await tester.tap(find.byType(LiquidGlassSwitch));
    await tester.pumpAndSettle();
    expect(changes, [true]);
  });

  testWidgets('the switch follows a thumb dragged across it', (tester) async {
    final changes = <bool>[];
    await pump(tester, LiquidGlassSwitch(value: false, onChanged: changes.add));
    await tester.drag(find.byType(GlassThumb), const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(changes, [true]);
  });

  testWidgets('a thumb dragged a little and let go stays where it was', (
    tester,
  ) async {
    final changes = <bool>[];
    await pump(tester, LiquidGlassSwitch(value: false, onChanged: changes.add));
    // The first 20 pixels only tell a drag from a tap. The 6 after them move
    // the thumb about a quarter of its 22 pixels of travel.
    await tester.drag(find.byType(GlassThumb), const Offset(26, 0));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
  });

  testWidgets('the slider brings its thumb to the finger', (tester) async {
    final changes = <double>[];
    await pump(tester, LiquidGlassSlider(value: 0, onChanged: changes.add));
    final slider = tester.getRect(find.byType(LiquidGlassSlider));
    // The thumb is 38 wide and the slider 238, so the thumb travels 200:
    // three quarters of the way is 150 in.
    final finger = await tester.startGesture(
      Offset(slider.left + 19 + 150, slider.center.dy),
    );
    await tester.pump();
    expect(changes.last, closeTo(0.75, 0.001));
    await finger.moveBy(const Offset(-100, 0));
    await tester.pump();
    expect(changes.last, closeTo(0.25, 0.001));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the slider reports values in its own range', (tester) async {
    final changes = <double>[];
    await pump(
      tester,
      LiquidGlassSlider(value: 20, min: 20, max: 60, onChanged: changes.add),
    );
    final slider = tester.getRect(find.byType(LiquidGlassSlider));
    // The thumb sits at the left end for the least value.
    expect(tester.getRect(find.byType(GlassThumb)).left, slider.left);
    // Three quarters of the way along is 20 + 0.75 x 40.
    final finger = await tester.startGesture(
      Offset(slider.left + 19 + 150, slider.center.dy),
    );
    await tester.pump();
    expect(changes.last, closeTo(50, 0.01));
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the slider stops at its ends', (tester) async {
    final changes = <double>[];
    await pump(tester, LiquidGlassSlider(value: 0.5, onChanged: changes.add));
    final slider = tester.getRect(find.byType(LiquidGlassSlider));
    final finger = await tester.startGesture(slider.center);
    await finger.moveBy(const Offset(500, 0));
    await tester.pump();
    expect(changes.last, 1);
    await finger.moveBy(const Offset(-900, 0));
    await tester.pump();
    expect(changes.last, 0);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('a thumb is glass only while it is held', (tester) async {
    var isHeld = false;
    late StateSetter rebuild;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: StatefulBuilder(
            builder: (context, setState) {
              rebuild = setState;
              return GlassThumb(isHeld: isHeld);
            },
          ),
        ),
      ),
    );
    expect(find.byType(LiquidGlass), findsNothing);

    rebuild(() => isHeld = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(LiquidGlass), findsOneWidget);
    expect(
      tester.getRect(find.byType(LiquidGlass)).width,
      greaterThan(GlassThumb.size.width),
    );

    rebuild(() => isHeld = false);
    await tester.pumpAndSettle();
    expect(find.byType(LiquidGlass), findsNothing);
  });
}
