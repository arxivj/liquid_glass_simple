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
