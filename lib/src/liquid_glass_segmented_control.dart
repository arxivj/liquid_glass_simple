import 'package:flutter/widgets.dart';

import 'internal/lens_bar.dart';
import 'liquid_glass_settings.dart';

/// A glass control for choosing one of a few options.
///
/// ```dart
/// LiquidGlassSegmentedControl(
///   segments: const ['Day', 'Week', 'Month'],
///   currentIndex: index,
///   onChanged: (i) => setState(() => index = i),
/// )
/// ```
///
/// It behaves like a [LiquidGlassTabBar] with words in place of tabs: the
/// selected segment sits on a subtle pill, and pressing the control lifts
/// the pill into a lens that follows the finger.
///
/// The control fills the width it's given and is [height] tall.
class LiquidGlassSegmentedControl extends StatelessWidget {
  const LiquidGlassSegmentedControl({
    super.key,
    required this.segments,
    required this.currentIndex,
    required this.onChanged,
    this.height = 40,
    this.settings = LiquidGlassSettings.regular,
    this.lensSettings = LiquidGlassSettings.lens,
    this.color = const Color(0xFF55565E),
    this.selectedColor = const Color(0xFF141519),
    this.pillColor = const Color(0x14141519),
    this.pillInset = 3,
    this.textStyle,
  }) : assert(segments.length > 1);

  /// The words on the segments.
  final List<String> segments;
  final int currentIndex;
  final ValueChanged<int> onChanged;
  final double height;

  /// The glass the control is made of, and the glass of the lens.
  final LiquidGlassSettings settings;
  final LiquidGlassSettings lensSettings;

  /// The colour of a segment's word, and of the selected one.
  final Color color;
  final Color selectedColor;

  /// The colour of the pill the selected segment rests on.
  final Color pillColor;

  /// The gap between that pill and the edge of the control.
  final double pillInset;

  final TextStyle? textStyle;

  static const _defaultTextStyle = TextStyle(fontSize: 14, height: 1.2);

  @override
  Widget build(BuildContext context) => LensBar(
    cellCount: segments.length,
    cellBuilder:
        (index, nearness) => Semantics(
          button: true,
          selected: index == currentIndex,
          onTap: () => onChanged(index),
          child: Center(
            child: Text(
              segments[index],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textStyle ?? _defaultTextStyle).copyWith(
                color: Color.lerp(color, selectedColor, nearness),
                fontWeight: FontWeight.lerp(
                  FontWeight.w500,
                  FontWeight.w600,
                  nearness,
                ),
              ),
            ),
          ),
        ),
    currentIndex: currentIndex,
    onChanged: onChanged,
    height: height,
    settings: settings,
    lensSettings: lensSettings,
    pillColor: pillColor,
    pillInset: pillInset,
  );
}
