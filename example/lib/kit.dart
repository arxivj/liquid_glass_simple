import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'palette.dart';
import 'patterns.dart';
import 'round_glass_button.dart';

/// The Kit page: every glass widget in the package, each on a backdrop that
/// shows it off.
class KitShowcase extends StatelessWidget {
  const KitShowcase({super.key, required this.glass});

  /// The glass the buttons and the capsules are made of.
  final LiquidGlassSettings glass;

  @override
  Widget build(BuildContext context) {
    final stages = [
      _Stage(
        widgetName: 'LiquidGlassButton',
        height: 160,
        // A photograph: this is where the bend at the rim shows best.
        backdrop: Image.asset('assets/teapot_red.jpg', fit: BoxFit.cover),
        glass: _Buttons(glass: glass),
      ),
      _Stage(
        widgetName: 'LiquidGlass',
        height: 120,
        // Straight lines: pull a capsule and watch them lean with it.
        backdrop: const CustomPaint(painter: PatternPainter(Pattern.grid)),
        glass: _Capsules(glass: glass),
      ),
      _Stage(
        widgetName: 'LiquidGlassSegmentedControl',
        height: 110,
        backdrop: Image.asset('assets/sneakers_blue.jpg', fit: BoxFit.cover),
        glass: const _Segments(),
      ),
      const _Stage(
        widgetName: 'LiquidGlassSlider  ·  LiquidGlassSwitch',
        height: 92,
        // Soft colour: the thin tracks stay easy to see, and a held thumb
        // has something to show through its lens.
        backdrop: DecoratedBox(decoration: BoxDecoration(gradient: aurora)),
        glass: _SwitchAndSlider(),
      ),
    ];

    // Glass under a BackdropGroup shares one copy of the screen, and that
    // copy is taken when the first of the glass is painted. Anything painted
    // later is not in it. So all the backdrops are painted first, in one
    // column, and all the glass after them, in a second column laid out the
    // same way.
    return Stack(
      children: [
        Column(children: [for (final stage in stages) _StageBackdrop(stage)]),
        Column(children: [for (final stage in stages) _StageGlass(stage)]),
      ],
    );
  }
}

/// One exhibit: a widget of the package, and what it is shown against.
class _Stage {
  const _Stage({
    required this.widgetName,
    required this.height,
    required this.backdrop,
    required this.glass,
  });

  final String widgetName;
  final double height;
  final Widget backdrop;
  final Widget glass;

  /// The room for the name above a stage, and the gap below it.
  static const labelHeight = 26.0;
  static const gapBelow = 18.0;
}

/// The name of a stage and its backdrop.
class _StageBackdrop extends StatelessWidget {
  const _StageBackdrop(this.stage);
  final _Stage stage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: _Stage.gapBelow),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: _Stage.labelHeight,
          child: Text(
            stage.widgetName,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: ink,
            ),
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(height: stage.height, child: stage.backdrop),
        ),
      ],
    ),
  );
}

/// The glass of a stage, in the middle of where its backdrop is.
class _StageGlass extends StatelessWidget {
  const _StageGlass(this.stage);
  final _Stage stage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: _Stage.labelHeight,
      bottom: _Stage.gapBelow,
    ),
    child: SizedBox(height: stage.height, child: Center(child: stage.glass)),
  );
}

/// Two round buttons and one with words on it.
class _Buttons extends StatelessWidget {
  const _Buttons({required this.glass});
  final LiquidGlassSettings glass;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      RoundGlassButton(
        icon: Icons.chevron_left_rounded,
        label: 'Back',
        settings: glass,
        iconSize: 26,
        onPressed: () {},
      ),
      const SizedBox(width: 12),
      // A button is as large as its child, whatever the child is.
      LiquidGlassButton(
        settings: glass,
        onPressed: () {},
        child: const SizedBox(
          height: 46,
          child: Padding(
            padding: EdgeInsets.only(left: 18, right: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Wednesday', style: TextStyle(fontSize: 17, color: ink)),
                SizedBox(width: 4),
                Icon(Icons.expand_more_rounded, size: 20, color: ink),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      RoundGlassButton(
        icon: Icons.favorite_border_rounded,
        label: 'Favourite',
        settings: glass,
        onPressed: () {},
      ),
    ],
  );
}

/// Two capsules, each one pane of glass with several things on it. Press a
/// capsule anywhere and the whole of it swells, leans after the finger and
/// settles.
class _Capsules extends StatefulWidget {
  const _Capsules({required this.glass});
  final LiquidGlassSettings glass;

  @override
  State<_Capsules> createState() => _CapsulesState();
}

class _CapsulesState extends State<_Capsules> {
  static const _height = 52.0;
  static const _tools = [
    Icons.photo_camera_outlined,
    Icons.mic_none_rounded,
    Icons.sell_outlined,
  ];

  var _day = 14;

  void _stepDay(int by) =>
      setState(() => _day = math.min(31, math.max(1, _day + by)));

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      LiquidGlass(
        settings: widget.glass,
        // No onTap needed: `interactive` alone makes it react to touch.
        interactive: true,
        child: SizedBox(
          height: _height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final tool in _tools)
                  SizedBox(width: 44, child: Icon(tool, size: 22, color: ink)),
              ],
            ),
          ),
        ),
      ),
      const SizedBox(width: 28),
      LiquidGlass(
        settings: widget.glass,
        interactive: true,
        child: SizedBox(
          height: _height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _stepDay(-1),
                icon: const Icon(Icons.chevron_left_rounded),
                color: ink,
              ),
              SizedBox(
                width: 26,
                child: Text(
                  '$_day',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: ink),
                ),
              ),
              IconButton(
                onPressed: () => _stepDay(1),
                icon: const Icon(Icons.chevron_right_rounded),
                color: ink,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// A choice of three. Press it and the selection lifts into a lens, as on
/// the tab bar.
class _Segments extends StatefulWidget {
  const _Segments();

  @override
  State<_Segments> createState() => _SegmentsState();
}

class _SegmentsState extends State<_Segments> {
  var _range = 1;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 250,
    child: LiquidGlassSegmentedControl(
      segments: const ['Day', 'Week', 'Month'],
      currentIndex: _range,
      onChanged: (index) => setState(() => _range = index),
    ),
  );
}

/// A slider and a switch. Hold either and its thumb lifts into a lens.
class _SwitchAndSlider extends StatefulWidget {
  const _SwitchAndSlider();

  @override
  State<_SwitchAndSlider> createState() => _SwitchAndSliderState();
}

class _SwitchAndSliderState extends State<_SwitchAndSlider> {
  var _level = 0.4;
  var _isOn = true;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 22),
    child: Row(
      children: [
        Expanded(
          child: LiquidGlassSlider(
            value: _level,
            onChanged: (value) => setState(() => _level = value),
          ),
        ),
        const SizedBox(width: 20),
        LiquidGlassSwitch(
          value: _isOn,
          onChanged: (value) => setState(() => _isOn = value),
        ),
      ],
    ),
  );
}
