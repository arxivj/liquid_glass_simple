import 'package:flutter/widgets.dart';

import 'internal/lens_bar.dart';
import 'liquid_glass_settings.dart';

/// One tab of a [LiquidGlassTabBar].
@immutable
class LiquidGlassTab {
  const LiquidGlassTab({required this.icon, required this.label});
  final Widget icon;
  final String label;
}

/// A glass tab bar.
///
/// ```dart
/// LiquidGlassTabBar(
///   currentIndex: index,
///   onChanged: (i) => setState(() => index = i),
///   tabs: const [
///     LiquidGlassTab(icon: Icon(Icons.home_outlined), label: 'Home'),
///     LiquidGlassTab(icon: Icon(Icons.search), label: 'Search'),
///   ],
/// )
/// ```
///
/// At rest, the selected tab sits on a subtle pill. Press the bar and the
/// pill lifts into a clear lens that bends and magnifies the tabs underneath,
/// while the whole bar swells slightly. The lens follows the finger and
/// settles on the nearest tab when released. Tap a tab on the far side and
/// the lens glides over to it.
///
/// Give it an [accessory] and a round button appears beside the bar, made of
/// the same glass. The two stand apart at rest and melt together while the
/// bar is held:
///
/// ```dart
/// LiquidGlassTabBar(
///   // ...
///   accessory: const Icon(Icons.add),
///   onAccessoryTap: () {},
/// )
/// ```
///
/// The bar fills the width it's given and is [height] tall.
class LiquidGlassTabBar extends StatelessWidget {
  const LiquidGlassTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onChanged,
    this.accessory,
    this.onAccessoryTap,
    this.accessorySemanticLabel,
    this.height = 62,
    this.settings = LiquidGlassSettings.regular,
    this.lensSettings = LiquidGlassSettings.lens,
    this.color = const Color(0xFF55565E),
    this.selectedColor = const Color(0xFF141519),
    this.pillColor = const Color(0x14141519),
    this.pillInset = 4,
    this.labelStyle,
  }) : assert(tabs.length > 1);

  final List<LiquidGlassTab> tabs;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  /// What goes in the round button beside the bar, usually an icon. Leave it
  /// out and there is no button.
  final Widget? accessory;

  /// Called when the accessory is tapped.
  final VoidCallback? onAccessoryTap;

  /// The label screen readers announce for the accessory.
  final String? accessorySemanticLabel;

  final double height;

  /// The glass the bar is made of, and the glass of the lens.
  final LiquidGlassSettings settings;
  final LiquidGlassSettings lensSettings;

  /// The colour of a tab's icon and label, and of the selected one.
  final Color color;
  final Color selectedColor;

  /// The colour of the pill the selected tab rests on.
  final Color pillColor;

  /// The gap between that pill and the edge of the bar.
  final double pillInset;

  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) => LensBar(
    cellCount: tabs.length,
    cellBuilder:
        (index, nearness) => _TabLabel(
          tab: tabs[index],
          nearness: nearness,
          isSelected: index == currentIndex,
          color: color,
          selectedColor: selectedColor,
          labelStyle: labelStyle,
          onSelected: () => onChanged(index),
        ),
    currentIndex: currentIndex,
    onChanged: onChanged,
    height: height,
    settings: settings,
    lensSettings: lensSettings,
    pillColor: pillColor,
    pillInset: pillInset,
    accessory:
        accessory == null
            ? null
            : IconTheme.merge(
              data: IconThemeData(color: selectedColor, size: 26),
              child: accessory!,
            ),
    onAccessoryTap: onAccessoryTap,
    accessorySemanticLabel: accessorySemanticLabel,
  );
}

/// The icon and the label of one tab. They take the selected colour as the
/// lens comes near.
class _TabLabel extends StatelessWidget {
  const _TabLabel({
    required this.tab,
    required this.nearness,
    required this.isSelected,
    required this.color,
    required this.selectedColor,
    required this.labelStyle,
    required this.onSelected,
  });

  final LiquidGlassTab tab;
  final double nearness;
  final bool isSelected;
  final Color color;
  final Color selectedColor;
  final TextStyle? labelStyle;
  final VoidCallback onSelected;

  static const _defaultLabelStyle = TextStyle(fontSize: 11, height: 1.2);

  @override
  Widget build(BuildContext context) {
    final ink = Color.lerp(color, selectedColor, nearness)!;
    final weight = FontWeight.lerp(FontWeight.w500, FontWeight.w600, nearness);
    return Semantics(
      button: true,
      selected: isSelected,
      label: tab.label,
      onTap: onSelected,
      child: ExcludeSemantics(
        child: IconTheme.merge(
          data: IconThemeData(color: ink, size: 24),
          child: DefaultTextStyle.merge(
            style: (labelStyle ?? _defaultLabelStyle).copyWith(
              color: ink,
              fontWeight: weight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [tab.icon, const SizedBox(height: 2), Text(tab.label)],
            ),
          ),
        ),
      ),
    );
  }
}
