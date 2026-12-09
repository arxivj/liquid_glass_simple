import 'package:flutter/material.dart';
import 'package:liquid_glass_simple/liquid_glass_simple.dart';

import 'palette.dart';
import 'patterns.dart';

// Every glass widget in the package, one to a stage, each on a backdrop that
// shows it off. They are on two pages, the glass to pull about and the
// controls, and neither page scrolls: glass can be pulled any way only
// where no list is waiting to take the finger.
//
// Each stage holds exactly what the example for that widget in the README
// builds, so the clips there and the code under them agree.

/// The Glass page: a piece of glass and a glass button.
class GlassShowcase extends StatelessWidget {
  const GlassShowcase({
    super.key,
    required this.glass,
    required this.labelColor,
  });

  /// The glass the pieces are made of.
  final LiquidGlassSettings glass;
  final Color labelColor;

  @override
  Widget build(BuildContext context) => _Stages(
    labelColor: labelColor,
    stages: [
      _Stage(
        widgetName: 'LiquidGlass',
        height: 190,
        // Straight lines, and room all round: pull the glass any way and
        // watch it stretch and the lines bend with it.
        backdrop: const CustomPaint(painter: PatternPainter(Pattern.grid)),
        glass: _SoftGlass(glass: glass),
      ),
      _Stage(
        widgetName: 'LiquidGlassButton',
        height: 150,
        // A photograph: this is where the bend at the rim shows best.
        backdrop: Image.asset('assets/teapot_red.jpg', fit: BoxFit.cover),
        glass: LiquidGlassButton(
          settings: glass,
          semanticLabel: 'Save',
          onPressed: () {},
          child: const SizedBox.square(
            dimension: 56,
            child: Icon(Icons.check, color: ink),
          ),
        ),
      ),
    ],
  );
}

/// The Controls page: a segmented control, a slider and a switch.
class ControlsShowcase extends StatelessWidget {
  const ControlsShowcase({super.key, required this.labelColor});

  final Color labelColor;

  @override
  Widget build(BuildContext context) => _Stages(
    labelColor: labelColor,
    stages: [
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
    ],
  );
}

/// Stages one above another.
class _Stages extends StatelessWidget {
  const _Stages({required this.stages, required this.labelColor});

  final List<_Stage> stages;
  final Color labelColor;

  // Glass under a BackdropGroup shares one copy of the screen, and that copy
  // is taken when the first of the glass is painted. Anything painted later
  // is not in it. So all the backdrops are painted first, in one column, and
  // all the glass after them, in a second column laid out the same way.
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Column(
        children: [
          for (final stage in stages)
            _StageBackdrop(stage, labelColor: labelColor),
        ],
      ),
      Column(children: [for (final stage in stages) _StageGlass(stage)]),
    ],
  );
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
  const _StageBackdrop(this.stage, {required this.labelColor});
  final _Stage stage;
  final Color labelColor;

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
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: labelColor,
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

/// A piece of glass to play with: press it, pull it any way, let it go.
class _SoftGlass extends StatelessWidget {
  const _SoftGlass({required this.glass});
  final LiquidGlassSettings glass;

  @override
  Widget build(BuildContext context) => LiquidGlass(
    settings: glass,
    interactive: true,
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      child: Text('Wednesday', style: TextStyle(fontSize: 19, color: ink)),
    ),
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
