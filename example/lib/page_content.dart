import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'kit.dart';
import 'palette.dart';
import 'patterns.dart';

/// The pages of the playground: something worth looking at through glass.
enum PlaygroundPage {
  shelf(
    'Shelf',
    Icons.auto_stories_outlined,
    title: 'Things,\nkept',
    hint: 'Scroll, then press and drag the tab bar.',
  ),
  patterns(
    'Patterns',
    Icons.grid_view_rounded,
    title: 'Patterns',
    hint: 'Straight lines show the bend best.',
  ),
  glass(
    'Glass',
    Icons.water_drop_outlined,
    title: 'Glass',
    hint: 'Press anything. Pull it about.',
  ),
  controls(
    'Controls',
    Icons.toggle_on_outlined,
    title: 'Controls',
    hint: 'Drag a lens. Hold a thumb.',
  );

  const PlaygroundPage(
    this.label,
    this.icon, {
    required this.title,
    required this.hint,
  });

  /// The name and the icon on its tab.
  final String label;
  final IconData icon;

  /// The large words at the head of the page, and the line under them.
  final String title;
  final String hint;

  /// Whether the page is a list to scroll under the bar. The others hold
  /// still, so that the glass on them can be pulled any way: with nothing to
  /// scroll, nothing takes the finger away from it.
  bool get scrolls => this == shelf || this == patterns;
}

/// What is under the glass of the bar: a page to scroll, or one that holds
/// still with glass of its own on it.
class PageContent extends StatelessWidget {
  const PageContent({
    super.key,
    required this.page,
    required this.glass,
    required this.topInset,
    required this.isDark,
  });

  final PlaygroundPage page;

  /// The glass of the widgets on the Glass page.
  final LiquidGlassSettings glass;

  /// Whether the page is shown by night: light words on a dark ground.
  final bool isDark;

  /// The height of the status bar, which the page starts below.
  final double topInset;

  /// Words keep a margin. Pictures run from edge to edge, so that glass
  /// floating over the page always has a picture behind the whole of it.
  static const _sideMargin = EdgeInsets.symmetric(horizontal: 20);

  /// The gap between the status bar and the title, and the room left at the
  /// foot of the page for the bar that floats over it.
  static const _gapAboveTitle = 22.0;
  static const _roomForTheBar = 160.0;

  static const _photos = [
    _Photo('chair_yellow', 'A chair for the corner', 'Sunday'),
    _Photo('macarons', 'Four left by evening', 'Saturday'),
    _Photo('teapot_red', 'The red teapot', 'Friday'),
    _Photo('sneakers_blue', 'Blue, and already muddy', 'Thursday'),
    _Photo('sunglasses', 'For a brighter month', 'Tuesday'),
    _Photo('mug_steam', 'First cup', 'Monday'),
    _Photo('bottle_purple', 'Desk water', 'Last week'),
    _Photo('latte_swan', 'A swan, briefly', 'Last week'),
  ];

  Color get _textColor => isDark ? inkOnNight : ink;

  EdgeInsets get _padding =>
      EdgeInsets.only(top: topInset + _gapAboveTitle, bottom: _roomForTheBar);

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 320),
    color: isDark ? night : paper,
    child: switch (page) {
      PlaygroundPage.shelf => _pageToScroll([
        for (final photo in _photos) _PhotoEntry(photo, textColor: _textColor),
      ]),
      PlaygroundPage.patterns => _pageToScroll([
        for (final pattern in Pattern.values) _PatternCard(pattern),
      ]),
      PlaygroundPage.glass => _pageThatHoldsStill(
        GlassShowcase(glass: glass, labelColor: _textColor),
      ),
      PlaygroundPage.controls => _pageThatHoldsStill(
        ControlsShowcase(labelColor: _textColor),
      ),
    },
  );

  Widget _pageToScroll(List<Widget> entries) => ListView(
    // Every page starts from its top.
    key: ValueKey(page),
    padding: _padding,
    children: [_Title(page: page, color: _textColor), ...entries],
  );

  /// A page with no list in it. On a screen too short for the whole of it,
  /// the page is shown smaller instead of being scrolled.
  Widget _pageThatHoldsStill(Widget showcase) => Padding(
    padding: _padding,
    child: LayoutBuilder(
      builder:
          (context, screen) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: screen.maxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Title(page: page, color: _textColor),
                  Padding(padding: _sideMargin, child: showcase),
                ],
              ),
            ),
          ),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.page, required this.color});
  final PlaygroundPage page;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: PageContent._sideMargin,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          page.title,
          style: TextStyle(
            fontSize: 54,
            height: 0.98,
            letterSpacing: -1.6,
            fontWeight: FontWeight.w300,
            color: color,
          ),
        ),
        const SizedBox(height: 10),
        Text(page.hint, style: const TextStyle(fontSize: 15, color: quiet)),
        const SizedBox(height: 22),
      ],
    ),
  );
}

class _Photo {
  const _Photo(this.file, this.title, this.day);
  final String file;
  final String title;
  final String day;
}

class _PhotoEntry extends StatelessWidget {
  const _PhotoEntry(this.photo, {required this.textColor});
  final _Photo photo;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.asset('assets/${photo.file}.jpg', fit: BoxFit.cover),
      ),
      Padding(
        padding: PageContent._sideMargin,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Text(
              photo.title,
              style: TextStyle(
                fontSize: 26,
                height: 1.1,
                letterSpacing: -0.4,
                fontWeight: FontWeight.w400,
                color: textColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(photo.day, style: const TextStyle(fontSize: 13, color: quiet)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    ],
  );
}

class _PatternCard extends StatelessWidget {
  const _PatternCard(this.pattern);
  final Pattern pattern;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: SizedBox(
      height: 240,
      width: double.infinity,
      child: CustomPaint(painter: PatternPainter(pattern)),
    ),
  );
}
