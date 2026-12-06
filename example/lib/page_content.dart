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
  night(
    'Night',
    Icons.nightlight_outlined,
    title: 'Things,\nkept',
    hint: 'Scroll, then press and drag the tab bar.',
  ),
  kit(
    'Kit',
    Icons.widgets_outlined,
    title: 'Kit',
    hint: 'Press anything. Pull it about.',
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

  bool get isDark => this == night;
}

/// What is under the glass of the bar: a page to scroll.
class PageContent extends StatelessWidget {
  const PageContent({
    super.key,
    required this.page,
    required this.glass,
    required this.topInset,
  });

  final PlaygroundPage page;

  /// The glass of the widgets on the Kit page.
  final LiquidGlassSettings glass;

  /// The height of the status bar, which the page starts below.
  final double topInset;

  /// Words keep a margin. Pictures run from edge to edge, so that glass
  /// floating over the page always has a picture behind the whole of it.
  static const _sideMargin = EdgeInsets.symmetric(horizontal: 20);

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

  bool get _hasPhotos =>
      page == PlaygroundPage.shelf || page == PlaygroundPage.night;

  @override
  Widget build(BuildContext context) {
    final textColor = page.isDark ? inkOnNight : ink;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      color: page.isDark ? night : paper,
      child: ScrollConfiguration(
        // Android stretches a list that is pulled past its end, and to do
        // that it draws the list into a buffer of its own. Glass inside the
        // list cannot see out of that buffer, so the Kit page, which has
        // glass in its list, goes without the stretch.
        behavior: ScrollConfiguration.of(
          context,
        ).copyWith(overscroll: page != PlaygroundPage.kit),
        child: ListView(
          // Shelf and Night are the same photographs, so they keep their
          // place between them. Any other page starts from its top.
          key: ValueKey(_hasPhotos ? 'photographs' : page),
          padding: EdgeInsets.only(top: topInset + 22, bottom: 160),
          children: [
            _Title(page: page, color: textColor),
            ...switch (page) {
              PlaygroundPage.patterns => [
                for (final pattern in Pattern.values) _PatternCard(pattern),
              ],
              PlaygroundPage.kit => [
                Padding(padding: _sideMargin, child: KitShowcase(glass: glass)),
              ],
              PlaygroundPage.shelf || PlaygroundPage.night => [
                for (final photo in _photos)
                  _PhotoEntry(photo, textColor: textColor),
              ],
            },
          ],
        ),
      ),
    );
  }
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
