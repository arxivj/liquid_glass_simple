// Takes pictures of the playground on a real device or a simulator, where
// the glass is drawn by the renderer people will actually see it with.
//
//   flutter test integration_test/pictures_test.dart -d <device>
//
// The pictures are written to the app's temporary folder; the test prints
// where that is. On a simulator, which shares the computer's disk, you can
// name a folder of your own instead:
//
//   flutter test integration_test/pictures_test.dart -d <simulator> \
//       --dart-define=OUT=/path/to/a/folder

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';
import 'package:liquid_glass_simple_example/main.dart';

late Directory _folder;

/// Saves the screen as it is drawn right now.
Future<void> _picture(WidgetTester tester, String name) async {
  final view = tester.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.layer! as OffsetLayer;
  // The view's layer is already in the screen's own pixels.
  final image = await layer.toImage(
    Offset.zero & view.flutterView.physicalSize,
  );
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(
    '${_folder.path}/$name.png',
  ).writeAsBytes(png!.buffer.asUint8List());
}

Future<void> _frames(WidgetTester tester, int count) async {
  for (var i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('pictures of the playground', (tester) async {
    const chosen = String.fromEnvironment('OUT');
    _folder = Directory(
      chosen.isEmpty ? '${Directory.systemTemp.path}/pictures' : chosen,
    )..createSync(recursive: true);
    // ignore: avoid_print
    print('PICTURES ${_folder.path}');
    // ignore: avoid_print
    print('SHADER ${LiquidGlass.isSupported ? 'supported' : 'not supported'}');

    await LiquidGlass.precache();
    await tester.pumpWidget(const PlaygroundApp());
    await tester.pump(const Duration(seconds: 1));
    final bar = find.byType(LiquidGlassTabBar);
    Finder tab(String label) =>
        find.descendant(of: bar, matching: find.text(label));

    // Shelf: photographs under the bar.
    await tester.drag(find.byType(ListView), const Offset(0, -420));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await _picture(tester, 'shelf');

    // The same screen is held for a while, so that a screenshot of the
    // simulator itself can be taken from outside and compared.
    File('${_folder.path}/holding').writeAsStringSync('shelf');
    await tester.pump(const Duration(seconds: 6));

    // The bar, held and dragged.
    var finger = await tester.startGesture(tester.getCenter(tab('Shelf')));
    await tester.pump();
    for (var i = 0; i < 30; i++) {
      await finger.moveBy(const Offset(3, 0));
      await tester.pump(const Duration(milliseconds: 8));
    }
    await _frames(tester, 20);
    await _picture(tester, 'bar_held');
    await finger.up();
    await tester.pumpAndSettle();

    // Patterns.
    await tester.tap(tab('Patterns'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -520));
    await tester.pumpAndSettle();
    await _picture(tester, 'patterns');

    // Glass, then a piece of it under a finger.
    await tester.tap(tab('Glass'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await _picture(tester, 'glass');
    finger = await tester.startGesture(
      tester.getCenter(find.text('Wednesday')),
    );
    await tester.pump();
    await finger.moveBy(const Offset(40, 0));
    await _frames(tester, 30);
    await _picture(tester, 'glass_held');
    await finger.up();
    await tester.pumpAndSettle();

    // Controls, then a slider thumb, held.
    await tester.tap(tab('Controls'));
    await tester.pumpAndSettle();
    final slider = tester.getRect(find.byType(LiquidGlassSlider));
    finger = await tester.startGesture(
      Offset(slider.left + slider.width * 0.6, slider.center.dy),
    );
    await _frames(tester, 24);
    await _picture(tester, 'slider_held');
    await finger.up();
    await tester.pumpAndSettle();

    // The tuning panel.
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await _picture(tester, 'tuning');
  });
}
