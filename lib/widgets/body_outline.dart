import 'package:flutter/material.dart';

/// Tap regions in normalized coordinates (0.0 to 1.0 of the widget's width and height).
/// Smaller parts come first so they win when they overlap the head.
const Map<String, Rect> bodyRegions = {
  'eye': Rect.fromLTRB(0.34, 0.05, 0.48, 0.16),
  'nose': Rect.fromLTRB(0.45, 0.15, 0.55, 0.21),
  'mouth': Rect.fromLTRB(0.40, 0.22, 0.60, 0.27),
  'hand': Rect.fromLTRB(0.78, 0.42, 0.96, 0.56),
  'foot': Rect.fromLTRB(0.28, 0.88, 0.72, 1.00),
  'leg': Rect.fromLTRB(0.34, 0.62, 0.68, 0.88),
  'tummy': Rect.fromLTRB(0.36, 0.36, 0.64, 0.58),
  'head': Rect.fromLTRB(0.28, 0.00, 0.72, 0.31),
};

class BodyOutline extends StatelessWidget {
  const BodyOutline({super.key, required this.onPart, this.highlight});

  final ValueChanged<String> onPart;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.75,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final p = Offset(
                details.localPosition.dx / size.width,
                details.localPosition.dy / size.height,
              );
              for (final entry in bodyRegions.entries) {
                if (entry.value.contains(p)) {
                  onPart(entry.key);
                  return;
                }
              }
            },
            child: CustomPaint(size: size, painter: _OutlinePainter(highlight)),
          );
        },
      ),
    );
  }
}

class _OutlinePainter extends CustomPainter {
  const _OutlinePainter(this.highlight);
  final String? highlight;

  static final _fill = Paint()..color = const Color(0xFFFFE0C2);
  static final _line = Paint()
    ..color = const Color(0xFF5A4636)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round;
  static final _dark = Paint()..color = const Color(0xFF5A4636);

  Rect _n(Size s, double l, double t, double r, double b) =>
      Rect.fromLTRB(l * s.width, t * s.height, r * s.width, b * s.height);

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(double x, double y) => Offset(x * size.width, y * size.height);

    // Legs and arms (lines)
    canvas.drawLine(p(0.42, 0.60), p(0.40, 0.90), _line);
    canvas.drawLine(p(0.58, 0.60), p(0.60, 0.90), _line);
    canvas.drawLine(p(0.34, 0.36), p(0.16, 0.50), _line);
    canvas.drawLine(p(0.66, 0.36), p(0.84, 0.50), _line);

    // Feet
    canvas.drawOval(_n(size, 0.30, 0.88, 0.48, 0.99), _fill);
    canvas.drawOval(_n(size, 0.30, 0.88, 0.48, 0.99), _line);
    canvas.drawOval(_n(size, 0.54, 0.88, 0.72, 0.99), _fill);
    canvas.drawOval(_n(size, 0.54, 0.88, 0.72, 0.99), _line);

    // Body and right hand
    final body = RRect.fromRectAndRadius(
      _n(size, 0.33, 0.33, 0.67, 0.62),
      const Radius.circular(40),
    );
    canvas.drawRRect(body, _fill);
    canvas.drawRRect(body, _line);
    canvas.drawOval(_n(size, 0.78, 0.42, 0.96, 0.56), _fill);
    canvas.drawOval(_n(size, 0.78, 0.42, 0.96, 0.56), _line);

    // Head
    canvas.drawOval(_n(size, 0.28, 0.00, 0.72, 0.31), _fill);
    canvas.drawOval(_n(size, 0.28, 0.00, 0.72, 0.31), _line);

    // Face
    canvas.drawCircle(p(0.41, 0.10), size.width * 0.02, _dark);
    canvas.drawCircle(p(0.59, 0.10), size.width * 0.02, _dark);
    canvas.drawOval(_n(size, 0.46, 0.16, 0.54, 0.20), _dark);
    canvas.drawArc(
      _n(size, 0.42, 0.20, 0.58, 0.27),
      0.2,
      3.14 - 0.4,
      false,
      _line,
    );

    // Green glow on the hinted part
    if (highlight != null) {
      final r = bodyRegions[highlight!]!;
      final glow = Paint()
        ..color = Colors.green
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          _n(size, r.left, r.top, r.right, r.bottom),
          const Radius.circular(16),
        ),
        glow,
      );
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) => old.highlight != highlight;
}
