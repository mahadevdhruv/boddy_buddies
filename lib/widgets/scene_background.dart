import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/progress.dart';
import '../theme/app_theme.dart';
import '../theme/kid_theme.dart';

export '../theme/app_theme.dart' show SceneMood;

/// A full-screen painted scene that sits behind a screen's content.
///
/// Only Flutter's own painting and animation are used: one long, slow
/// [AnimationController] moves the clouds and sun. The scene is wrapped in a
/// [RepaintBoundary] so the content above it is not repainted every frame.
class SceneBackground extends StatefulWidget {
  const SceneBackground({
    super.key,
    required this.child,
    this.mood = SceneMood.day,
    this.tint,
  });

  final Widget child;
  final SceneMood mood;

  /// An optional colour blended into the sky, so a lesson can feel like its
  /// subject without hiding the scenery.
  final Color? tint;

  @override
  State<SceneBackground> createState() => _SceneBackgroundState();
}

class _SceneBackgroundState extends State<SceneBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 60),
  )..repeat();

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calm animations (a grown-up setting) or the phone's own "remove
    // animations" switch freezes the drifting clouds. The scene still paints,
    // so the app looks the same, just still.
    final calm =
        Progress.instance.motionReduced ||
        (MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    if (calm) {
      if (_drift.isAnimating) _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _ScenePainter(
              drift: _drift,
              mood: widget.mood,
              tone: KidColors.scene(widget.mood),
              tint: widget.tint,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter({
    required this.drift,
    required this.mood,
    required this.tone,
    this.tint,
  }) : super(repaint: drift);

  final Animation<double> drift;
  final SceneMood mood;
  final SceneTone tone;
  final Color? tint;

  @override
  void paint(Canvas canvas, Size size) {
    final t = drift.value;
    final rect = Offset.zero & size;

    _paintSky(canvas, rect);

    if (tone.starry) _paintStars(canvas, size, t);

    switch (mood) {
      case SceneMood.day:
      case SceneMood.meadow:
        if (tone.starry) {
          _paintMoon(canvas, size, const Offset(0.80, 0.13), 0.085, t);
        } else {
          _paintSun(canvas, size, const Offset(0.80, 0.13), 0.085, t);
        }
        _paintClouds(canvas, size, t, tone.starry ? 0.22 : 0.55);
        _paintHills(canvas, size, t);
      case SceneMood.ocean:
        if (tone.starry) {
          _paintMoon(canvas, size, const Offset(0.82, 0.12), 0.075, t);
        } else {
          _paintSun(canvas, size, const Offset(0.82, 0.12), 0.075, t);
        }
        _paintClouds(canvas, size, t, tone.starry ? 0.18 : 0.45);
        _paintWater(canvas, size, t);
      case SceneMood.sunset:
        if (tone.starry) {
          _paintMoon(canvas, size, const Offset(0.78, 0.30), 0.13, t);
        } else {
          _paintSun(canvas, size, const Offset(0.78, 0.30), 0.13, t);
        }
        _paintClouds(canvas, size, t, tone.starry ? 0.20 : 0.35, warm: true);
        _paintHills(canvas, size, t, warm: true);
      case SceneMood.calm:
        _paintBokeh(canvas, size, t);
    }
  }

  // ---------------------------------------------------------------------
  // Sky
  // ---------------------------------------------------------------------

  void _paintSky(Canvas canvas, Rect rect) {
    final colors = tone.sky;

    // A lesson's subject colour is blended gently into the top of the sky.
    final top = tint == null ? colors[0] : Color.lerp(colors[0], tint, 0.22)!;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, colors[1], colors[2]],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(rect),
    );
  }

  // ---------------------------------------------------------------------
  // Sun
  // ---------------------------------------------------------------------

  void _paintSun(
    Canvas canvas,
    Size size,
    Offset at,
    double radiusFactor,
    double t,
  ) {
    final center = Offset(at.dx * size.width, at.dy * size.height);
    final radius = radiusFactor * size.shortestSide;
    final pulse = 1 + math.sin(t * math.pi * 2) * 0.02;

    // Warm glow.
    canvas.drawCircle(
      center,
      radius * 3.2 * pulse,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                tone.sunGlow.withValues(alpha: 0.55),
                tone.sunGlow.withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromCircle(center: center, radius: radius * 3.2 * pulse),
            ),
    );

    canvas.drawCircle(
      center,
      radius * pulse,
      Paint()
        ..shader = RadialGradient(colors: [tone.sunCore, tone.sunGlow])
            .createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  /// Night Garden's moon: a soft glow, a bright disc and a shadow bite that
  /// turns it into a crescent.
  void _paintMoon(
    Canvas canvas,
    Size size,
    Offset at,
    double radiusFactor,
    double t,
  ) {
    final center = Offset(at.dx * size.width, at.dy * size.height);
    final radius = radiusFactor * size.shortestSide;
    final pulse = 1 + math.sin(t * math.pi * 2) * 0.02;

    canvas.drawCircle(
      center,
      radius * 3.4 * pulse,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                tone.sunGlow.withValues(alpha: 0.26),
                tone.sunGlow.withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromCircle(center: center, radius: radius * 3.4 * pulse),
            ),
    );

    canvas.drawCircle(
      center,
      radius * pulse,
      Paint()..color = tone.sunCore.withValues(alpha: 0.94),
    );

    canvas.drawCircle(
      center + Offset(radius * 0.42, -radius * 0.22),
      radius * 0.86 * pulse,
      Paint()..color = tone.sky[1],
    );
  }

  /// Small, slowly twinkling stars for Night Garden.
  void _paintStars(Canvas canvas, Size size, double t) {
    const stars = [
      (0.08, 0.10, 1.6, 0.0),
      (0.18, 0.24, 1.1, 1.7),
      (0.29, 0.07, 1.8, 3.1),
      (0.37, 0.19, 1.2, 0.9),
      (0.46, 0.11, 1.4, 4.2),
      (0.55, 0.26, 1.0, 2.4),
      (0.63, 0.06, 1.7, 5.1),
      (0.71, 0.21, 1.2, 1.2),
      (0.86, 0.09, 1.5, 3.7),
      (0.94, 0.28, 1.1, 0.4),
      (0.12, 0.38, 1.3, 2.8),
      (0.52, 0.41, 1.0, 4.8),
      (0.90, 0.44, 1.4, 1.9),
      (0.33, 0.47, 1.1, 5.6),
    ];

    for (final star in stars) {
      final twinkle = 0.55 + 0.45 * math.sin(t * math.pi * 2 + star.$4);
      final center = Offset(star.$1 * size.width, star.$2 * size.height);
      canvas.drawCircle(
        center,
        star.$3 * 1.5,
        Paint()..color = Colors.white.withValues(alpha: 0.75 * twinkle),
      );
      // A faint halo makes the brightest stars feel closer.
      canvas.drawCircle(
        center,
        star.$3 * 4,
        Paint()..color = Colors.white.withValues(alpha: 0.07 * twinkle),
      );
    }
  }

  // ---------------------------------------------------------------------
  // Clouds
  // ---------------------------------------------------------------------

  void _paintClouds(
    Canvas canvas,
    Size size,
    double t,
    double alpha, {
    bool warm = false,
  }) {
    const specs = [
      (0.08, 0.14, 0.55, 0.010),
      (0.45, 0.08, 0.40, 0.006),
      (0.78, 0.22, 0.48, 0.008),
      (0.25, 0.30, 0.32, 0.014),
    ];
    final white = warm
        ? Color.lerp(tone.cloud, tone.sunGlow, 0.35)!
        : tone.cloud;

    for (final spec in specs) {
      final x = ((spec.$1 + t * spec.$4 * 8) % 1.35) - 0.18;
      final center = Offset(x * size.width, spec.$2 * size.height);
      final scale = spec.$3 * size.shortestSide * 0.45;
      _cloud(canvas, center, scale, alpha, white);
    }
  }

  void _cloud(
    Canvas canvas,
    Offset center,
    double scale,
    double alpha,
    Color color,
  ) {
    final body = Paint()..color = color.withValues(alpha: alpha);
    final shade = Paint()
      ..color = KidColors.shade(tone.cloud, -0.30).withValues(alpha: 0.12)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    const puffs = [
      Offset(-0.62, 0.10),
      Offset(-0.24, -0.16),
      Offset(0.18, -0.20),
      Offset(0.58, 0.06),
    ];

    // Soft shadow under each cloud.
    for (final puff in puffs) {
      canvas.drawCircle(center + puff * scale, 0.30 * scale, shade);
    }
    canvas.drawCircle(center, 0.34 * scale, shade);

    // Flat base plus round puffs, like a paper cut-out.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, 0.12 * scale),
          width: 1.55 * scale,
          height: 0.42 * scale,
        ),
        Radius.circular(0.22 * scale),
      ),
      body,
    );
    for (final puff in puffs) {
      canvas.drawCircle(center + puff * scale, 0.28 * scale, body);
    }
  }

  // ---------------------------------------------------------------------
  // Rolling hills
  // ---------------------------------------------------------------------

  void _paintHills(Canvas canvas, Size size, double t, {bool warm = false}) {
    final sway = math.sin(t * math.pi * 2) * size.width * 0.006;

    // Sunset mood already supplies warmer hills in [tone]; the extra blend here
    // just tips the nearest hill a little further into the evening light.
    final far = warm
        ? Color.lerp(tone.hills[0], tone.sunGlow, 0.18)!
        : tone.hills[0];
    final mid = warm
        ? Color.lerp(tone.hills[1], tone.sunGlow, 0.10)!
        : tone.hills[1];
    final near = tone.hills[2];

    _hill(
      canvas,
      size,
      baseY: size.height * 0.80,
      amplitude: size.height * 0.055,
      color: far,
      shift: sway,
    );
    _hill(
      canvas,
      size,
      baseY: size.height * 0.87,
      amplitude: size.height * 0.045,
      color: mid,
      shift: -sway,
    );
    _hill(
      canvas,
      size,
      baseY: size.height * 0.94,
      amplitude: size.height * 0.035,
      color: near,
      shift: sway * 1.6,
    );
  }

  void _hill(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double amplitude,
    required Color color,
    required double shift,
  }) {
    final w = size.width;
    final path = Path()
      ..moveTo(-20, size.height + 20)
      ..lineTo(-20, baseY)
      ..cubicTo(
        w * 0.18 + shift,
        baseY - amplitude * 1.5,
        w * 0.32 + shift,
        baseY + amplitude * 0.6,
        w * 0.50,
        baseY - amplitude * 0.2,
      )
      ..cubicTo(
        w * 0.70 - shift,
        baseY - amplitude * 1.2,
        w * 0.84 - shift,
        baseY + amplitude * 0.8,
        w + 20,
        baseY - amplitude * 0.1,
      )
      ..lineTo(w + 20, size.height + 20)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [KidColors.shade(color, 0.05), KidColors.shade(color, -0.08)],
        ).createShader(Rect.fromLTWH(0, baseY - amplitude, w, size.height)),
    );

    // A lighter rim on top of the hill catches the sun.
    final rim = Path()
      ..moveTo(-20, baseY)
      ..cubicTo(
        w * 0.18 + shift,
        baseY - amplitude * 1.5,
        w * 0.32 + shift,
        baseY + amplitude * 0.6,
        w * 0.50,
        baseY - amplitude * 0.2,
      )
      ..cubicTo(
        w * 0.70 - shift,
        baseY - amplitude * 1.2,
        w * 0.84 - shift,
        baseY + amplitude * 0.8,
        w + 20,
        baseY - amplitude * 0.1,
      );
    canvas.drawPath(
      rim,
      Paint()
        ..color = Colors.white.withValues(alpha: KidColors.isDark ? 0.10 : 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  // ---------------------------------------------------------------------
  // Water for Milo's World
  // ---------------------------------------------------------------------

  void _paintWater(Canvas canvas, Size size, double t) {
    final w = size.width;
    final h = size.height;
    final bands = [
      (0.72, tone.water[0]),
      (0.80, tone.water[1]),
      (0.88, tone.water[2]),
    ];

    for (var i = 0; i < bands.length; i++) {
      final (top, color) = bands[i];
      final baseY = h * top;
      final wave = math.sin(t * math.pi * 2 + i) * h * 0.006;
      final path = Path()..moveTo(0, baseY + wave);
      for (double x = 0; x <= w; x += w / 6) {
        final y =
            baseY +
            math.sin((x / w) * math.pi * 3 + t * math.pi * 2 + i) * h * 0.012;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h + 20)
        ..lineTo(0, h + 20)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [KidColors.shade(color, 0.06), color],
          ).createShader(Rect.fromLTWH(0, baseY, w, h - baseY)),
      );
    }

    // Two tiny islands on the horizon.
    _island(canvas, Offset(w * 0.16, h * 0.74), w * 0.05);
    _island(canvas, Offset(w * 0.86, h * 0.76), w * 0.035);
  }

  void _island(Canvas canvas, Offset center, double radius) {
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, radius * 0.35),
        width: radius * 2.6,
        height: radius * 0.7,
      ),
      Paint()..color = tone.water[1].withValues(alpha: 0.55),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: radius * 2.2,
        height: radius * 0.9,
      ),
      Paint()..color = tone.hills[1],
    );
    canvas.drawCircle(
      center + Offset(0, -radius * 0.25),
      radius * 0.55,
      Paint()..color = tone.hills[0],
    );
  }

  // ---------------------------------------------------------------------
  // Calm bokeh for the grown-ups area
  // ---------------------------------------------------------------------

  void _paintBokeh(Canvas canvas, Size size, double t) {
    final spots = [
      (0.12, 0.10, 0.10, tone.bokeh[0]),
      (0.86, 0.18, 0.16, tone.bokeh[1]),
      (0.22, 0.72, 0.20, tone.bokeh[2]),
      (0.78, 0.86, 0.14, tone.bokeh[3]),
      (0.55, 0.42, 0.07, tone.bokeh[4]),
    ];
    final alpha = KidColors.isDark ? 0.20 : 0.45;
    for (var i = 0; i < spots.length; i++) {
      final (x, y, r, color) = spots[i];
      final float = math.sin(t * math.pi * 2 + i) * size.height * 0.01;
      canvas.drawCircle(
        Offset(x * size.width, y * size.height + float),
        r * size.shortestSide,
        Paint()..color = color.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.mood != mood ||
      old.tint != tint ||
      old.tone != tone ||
      old.drift != drift;
}
