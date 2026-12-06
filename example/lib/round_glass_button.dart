import 'package:flutter/widgets.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'palette.dart';

/// A round button of glass with an icon in it.
class RoundGlassButton extends StatelessWidget {
  const RoundGlassButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.settings = LiquidGlassSettings.regular,
    this.diameter = 46,
    this.iconSize = 22,
    this.iconColor = ink,
  });

  final IconData icon;

  /// What a screen reader says for it.
  final String label;
  final VoidCallback onPressed;
  final LiquidGlassSettings settings;
  final double diameter;
  final double iconSize;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => LiquidGlassButton(
    settings: settings,
    semanticLabel: label,
    onPressed: onPressed,
    child: SizedBox.square(
      dimension: diameter,
      child: Icon(icon, size: iconSize, color: iconColor),
    ),
  );
}
