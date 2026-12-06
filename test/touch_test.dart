import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

void main() {
  const inner = Key('inner');

  Future<List<String>> pump(WidgetTester tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: LiquidGlass(
            onTap: () => taps.add('tap'),
            child: const SizedBox(key: inner, width: 100, height: 50),
          ),
        ),
      ),
    );
    return taps;
  }

  testWidgets('glass swells while it is held and comes back to rest', (
    tester,
  ) async {
    await pump(tester);
    final rest = tester.getRect(find.byKey(inner));
    final finger = await tester.startGesture(rest.center);
    await tester.pump();
    // Frame by frame: a single long frame is stepped as a short one.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final held = tester.getRect(find.byKey(inner));
    // About nine pixels over the square root of its area: 100 x 50 -> 12.7 %.
    expect(held.width / rest.width, closeTo(1.127, 0.01));
    expect(held.center, rest.center);
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(inner)), rest);
  });

  testWidgets('it leans after the finger, on a short leash', (tester) async {
    await pump(tester);
    final rest = tester.getRect(find.byKey(inner));
    final finger = await tester.startGesture(rest.center);
    await tester.pump();
    await finger.moveBy(const Offset(300, 0));
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final leant = tester.getRect(find.byKey(inner));
    expect(leant.center.dx - rest.center.dx, inExclusiveRange(10, 22));
    expect(leant.center.dy, closeTo(rest.center.dy, 0.01));
    // And it stretches along the pull while thinning across it.
    expect(leant.width / leant.height, greaterThan(rest.width / rest.height));
    await finger.up();
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(inner)), rest);
  });

  testWidgets('a tap is reported', (tester) async {
    final taps = await pump(tester);
    await tester.tap(find.byKey(inner));
    await tester.pumpAndSettle();
    expect(taps, ['tap']);
  });

  testWidgets('glass that is not interactive takes no part in touches', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: LiquidGlass(
            child: SizedBox(key: inner, width: 100, height: 50),
          ),
        ),
      ),
    );
    final rest = tester.getRect(find.byKey(inner));
    final finger = await tester.startGesture(rest.center);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getRect(find.byKey(inner)), rest);
    await finger.up();
  });

  testWidgets('glass that answers a finger shows a child that has changed', (
    tester,
  ) async {
    Widget glassWith(String word) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: LiquidGlass(interactive: true, child: Text(word))),
    );
    await tester.pumpWidget(glassWith('before'));
    await tester.pumpWidget(glassWith('after'));
    expect(find.text('before'), findsNothing);
    expect(find.text('after'), findsOneWidget);
  });
}
