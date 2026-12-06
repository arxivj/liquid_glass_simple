## 0.1.0

First release.

- `LiquidGlass` wraps any widget in glass that refracts, tints and lights
  whatever is behind it.
- Glass can react to touch (`interactive` or `onTap`): it swells, glows under
  your finger, leans the way you drag and wobbles back.
- `LiquidGlassButton`, a glass button.
- `LiquidGlassTabBar`, a tab bar whose selection lifts into a lens you can
  drag between tabs.
- The tab bar can have an `accessory`: a button beside it that melts into
  the bar while the bar is held.
- `LiquidGlassSegmentedControl`, the same lens over a row of words.
- `LiquidGlassSwitch` and `LiquidGlassSlider`, whose thumbs turn into a lens
  while you hold them.
- `LiquidGlassSettings`, with `regular`, `clear`, `dark` and `lens` presets.
- Glass inside a `BackdropGroup` shares a single copy of the screen.
