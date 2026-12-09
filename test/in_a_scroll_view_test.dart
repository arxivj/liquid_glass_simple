import 'package:flutter/gestures.dart' show kLongPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

/// A finger that lands on glass inside a list means one of two things: it is
/// working the glass, or it is scrolling the list. It is never both, and
/// which of the two is settled as it is for Flutter's own widgets.
void main() {
  const inner = Key('inner');
  const frame = Duration(milliseconds: 16);

  /// Where the list starts, with as much again to scroll either way.
  const startsAt = 300.0;
  late ScrollController list;

  /// A pull long enough to scroll the list, and one long enough to cross a
  /// control from its first cell to its last.
  const upTheList = Offset(0, -120);
  const acrossTheControl = Offset(160, 0);

  /// Shows [control] in a list that has room to scroll both ways from where
  /// it starts.
  Future<void> pumpInList(
    WidgetTester tester,
    Widget control, {
    Axis scrolling = Axis.vertical,
  }) async {
    list = ScrollController(initialScrollOffset: startsAt);
    addTearDown(list.dispose);
    // Each room is twice as long as the list starts into it, whichever way
    // it scrolls: the control is in view, with room before it and after.
    const room = SizedBox(width: startsAt * 2, height: startsAt * 2);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ListView(
          controller: list,
          scrollDirection: scrolling,
          children: [
            room,
            Center(child: SizedBox(width: 240, child: control)),
            room,
          ],
        ),
      ),
    );
  }

  /// Moves a finger a little at a time, a frame between each move, as a real
  /// one does.
  Future<void> pull(WidgetTester tester, TestGesture finger, Offset by) async {
    const steps = 10;
    for (var step = 0; step < steps; step++) {
      await finger.moveBy(by / steps.toDouble());
      await tester.pump(frame);
    }
  }

  /// Lets the springs of the glass come to rest while the finger stays down.
  Future<void> settleWhileHeld(WidgetTester tester) async {
    for (var i = 0; i < 90; i++) {
      await tester.pump(frame);
    }
  }

  Widget segments(List<int> picked) {
    var index = 0;
    return StatefulBuilder(
      builder:
          (context, setState) => LiquidGlassSegmentedControl(
            segments: const ['Day', 'Week', 'Month'],
            currentIndex: index,
            onChanged: (i) {
              picked.add(i);
              setState(() => index = i);
            },
          ),
    );
  }

  Widget slider(List<double> changes) {
    var value = 0.5;
    return StatefulBuilder(
      builder:
          (context, setState) => LiquidGlassSlider(
            value: value,
            onChanged: (v) {
              changes.add(v);
              setState(() => value = v);
            },
          ),
    );
  }

  Widget toggle(List<bool> changes) {
    var isOn = false;
    return StatefulBuilder(
      builder:
          (context, setState) => Align(
            child: LiquidGlassSwitch(
              value: isOn,
              onChanged: (v) {
                changes.add(v);
                setState(() => isOn = v);
              },
            ),
          ),
    );
  }

  Widget button(List<String> taps, {Widget? child}) => Align(
    child: LiquidGlassButton(
      onPressed: () => taps.add('button'),
      child: child ?? const SizedBox(key: inner, width: 100, height: 50),
    ),
  );

  group('a segmented control', () {
    testWidgets('dragged along keeps the list still', (tester) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Day')),
      );
      await tester.pump();
      await pull(tester, finger, acrossTheControl);
      // The control has the finger now: up no longer scrolls the list.
      await pull(tester, finger, upTheList);
      expect(list.offset, startsAt);
      await finger.up();
      await tester.pumpAndSettle();
      expect(picked, [2]);
    });

    testWidgets('lets go when the list is scrolled by it', (tester) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Day')),
      );
      await tester.pump();
      await pull(tester, finger, upTheList);
      expect(list.offset, greaterThan(startsAt));
      // The list has the finger now: across no longer moves the lens.
      await pull(tester, finger, acrossTheControl);
      await finger.up();
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
      // And the lens is back down in its pill.
      expect(find.byType(LiquidGlass), findsNothing);
    });

    testWidgets('held for a long press keeps the list still', (tester) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Week')),
      );
      await tester.pump(kLongPressTimeout);
      await pull(tester, finger, upTheList);
      expect(list.offset, startsAt);
      await finger.up();
      await tester.pumpAndSettle();
      expect(picked, [1]);
    });

    testWidgets('held for less than a long press still lets go', (
      tester,
    ) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Week')),
      );
      await tester.pump(kLongPressTimeout ~/ 2);
      await pull(tester, finger, upTheList);
      expect(list.offset, greaterThan(startsAt));
      await finger.up();
      await tester.pumpAndSettle();
      expect(picked, isEmpty);
    });

    testWidgets('is tapped', (tester) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked));
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(picked, [2]);
      expect(list.offset, startsAt);
    });

    testWidgets('dragged along keeps a sideways list still', (tester) async {
      final picked = <int>[];
      await pumpInList(tester, segments(picked), scrolling: Axis.horizontal);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Day')),
      );
      await tester.pump();
      await pull(tester, finger, acrossTheControl);
      expect(list.offset, startsAt);
      await finger.up();
      await tester.pumpAndSettle();
      expect(picked, [2]);
    });
  });

  group('a button', () {
    testWidgets('lets go when the list is scrolled by it', (tester) async {
      final taps = <String>[];
      await pumpInList(tester, button(taps));
      final rest = tester.getSize(find.byKey(inner));
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(inner)),
      );
      await tester.pump();
      await pull(tester, finger, upTheList);
      expect(list.offset, greaterThan(startsAt));
      // The finger is still down, but the glass no longer answers it.
      await settleWhileHeld(tester);
      expect(
        tester.getSize(find.byKey(inner)).width,
        closeTo(rest.width, 0.01),
      );
      await finger.up();
      await tester.pumpAndSettle();
      expect(taps, isEmpty);
    });

    testWidgets('pulled sideways leans, and the list stays still', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpInList(tester, button(taps));
      final rest = tester.getCenter(find.byKey(inner));
      final finger = await tester.startGesture(rest);
      await tester.pump();
      await pull(tester, finger, acrossTheControl);
      await settleWhileHeld(tester);
      expect(tester.getCenter(find.byKey(inner)).dx, greaterThan(rest.dx));
      expect(list.offset, startsAt);
      await finger.up();
      await tester.pumpAndSettle();
      // Pulled that far, it was not tapped.
      expect(taps, isEmpty);
    });

    testWidgets('held for a long press still lets go', (tester) async {
      final taps = <String>[];
      await pumpInList(tester, button(taps));
      final finger = await tester.startGesture(
        tester.getCenter(find.byKey(inner)),
      );
      await tester.pump(kLongPressTimeout);
      await pull(tester, finger, upTheList);
      // A button keeps no finger, however long it is held.
      expect(list.offset, greaterThan(startsAt));
      await finger.up();
      await tester.pumpAndSettle();
      expect(taps, isEmpty);
    });

    testWidgets('is tapped', (tester) async {
      final taps = <String>[];
      await pumpInList(tester, button(taps));
      await tester.tap(find.byKey(inner));
      await tester.pumpAndSettle();
      expect(taps, ['button']);
      expect(list.offset, startsAt);
    });

    testWidgets('leaves a tap to what is inside it', (tester) async {
      final taps = <String>[];
      await pumpInList(
        tester,
        Align(
          child: LiquidGlass(
            interactive: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps.add('inside'),
              child: const SizedBox(key: inner, width: 100, height: 50),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(inner));
      await tester.pumpAndSettle();
      expect(taps, ['inside']);
    });
  });

  group('a slider', () {
    testWidgets('dragged along keeps the list still', (tester) async {
      final changes = <double>[];
      await pumpInList(tester, slider(changes));
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(LiquidGlassSlider)),
      );
      await tester.pump();
      await pull(tester, finger, acrossTheControl);
      await pull(tester, finger, upTheList);
      expect(list.offset, startsAt);
      expect(changes.last, 1);
      await finger.up();
      await tester.pumpAndSettle();
    });

    testWidgets('keeps its value when the list is scrolled by it', (
      tester,
    ) async {
      final changes = <double>[];
      await pumpInList(tester, slider(changes));
      // On the track, well away from the thumb in the middle.
      final finger = await tester.startGesture(
        tester.getRect(find.byType(LiquidGlassSlider)).centerLeft,
      );
      await tester.pump();
      await pull(tester, finger, upTheList);
      expect(list.offset, greaterThan(startsAt));
      await finger.up();
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });

    testWidgets('is tapped', (tester) async {
      final changes = <double>[];
      await pumpInList(tester, slider(changes));
      final track = tester.getRect(find.byType(LiquidGlassSlider));
      // Past the thumb, which is in the middle.
      await tester.tapAt(Offset.lerp(track.center, track.centerRight, 0.5)!);
      await tester.pumpAndSettle();
      expect(changes, [greaterThan(0.5)]);
      expect(list.offset, startsAt);
    });
  });

  group('a switch', () {
    testWidgets('dragged across keeps the list still', (tester) async {
      final changes = <bool>[];
      await pumpInList(tester, toggle(changes));
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(LiquidGlassSwitch)),
      );
      await tester.pump();
      await pull(tester, finger, acrossTheControl);
      await pull(tester, finger, upTheList);
      expect(list.offset, startsAt);
      await finger.up();
      await tester.pumpAndSettle();
      expect(changes, [true]);
    });

    testWidgets('stays as it was when the list is scrolled by it', (
      tester,
    ) async {
      final changes = <bool>[];
      await pumpInList(tester, toggle(changes));
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(LiquidGlassSwitch)),
      );
      await tester.pump();
      await pull(tester, finger, upTheList);
      expect(list.offset, greaterThan(startsAt));
      await finger.up();
      await tester.pumpAndSettle();
      expect(changes, isEmpty);
    });
  });
}
