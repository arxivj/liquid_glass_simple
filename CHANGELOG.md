## 0.2.1

- Fixed glass in a scrolling list being worked and scrolled by the same
  finger. It now shares the finger with the list the way Flutter's own
  widgets do: a drag along a tab bar or a segmented control no longer
  scrolls the list, and a drag that does scroll the list makes the glass let
  go. A button isn't tapped and a selection stays where it was.
- A tab bar or a segmented control that is held for a moment keeps the
  finger, as Flutter's own segmented control does.
- Fixed `LiquidGlassSlider` changing its value when a scroll started on it.
- Glass lets go when anything else takes the drag. That includes a
  `GestureDetector` wrapped round it to stop a list scrolling: the list
  stays still, but the glass no longer leans after the finger.

## 0.2.0

- Removed the tab bar's `accessory`. A button beside the bar is now simply a
  `LiquidGlassButton` of its own.

## 0.1.0

First release.

- `LiquidGlass` wraps any widget in glass that refracts, tints and lights
  whatever is behind it.
- Glass can react to touch (`interactive` or `onTap`): it swells, glows under
  your finger, leans the way you drag and wobbles back.
- `LiquidGlassButton`, a glass button.
- `LiquidGlassTabBar`, a tab bar whose selection lifts into a lens you can
  drag between tabs.
- `LiquidGlassSegmentedControl`, the same lens over a row of words.
- `LiquidGlassSwitch` and `LiquidGlassSlider`, whose thumbs turn into a lens
  while you hold them.
- `LiquidGlassSettings`, with `regular`, `clear`, `dark` and `lens` presets.
- Glass inside a `BackdropGroup` shares a single copy of the screen.
