# liquid_glass_simple

Liquid glass for Flutter that reacts when you touch it.

<p>
  <img src="doc/tab_bar.webp" width="48%" alt="A glass tab bar: the lens is dragged across the tabs, pulled past the end of the bar, and carried back">
  <img src="doc/scroll.webp" width="48%" alt="Photos scrolling under the glass tab bar">
</p>
<p>
  <img src="doc/glass.webp" width="48%" alt="A piece of glass pulled right, down and round, stretching each way">
  <img src="doc/button.webp" width="48%" alt="A round glass button swelling and glowing as it is pressed">
</p>
<p>
  <img src="doc/segmented_control.webp" width="48%" alt="A glass segmented control with a lens dragged across">
  <img src="doc/slider_switch.webp" width="48%" alt="A slider and a switch whose thumbs turn into lenses while held">
</p>

Wrap any widget in `LiquidGlass` and it turns into a piece of glass. The
edges bend whatever is behind them and catch a thin line of light. Press it
and it swells a little, glows under your finger, leans the way you drag, and
wobbles back into place when you let go.

The package also comes with a tab bar, a segmented control, a switch and a
slider built from the same glass.

## Getting started

```sh
flutter pub add liquid_glass_simple
```

You'll need Flutter 3.29 or newer. The effect runs on Impeller, which is
already the default renderer on iOS and Android.

## A first example

```dart
import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // 1. The content you want to see through the glass.
      Positioned.fill(child: Image.asset('assets/photo.jpg', fit: BoxFit.cover)),

      // 2. The glass. It comes after the content in the Stack.
      Positioned(
        right: 20,
        bottom: 40,
        child: LiquidGlassButton(
          onPressed: () {},
          child: const SizedBox.square(
            dimension: 56,
            child: Icon(Icons.add),
          ),
        ),
      ),
    ],
  );
}
```

There's really only one thing to keep in mind: **glass can only show what was
painted before it.** In a `Stack`, that means the glass goes after the
content it sits on top of.

## Widgets

