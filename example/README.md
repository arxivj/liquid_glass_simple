# liquid_glass_simple example

The smallest app that shows the package: a photo with a glass tab bar over
it. The button beside the bar melts into it while you hold the bar.

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

void main() => runApp(const MaterialApp(home: Home()));

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        // The content comes first. Glass shows what was painted before it.
        Positioned.fill(
          child: Image.asset('assets/photo.jpg', fit: BoxFit.cover),
        ),
        Positioned(
          left: 18,
          right: 18,
          bottom: 32,
          child: LiquidGlassTabBar(
            currentIndex: _tab,
            onChanged: (index) => setState(() => _tab = index),
            tabs: const [
              LiquidGlassTab(icon: Icon(Icons.home_outlined), label: 'Home'),
              LiquidGlassTab(icon: Icon(Icons.search), label: 'Search'),
              LiquidGlassTab(icon: Icon(Icons.person_outline), label: 'Me'),
            ],
            accessory: const Icon(Icons.add),
            onAccessoryTap: () {},
          ),
        ),
      ],
    ),
  );
}
```

## The playground

The app in this folder is a bigger one, for trying everything out:

```sh
flutter run
```

| Tab | Things to try |
| --- | --- |
| Shelf | Scroll the photos under the bar, then press the bar and drag the lens around. Watch the + button melt into the bar while you hold it. |
| Patterns | Straight lines and text, where the bending is easiest to see. |
| Night | The same glass over a dark page. |
| Kit | Every widget in the package, each on a backdrop that shows it off. Press them and pull. |

The round button in the top right opens a panel of sliders for tweaking the
glass settings live. Tap anywhere on the page to close it.

## Where things are

| File | What's in it |
| --- | --- |
| `lib/main.dart` | The screen: a page with glass floating over it. Start here. |
| `lib/kit.dart` | The Kit page: one stage per widget. |
| `lib/round_glass_button.dart` | A round glass button with an icon. |
| `lib/tuning_panel.dart` | The sliders that change the glass. |
| `lib/page_content.dart`, `patterns.dart` | The content that scrolls under the glass. |
| `lib/palette.dart` | Colors. |
| `integration_test/pictures_test.dart` | Takes pictures of the app on a device or a simulator. |
