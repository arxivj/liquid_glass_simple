import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'page_content.dart';
import 'palette.dart';
import 'round_glass_button.dart';
import 'tuning_panel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _drawBehindTheSystemBars();
  // Optional. With the shader loaded before the first frame, glass is glass
  // from the start instead of a plain blur for a frame or two.
  await LiquidGlass.precache();
  runApp(const PlaygroundApp());
}

void _drawBehindTheSystemBars() {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarIconBrightness: Brightness.dark,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
}

class PlaygroundApp extends StatelessWidget {
  const PlaygroundApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: accent),
    ),
    home: const Playground(),
  );
}

/// One screen: a page to scroll, and glass floating over it.
class Playground extends StatefulWidget {
  const Playground({super.key});

  @override
  State<Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<Playground> {
  static const _sideMargin = 18.0;
  static const _barHeight = 62.0;
  static const _gapBesideBar = 12.0;
  static const _headerButton = 46.0;
  static const _gapBesideHeaderButton = 8.0;

  var _page = PlaygroundPage.shelf;
  var _isTuning = false;
  var _isDark = false;

  /// The glass of the bar and the buttons, as the tuning panel has set it.
  var _glass = LiquidGlassSettings.regular;

  @override
  Widget build(BuildContext context) {
    final safeArea = MediaQuery.paddingOf(context);
    final headerTop = safeArea.top + 10;

    return Scaffold(
      // Glass copies the screen behind it, and that copy is what it costs.
      // Under a BackdropGroup all the glass on this screen shares one copy.
      body: BackdropGroup(
        child: Stack(
          children: [
            // 1. The page. Glass shows what was painted before it, so the
            //    page comes first.
            Positioned.fill(
              child: GestureDetector(
                // While the tuning panel is open, a tap on the page closes
                // it. The bar and the glass on the page still work.
                onTap: _isTuning ? _closeTuning : null,
                child: PageContent(
                  page: _page,
                  glass: _glass,
                  topInset: safeArea.top,
                  isDark: _isDark,
                ),
              ),
            ),

            // 2. The glass over it.
            Positioned(
              top: headerTop,
              right: _sideMargin,
              child: RoundGlassButton(
                icon: _isTuning ? Icons.close_rounded : Icons.tune_rounded,
                label: _isTuning ? 'Close' : 'Tune the glass',
                settings: _glass,
                diameter: _headerButton,
                onPressed: () => setState(() => _isTuning = !_isTuning),
              ),
            ),
            // Day or night for the page. It makes way for the tuning panel,
            // which opens where it is.
            if (!_isTuning)
              Positioned(
                top: headerTop,
                right: _sideMargin + _headerButton + _gapBesideHeaderButton,
                child: RoundGlassButton(
                  icon:
                      _isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                  label: _isDark ? 'Show by day' : 'Show by night',
                  settings: _glass,
                  diameter: _headerButton,
                  onPressed: () => setState(() => _isDark = !_isDark),
                ),
              ),
            Positioned(
              left: _sideMargin,
              right: _sideMargin,
              bottom: safeArea.bottom + 16,
              child: _buildBar(),
            ),
            // The panel sits at the head of the page, beside its button and
            // over the title, so the glass it changes stays in view.
            if (_isTuning)
              Positioned(
                top: headerTop,
                left: _sideMargin,
                right: _sideMargin + _headerButton + _gapBesideHeaderButton,
                child: TuningPanel(
                  glass: _glass,
                  onChanged: (glass) => setState(() => _glass = glass),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _closeTuning() => setState(() => _isTuning = false);

  /// The tab bar, with a dark button beside it.
  ///
  /// The bar comes last, so it is drawn over the button: held at the last
  /// tab, the lens swells a little past the end of the bar, and it should
  /// pass over the button, not under it.
  Widget _buildBar() => Stack(
    children: [
      Align(
        alignment: Alignment.centerRight,
        child: RoundGlassButton(
          icon: Icons.add_rounded,
          label: 'Add',
          settings: LiquidGlassSettings.dark,
          diameter: _barHeight,
          iconSize: 28,
          iconColor: Colors.white,
          onPressed: () {},
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: _barHeight + _gapBesideBar),
        child: LiquidGlassTabBar(
          height: _barHeight,
          settings: _glass,
          currentIndex: _page.index,
          onChanged:
              (index) => setState(() => _page = PlaygroundPage.values[index]),
          tabs: [
            for (final page in PlaygroundPage.values)
              LiquidGlassTab(icon: Icon(page.icon), label: page.label),
          ],
        ),
      ),
    ],
  );
}
