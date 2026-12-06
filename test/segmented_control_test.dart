import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

void main() {
  Future<List<int>> pump(WidgetTester tester) async {
    final picked = <int>[];
    var index = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 240,
            child: StatefulBuilder(
              builder:
                  (context, setState) => LiquidGlassSegmentedControl(
                    segments: const ['Day', 'Week', 'Month'],
                    currentIndex: index,
                    onChanged: (i) {
                      picked.add(i);
                      setState(() => index = i);
                    },
                  ),
            ),
          ),
        ),
      ),
    );
    return picked;
  }

  testWidgets('it is as wide as it is allowed to be and 40 tall', (
    tester,
  ) async {
    await pump(tester);
    expect(
      tester.getSize(find.byType(LiquidGlassSegmentedControl)),
      const Size(240, 40),
    );
  });

  testWidgets('a tap selects the segment under it', (tester) async {
    final picked = await pump(tester);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(picked, [2]);
  });

  testWidgets('a drag selects the segment it is released over', (tester) async {
    final picked = await pump(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Day')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // The selection has lifted into a lens.
    expect(find.byType(LiquidGlass), findsOneWidget);
    await finger.moveTo(tester.getCenter(find.text('Week')));
    await tester.pump(const Duration(milliseconds: 100));
    await finger.up();
    await tester.pumpAndSettle();
    expect(picked, [1]);
    expect(find.byType(LiquidGlass), findsNothing);
  });
}
