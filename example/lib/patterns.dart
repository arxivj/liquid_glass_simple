import 'package:flutter/widgets.dart';

import 'palette.dart';

/// Pictures with straight edges in them: where glass bends a picture, a
/// straight line shows it at once.
enum Pattern { stripes, grid, rings, type }

class PatternPainter extends CustomPainter {
  const PatternPainter(this.pattern);
  final Pattern pattern;

  @override
  void paint(Canvas canvas, Size size) => switch (pattern) {
    Pattern.stripes => _paintStripes(canvas, size),
    Pattern.grid => _paintGrid(canvas, size),
    Pattern.rings => _paintRings(canvas, size),
    Pattern.type => _paintType(canvas, size),
  };

  /// Black diagonals on yellow.
  void _paintStripes(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF6D34A),
    );
    final black = Paint()..color = ink;
    const spacing = 28.0, thickness = 12.0;
    for (var x = -size.height; x < size.width; x += spacing) {
      final stripe =
          Path()
            ..moveTo(x, size.height)
            ..lineTo(x + size.height, 0)
            ..lineTo(x + size.height + thickness, 0)
            ..lineTo(x + thickness, size.height)
            ..close();
      canvas.drawPath(stripe, black);
    }
  }

  /// Blue graph paper.
  void _paintGrid(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final line =
        Paint()
          ..color = accent
          ..strokeWidth = 1.5;
    const spacing = 20.0;
    for (var x = 0.0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = 0.0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  /// Cream rings on red, spreading from the middle.
  void _paintRings(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE8472F),
    );
    final ring =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..color = const Color(0xFFFFF4E4);
    final middle = size.center(Offset.zero);
    for (var radius = 14.0; radius < size.width; radius += 22) {
      canvas.drawCircle(middle, radius, ring);
    }
  }

  /// A block of pale type on dark green.
  void _paintType(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF1C2B24),
    );
    final words = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: 'bend the light ' * 40,
        style: const TextStyle(
          fontSize: 30,
          height: 1.25,
          letterSpacing: -0.5,
          color: Color(0xFFBFE8C9),
        ),
      ),
    )..layout(maxWidth: size.width + 40);
    words.paint(canvas, const Offset(-12, -6));
  }

  @override
  bool shouldRepaint(PatternPainter old) => old.pattern != pattern;
}
