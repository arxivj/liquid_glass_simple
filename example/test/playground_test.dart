import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple_example/main.dart';
import 'package:liquid_glass_simple_example/tuning_panel.dart';

void main() {
  final panel = find.byType(TuningPanel);
  final bar = find.byType(LiquidGlassTabBar);

  Future<void> openPanel(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(384, 832) * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
  }

  testWidgets('the panel sits at the head of the page, clear of the bar', (
    tester,
  ) async {
    await openPanel(tester);
    final screen = tester.getRect(find.byType(MaterialApp));
    expect(tester.getRect(panel).bottom, lessThan(screen.height / 3));
    expect(tester.getRect(panel).overlaps(tester.getRect(bar)), isFalse);
    expect(
      tester
          .getRect(panel)
          .overlaps(tester.getRect(find.byIcon(Icons.close_rounded))),
      isFalse,
    );
  });

  testWidgets('its button closes it', (tester) async {
    await openPanel(tester);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
  });

  testWidgets('a tap on the page outside it closes it', (tester) async {
    await openPanel(tester);
    final screen = tester.getRect(find.byType(MaterialApp));
    await tester.tapAt(screen.center);
    await tester.pumpAndSettle();
    expect(panel, findsNothing);
  });

  testWidgets('scrolling the page and using the bar leave it open', (
    tester,
  ) async {
    await openPanel(tester);
    final screen = tester.getRect(find.byType(MaterialApp));
    await tester.dragFrom(screen.center, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    await tester.tap(find.descendant(of: bar, matching: find.text('Kit')));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
  });

  testWidgets('a slider on it changes the glass and leaves it open', (
    tester,
  ) async {
    await openPanel(tester);
    final before = tester.widget<LiquidGlassTabBar>(bar).settings;
    await tester.drag(find.byType(Slider).first, const Offset(30, 0));
    await tester.pumpAndSettle();
    expect(panel, findsOneWidget);
    expect(tester.widget<LiquidGlassTabBar>(bar).settings, isNot(before));
  });

  testWidgets('a page opened from a scrolled one starts from its top', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(384, 832) * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: bar, matching: find.text('Kit')));
    await tester.pumpAndSettle();
    // The Kit page's title is on screen, under the status bar.
    expect(
      tester.getTopLeft(find.text('Press anything. Pull it about.')).dy,
      greaterThan(0),
    );
  });
}