| Widget | What it is |
| --- | --- |
| [`LiquidGlass`](#liquidglass) | Glass around any widget. |
| [`LiquidGlassButton`](#liquidglassbutton) | A glass button. |
| [`LiquidGlassTabBar`](#liquidglasstabbar) | A tab bar with a lens you can drag. |
| [`LiquidGlassSegmentedControl`](#liquidglasssegmentedcontrol) | The same lens over a row of words. |
| [`LiquidGlassSwitch`](#liquidglassswitch-and-liquidglassslider) | A switch whose thumb turns into a lens. |
| [`LiquidGlassSlider`](#liquidglassswitch-and-liquidglassslider) | A slider whose thumb turns into a lens. |

### LiquidGlass

A piece of glass around its child. It's the same size as the child.

<img src="doc/glass.webp" width="360" alt="A piece of glass over graph paper, stretching the way a finger pulls it and wobbling back">

```dart
LiquidGlass(
  interactive: true,
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16),
    child: Text('Wednesday'),
  ),
)
```

| Parameter | What it does | Default |
| --- | --- | --- |
| `child` | The widget that sits on the glass. | none |
| `radius` | Corner radius. | fully rounded (a capsule or a circle) |
| `settings` | How the glass looks. See [Customizing the look](#customizing-the-look). | `LiquidGlassSettings.regular` |
| `interactive` | Whether the glass reacts to touch. | `false` |
| `onTap` | Called when the glass is tapped. Setting it also makes the glass interactive. | none |
| `semanticLabel` | The label screen readers announce. | none |
| `grouped` | Whether the glass shares a copy of the screen with its neighbours. See [Performance](#performance). | `true` |

### LiquidGlassButton

This is just `LiquidGlass` with an `onPressed`. It exists so that you find it
when you go looking for a button.

<img src="doc/button.webp" width="360" alt="A round glass button over a photo, swelling and glowing as it is pressed">

```dart
LiquidGlassButton(
  onPressed: save,
  semanticLabel: 'Save',
  child: const SizedBox.square(dimension: 56, child: Icon(Icons.check)),
)
```

### LiquidGlassTabBar

At rest, the selected tab sits on a subtle pill. Press the bar and the pill
lifts into a clear lens that bends and magnifies the tabs underneath, while
the whole bar swells slightly. The lens follows your finger and settles on
the nearest tab when you let go. Tap a tab on the far side and the lens
glides over to it.

Pull the lens past the end of the bar and it follows less and less, like
something on a rubber band. Throw it and it stretches on the way, then gets
squeezed for a moment as it lands.

<img src="doc/tab_bar.webp" width="360" alt="The lens of a glass tab bar dragged across the tabs and pulled past the end of the bar">

```dart
LiquidGlassTabBar(
  currentIndex: index,
  onChanged: (i) => setState(() => index = i),
  tabs: const [
    LiquidGlassTab(icon: Icon(Icons.auto_stories_outlined), label: 'Shelf'),
    LiquidGlassTab(icon: Icon(Icons.grid_view_rounded), label: 'Patterns'),
    LiquidGlassTab(icon: Icon(Icons.water_drop_outlined), label: 'Glass'),
    LiquidGlassTab(icon: Icon(Icons.toggle_on_outlined), label: 'Controls'),
  ],
)
```

| Parameter | What it does | Default |
| --- | --- | --- |
| `height` | Height of the bar. It fills the width it's given. | `62` |
| `settings` | The glass the bar is made of. | `LiquidGlassSettings.regular` |
| `lensSettings` | The glass the lens is made of. | `LiquidGlassSettings.lens` |
| `color`, `selectedColor` | Icon and label colors. | dark grays |
| `pillColor` | Color of the pill under the selected tab. | a faint gray |
| `pillInset` | Gap between the pill and the edge of the bar. | `4` |
| `labelStyle` | Text style for the labels. | 11 px |

### LiquidGlassSegmentedControl

The tab bar's little sibling: a row of words instead of tabs, with the same
lens.

<img src="doc/segmented_control.webp" width="360" alt="A glass segmented control: Day, Week, Month, with a lens dragged across">

```dart
LiquidGlassSegmentedControl(
  segments: const ['Day', 'Week', 'Month'],
  currentIndex: index,
  onChanged: (i) => setState(() => index = i),
)
```

It takes the same `settings`, `lensSettings`, colors and `pillInset` as the
tab bar, plus a `textStyle`. The default `height` is 40.

### LiquidGlassSwitch and LiquidGlassSlider

The thumb is a plain white pill until you hold it. Then it swells into a lens
and you can see the track through it.

<img src="doc/slider_switch.webp" width="360" alt="A slider and a switch whose thumbs turn into lenses while held">

```dart
LiquidGlassSwitch(
  value: isOn,
  onChanged: (value) => setState(() => isOn = value),
)

LiquidGlassSlider(
  value: volume,
  onChanged: (value) => setState(() => volume = value),
)
```

The slider goes from 0 to 1 unless you give it a `min` and a `max`. Both
widgets take an `activeColor` and a `trackColor`.

## Glass in a scrolling list

A finger that lands on glass in a list is either working the glass or
scrolling the list, never both. Which of the two is settled the way it is
for Flutter's own widgets, so glass never gets in the way of a scroll.

- A drag along a tab bar, a segmented control, a switch or a slider belongs
  to that control, and the list stays still.
- A tab bar or a segmented control that has been held for a moment keeps the
  finger, whichever way it then moves.
- Any other drag scrolls the list and takes the finger away from the glass.
  It lets go: a button isn't tapped, a selection stays where it was, and a
  slider keeps its value.

## Customizing the look

Everything about how the glass looks lives in `LiquidGlassSettings`. Pick a
preset and override whatever you need:

```dart
LiquidGlass(
  settings: LiquidGlassSettings.regular.copyWith(frost: 6, veil: 0.3),
  child: child,
)
```

| Preset | Use it for |
| --- | --- |
| `regular` | Bars and buttons. Clear glass with a strong bend at the edge. |
| `clear` | Just the bend, the edge light and the shadow. No tint, no blur. |
| `dark` | A dark control that needs to stand out from lighter glass. |
| `lens` | The lens a selection lifts into: clear, deep and slightly magnifying. |

| Setting | What it controls |
| --- | --- |
| `rimWidth` | How far in from the edge the glass bends the background. |
| `depth` | How thick the glass is. Thicker glass bends more. |
| `curve` | The profile of the edge. 2 is a round shoulder. Higher values stay flat longer and drop off sharply. |
| `refractiveIndex` | 1 doesn't bend light at all. 1.5 is window glass. |
| `zoom` | How much the glass magnifies what's behind it. |
| `dispersion` | How far red and blue separate at the edge. |
| `frost` | Blur radius under the glass. 0 is perfectly clear. |
| `tint`, `veil` | The color of the glass, and how much of that color covers the background. |
| `veilAdapt` | Adds extra veil over backgrounds that would make the content on the glass hard to read. |
| `saturation` | How vivid the background looks through the glass. |
| `rimLight`, `rimLightWidth`, `innerGlow`, `lightAngle` | The light the edge catches, and the direction it comes from. |
| `shadowColor`, `shadowBlur`, `shadowOffset`, `outline` | The drop shadow, and a hairline around the glass. |

## Performance

Before glass can bend the screen behind it, it has to copy that screen. That
copy is almost the entire cost of the effect, and by default every piece of
glass makes its own.

If you have several pieces of glass on one screen, put them under Flutter's
`BackdropGroup` and they'll share a single copy:

```dart
BackdropGroup(
  child: Stack(
    children: [
      const Positioned.fill(child: Feed()),
      const Positioned(top: 60, left: 20, child: LiquidGlass(child: BackIcon())),
      Positioned(bottom: 30, left: 20, right: 20, child: LiquidGlassTabBar(...)),
    ],
  ),
)
```

One catch: the shared copy is taken when the first piece of glass in the
group is painted, so anything painted after that isn't in it. If a piece of
glass sits **on top of other glass** and should show it, it needs to opt out
and take its own copy:

```dart
LiquidGlass(grouped: false, child: panelOverOtherGlass)
```

You don't need to do this for the lens of the tab bar or the segmented
control, or for the switch and slider thumbs. They handle it themselves, and only while they're lifted.

## Limitations

- **Impeller only.** On Skia and the web (anywhere `LiquidGlass.isSupported`
  is false), you get a tinted blur instead of refraction.
- **Glass can't see out of an offscreen buffer.** Inside an `Opacity` below
  1, a `ShaderMask`, or as the child of another `LiquidGlass`, it won't show
  anything outside that widget.
- **Glass inside a list on Android.** Android stretches a list when you pull
  it past its end, and it does that by drawing the list into an offscreen
  buffer. If you put glass inside a scrolling list, turn the stretch off for
  that list: wrap it in a `ScrollConfiguration` with
  `ScrollConfiguration.of(context).copyWith(overscroll: false)`. Glass that
  floats over a list (a tab bar, say) isn't affected.
- **No rotation.** Translating and scaling glass works. Rotating it doesn't.
- **The first frame or two.** Until the shader has loaded, glass shows up as
  a plain blur. To avoid that, `await LiquidGlass.precache()` before
  `runApp`.

## How it works

For every pixel of the glass, a fragment shader works out which point of the
background you'd see if you looked straight down through the glass at that
spot. In the flat middle it's the point underneath. Near the edge the surface
slopes, so the ray bends and lands a little further in. The motion is all
springs.

There's a longer write-up in [doc/how-it-works.md](doc/how-it-works.md), along
with a map of the source. The code is written to be read, so have a look.

## Example app

The `example/` folder is a small playground: photos and patterns to scroll
under the glass, a tab bar to drag around, two pages that hold still with
every widget in the package on them, and sliders for tweaking the glass
settings live. All the clips on
this page were recorded in it, on a phone.

<img src="doc/kit.png" width="600" alt="The Glass and the Controls pages of the example app, with every widget on its own backdrop">

```sh
cd example
flutter run
```

## License

MIT
