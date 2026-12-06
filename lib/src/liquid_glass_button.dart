import 'package:flutter/widgets.dart';

import 'liquid_glass.dart';
import 'liquid_glass_settings.dart';

/// A glass button.
///
/// ```dart
/// LiquidGlassButton(
///   onPressed: () {},
///   child: Icon(Icons.add),
/// )
/// ```
///
/// This is a [LiquidGlass] with an `onTap`. It exists so that you find it
/// when you go looking for a button.
class LiquidGlassButton extends StatelessWidget {
  const LiquidGlassButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.settings = LiquidGlassSettings.regular,
    this.radius = double.infinity,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final LiquidGlassSettings settings;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => LiquidGlass(
    settings: settings,
    radius: radius,
    interactive: true,
    onTap: onPressed,
    semanticLabel: semanticLabel,
    child: child,
  );
}
