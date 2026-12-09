import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'internal/finger_response.dart';
import 'internal/glass_shader.dart';
import 'internal/glass_surface.dart';
import 'liquid_glass_settings.dart';

/// A piece of glass around its [child].
///
/// ```dart
/// LiquidGlass(child: Icon(Icons.search))
/// ```
///
/// The glass is the same size as its child. It bends, tints and lights
/// whatever was painted before it, so in a [Stack] it has to come after the
/// content it sits on top of.
///
/// Set [interactive], or give it an [onTap], and the glass reacts to touch:
/// it swells when pressed, glows under the finger, leans the way it is
/// dragged and wobbles back when released.
///
/// Glass never gets in the way of a scroll. In a scrolling list, a drag that
/// scrolls the list takes the finger away from the glass: it lets go, and it
/// isn't tapped.
///
/// Glass can't see out of an offscreen buffer. Inside an [Opacity] below 1,
/// a [ShaderMask], or as the child of another [LiquidGlass], it won't show
/// anything outside that widget.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    this.settings = LiquidGlassSettings.regular,
    this.radius = double.infinity,
    this.interactive = false,
    this.onTap,
    this.semanticLabel,
    this.grouped = true,
    this.child,
  });

  /// How the glass looks.
  final LiquidGlassSettings settings;

  /// Corner radius. Fully rounded by default, which gives a capsule, or a
  /// circle when the child is square.
  final double radius;

  /// Whether the glass reacts to touch. It always does when [onTap] is set.
  final bool interactive;

  /// Called when the glass is tapped.
  final VoidCallback? onTap;

  /// The label screen readers announce.
  final String? semanticLabel;

  /// Whether the glass shares a copy of the screen with the other glass
  /// under the nearest [BackdropGroup].
  ///
  /// Copying the screen is the expensive part of glass, and outside a group
  /// every piece makes its own copy. Put the glass on one screen under a
  /// [BackdropGroup] and it all shares a single copy.
  ///
  /// That copy is taken when the first piece of glass in the group is
  /// painted, so nothing painted after that is in it. Turn this off for
  /// glass that sits on top of other glass and should show it, such as a
  /// lens over a bar.
  final bool grouped;

  final Widget? child;

  /// Loads the shader. Await this before `runApp` and the very first frame
  /// is already glass. Otherwise glass shows up as a plain blur for a frame
  /// or two.
  static Future<void> precache() => GlassShader.load();

  /// False where the engine can't run the shader (Skia and the web). There,
  /// glass is drawn as a tinted blur instead.
  static bool get isSupported => GlassShader.isSupported;

  bool get _reactsToTouch => interactive || onTap != null;

  @override
  Widget build(BuildContext context) {
    if (!_reactsToTouch) return _surface();
    return FingerResponse(
      onTap: onTap,
      semanticLabel: semanticLabel,
      glassBuilder: (touch) => _surface(touch: touch),
    );
  }

  Widget _surface({ValueListenable<TouchOnGlass>? touch}) => GlassSurface(
    settings: settings,
    radius: radius,
    sharesBackdrop: grouped,
    touch: touch,
    child: child,
  );
}
