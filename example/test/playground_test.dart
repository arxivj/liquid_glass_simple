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
    await tester.tap(find.descendant(of: bar, matching: find.text('Glass')));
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
    await tester.tap(find.descendant(of: bar, matching: find.text('Glass')));
    await tester.pumpAndSettle();
    // The Glass page's title is on screen, under the status bar.
    expect(
      tester.getTopLeft(find.text('Press anything. Pull it about.')).dy,
      greaterThan(0),
    );
  });

  testWidgets('glass on a page that holds still can be pulled any way', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(384, 832) * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());
    await tester.tap(find.descendant(of: bar, matching: find.text('Glass')));
    await tester.pumpAndSettle();
    // Nothing on the page scrolls, so nothing takes the finger from glass.
    expect(find.byType(Scrollable), findsNothing);

    final glass = find.text('Wednesday');
    final rest = tester.getCenter(glass);
    for (final pull in const [Offset(0, 120), Offset(0, -120)]) {
      final finger = await tester.startGesture(rest);
      await tester.pump();
      await finger.moveBy(pull);
      for (var frame = 0; frame < 40; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final leant = tester.getCenter(glass) - rest;
      expect(leant.dy.sign, pull.dy.sign, reason: 'it leans after $pull');
      await finger.up();
      await tester.pumpAndSettle();
      expect(tester.getCenter(glass), rest);
    }
  });

  testWidgets('the page is shown by night, and by day again', (tester) async {
    tester.view
      ..physicalSize = const Size(384, 832) * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlaygroundApp());
    Color? ground() =>
        (tester
                    .widget<AnimatedContainer>(
                      find.byType(AnimatedContainer).first,
                    )
                    .decoration
                as BoxDecoration?)
            ?.color;
    final byDay = ground();

    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(ground(), isNot(byDay));

    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(ground(), byDay);
  });

  testWidgets('the day and night button makes way for the panel', (
    tester,
  ) async {
    await openPanel(tester);
    expect(find.byIcon(Icons.dark_mode_outlined), findsNothing);
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
