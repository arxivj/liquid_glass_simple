import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple/src/internal/glass_surface.dart';
import 'package:liquid_glass_simple_example/main.dart';
import 'package:liquid_glass_simple_example/patterns.dart';

Future<void> _font(String family, String file) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final bytes =
      File('$root/bin/cache/artifacts/material_fonts/$file').readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.sublistView(bytes)));
  await loader.load();
}

Future<void> _open(
  WidgetTester tester, {
  String? tab,
  double scroll = 0,
  double screenHeight = 832,
}) async {
  await _font('Roboto', 'Roboto-Regular.ttf');
  await _font('MaterialIcons', 'MaterialIcons-Regular.otf');
  tester.view
    ..physicalSize = Size(384, screenHeight) * 3
    ..devicePixelRatio = 3
    ..padding = const FakeViewPadding(top: 120, bottom: 144);
  addTearDown(tester.view.reset);
  await tester.runAsync(LiquidGlass.precache);
  await tester.pumpWidget(const PlaygroundApp());
  if (tab != null) {
    await tester.tap(
      find.descendant(
        of: find.byType(LiquidGlassTabBar),
        matching: find.text(tab),
      ),
    );
    await tester.pumpAndSettle();
  }
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  if (scroll > 0) {
    await tester.drag(find.byType(ListView), Offset(0, -scroll));
  }
  await tester.pumpAndSettle();
}

/// A list with glass in it, on lines that show whether the glass is where
/// the list has carried it. The playground has no such list of its own: its
/// glass is on pages that hold still.
Future<void> _openGlassInAList(WidgetTester tester) async {
  const screen = Size(384, 600);
  const entryHeight = 400.0;
  const glass = Size(160, 60);
  tester.view
    ..physicalSize = screen * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.runAsync(LiquidGlass.precache);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: BackdropGroup(
          child: ListView(
            children: [
              for (var entry = 0; entry < 3; entry++)
                SizedBox(
                  height: entryHeight,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const CustomPaint(painter: PatternPainter(Pattern.grid)),
                      Center(
                        child: LiquidGlass(
                          child: SizedBox.fromSize(size: glass),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// A picture to look at, written only on --update-goldens: the plain test
/// renderer and Impeller draw the glass differently.
Future<void> _picture(String name) async {
  if (!autoUpdateGoldenFiles) return;
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('renders/$name.png'),
  );
}

/// The screen as it is drawn right now, pixel for pixel.
Future<Uint8List> _pixels(WidgetTester tester) async {
  RenderObject boundary = tester.renderObject(find.byType(MaterialApp));
  while (!boundary.isRepaintBoundary) {
    boundary = boundary.parent!;
  }
  // ignore: invalid_use_of_protected_member
  final layer = boundary.layer! as OffsetLayer;
  final bytes = await tester.runAsync(() async {
    final image = await layer.toImage(boundary.paintBounds);
    return image.toByteData();
  });
  return bytes!.buffer.asUint8List();
}

// flutter test --enable-impeller --update-goldens test/render_test.dart
void main() {
  testWidgets('the shelf at rest', (tester) async {
    await _open(tester);
    expect(tester.takeException(), isNull);
    await _picture('shelf');
  });

  testWidgets('the bar while it is held and dragged', (tester) async {
    await _open(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Shelf')),
    );
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await finger.moveBy(const Offset(3, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);
    await _picture('bar_held');
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the glass page, and its glass pulled sideways and down', (
    tester,
  ) async {
    await _open(tester, tab: 'Glass');
    expect(tester.takeException(), isNull);
    await _picture('glass');
    for (final (name, pull) in const [
      ('glass_pulled_right', Offset(60, 0)),
      ('glass_pulled_down', Offset(0, 60)),
    ]) {
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Wednesday')),
      );
      await tester.pump();
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(pull / 10);
        await tester.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(tester.takeException(), isNull);
      await _picture(name);
      await finger.up();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the glass page by night', (tester) async {
    await _open(tester, tab: 'Glass');
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _picture('glass_by_night');
  });

  testWidgets('patterns', (tester) async {
    await _open(tester, tab: 'Patterns', scroll: 520);
    expect(tester.takeException(), isNull);
    await _picture('patterns');
  });

  testWidgets('a slider held, beside a switch', (tester) async {
    await _open(tester, tab: 'Controls');
    final slider = tester.getRect(find.byType(LiquidGlassSlider));
    final finger = await tester.startGesture(
      Offset(slider.left + slider.width * 0.6, slider.center.dy),
    );
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(tester.takeException(), isNull);
    await _picture('slider_held');
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('glass in a list keeps up with the list as it scrolls', (
    tester,
  ) async {
    await _openGlassInAList(tester);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    await finger.moveBy(const Offset(0, -30));
    await tester.pump(const Duration(milliseconds: 16));
    for (var frame = 0; frame < 2; frame++) {
      await finger.moveBy(const Offset(0, -12));
      await tester.pump(const Duration(milliseconds: 16));
    }
    final whileScrolling = await _pixels(tester);
    // The finger rests. Whatever was a frame behind catches up.
    for (var frame = 0; frame < 4; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final atRest = await _pixels(tester);
    expect(whileScrolling, atRest);
    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the tuning panel, open over the glass page', (tester) async {
    await _open(tester, tab: 'Glass');
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _picture('tuning');
  });

  testWidgets('glass that changes shape is given a new filter', (tester) async {
    await _open(tester);
    // Only where the shader runs. Elsewhere the glass is a fixed blur.
    if (!LiquidGlass.isSupported) return;
    final bar = find.byType(LiquidGlassTabBar);
    ImageFilter? filterOfTheBar() {
      final glass = tester.renderObject(
        find.descendant(of: bar, matching: find.byType(GlassSurface)).first,
      );
      // ignore: invalid_use_of_protected_member
      Layer? layer = glass.debugLayer;
      while (layer is ContainerLayer && layer is! BackdropFilterLayer) {
        layer = layer.firstChild;
      }
      return (layer as BackdropFilterLayer?)?.filter;
    }

    final atRest = filterOfTheBar();
    expect(atRest, isNotNull);
    final finger = await tester.startGesture(
      tester.getCenter(find.descendant(of: bar, matching: find.text('Shelf'))),
    );
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // The bar has swollen. A filter that still equals the old one would be
    // left on screen as it was, on versions of Flutter that compare filters
    // by their shader object alone.
    expect(filterOfTheBar(), isNot(atRest));
    await finger.up();
    await tester.pumpAndSettle();
  });
}
