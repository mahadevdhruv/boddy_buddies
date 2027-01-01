import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/theme/app_theme.dart';
import 'package:body_buddies/widgets/buddy/buddy_head.dart';
import 'package:body_buddies/widgets/buddy/buddy_mood.dart';
import 'package:body_buddies/widgets/buddy/buddy_pose.dart';

/// Developer tool: paints the launcher icon, the adaptive-icon foreground and
/// the splash picture straight from the same buddy painter the app uses, so the
/// icon on the home screen is literally the friend inside the app.
///
/// Run with `ICON_GEN=1 flutter test test/icon_gen_test.dart`. Skipped in the
/// normal suite, like the other developer tools.
void main() {
  test('draw the launcher icons', () async {
    if (Platform.environment['ICON_GEN'] != '1') return;
    const res = 'android/app/src/main/res';

    // The square icon each Android density wants, in pixels.
    const legacy = <String, int>{
      'mipmap-mdpi': 48,
      'mipmap-hdpi': 72,
      'mipmap-xhdpi': 96,
      'mipmap-xxhdpi': 144,
      'mipmap-xxxhdpi': 192,
    };
    // An adaptive icon is a 108 dp square whose middle 72 dp is safe.
    const adaptive = <String, int>{
      'mipmap-mdpi': 108,
      'mipmap-hdpi': 162,
      'mipmap-xhdpi': 216,
      'mipmap-xxhdpi': 324,
      'mipmap-xxxhdpi': 432,
    };

    for (final entry in legacy.entries) {
      final px = entry.value;
      await _write('$res/${entry.key}/ic_launcher.png', px, (canvas, size) {
        _paintIcon(canvas, size);
      });
    }
    for (final entry in adaptive.entries) {
      final px = entry.value;
      await _write(
        '$res/${entry.key}/ic_launcher_foreground.png',
        px,
        (canvas, size) => _paintForeground(canvas, size),
      );
    }
    // One large copy for the splash, so the launch screen shows the same art.
    await _write('$res/drawable-nodpi/launch_icon.png', 384, (canvas, size) {
      _paintIcon(canvas, size);
    });

    // A drawn icon is only useful if it is actually opaque where it should be:
    // the square fills its shape, and the adaptive foreground stays inside the
    // safe circle so no phone mask can clip an ear.
    final square = await _alpha(
      192,
      (canvas, size) => _paintIcon(canvas, size),
    );
    expect(
      square.coverage,
      greaterThan(0.90),
      reason: 'the square icon should fill its rounded shape',
    );
    final foreground = await _alpha(
      432,
      (canvas, size) => _paintForeground(canvas, size),
    );
    expect(foreground.coverage, greaterThan(0.10));
    expect(
      foreground.maxRadius,
      lessThan(0.60),
      reason: 'adaptive art must stay inside the 66 dp safe circle',
    );
    // ignore: avoid_print
    print(
      'square ${(square.coverage * 100).toStringAsFixed(1)}% opaque, '
      'foreground ${(foreground.coverage * 100).toStringAsFixed(1)}% opaque '
      'within r=${foreground.maxRadius.toStringAsFixed(2)}',
    );
  });
}

/// How much of a drawing is painted, and how far its ink reaches from the
/// middle (as a fraction of the half-width).
Future<({double coverage, double maxRadius})> _alpha(
  int px,
  void Function(Canvas canvas, Size size) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paint(canvas, Size(px.toDouble(), px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final bytes = data!.buffer.asUint8List();
  final half = px / 2;
  var painted = 0;
  var maxRadius = 0.0;
  for (var y = 0; y < px; y++) {
    for (var x = 0; x < px; x++) {
      if (bytes[(y * px + x) * 4 + 3] <= 8) continue;
      painted++;
      final dx = (x + 0.5 - half) / half;
      final dy = (y + 0.5 - half) / half;
      final r = math.sqrt(dx * dx + dy * dy);
      if (r > maxRadius) maxRadius = r;
    }
  }
  return (coverage: painted / (px * px), maxRadius: maxRadius);
}

/// Paints a rounded storybook square: sky, sun, hills and Milo's head.
void _paintIcon(Canvas canvas, Size size) {
  final s = size.width;
  final palette = AppPalettes.meadow;
  final bounds = Rect.fromLTWH(0, 0, s, size.height);
  final shape = RRect.fromRectAndRadius(bounds, Radius.circular(s * 0.24));

  canvas.save();
  canvas.clipRRect(shape);
  canvas.drawRect(
    bounds,
    Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [palette.skyTop, palette.skyMid, palette.skyBottom],
        stops: const [0, 0.55, 1],
      ).createShader(bounds),
  );

  // A warm sun, the same one the meadow scene paints.
  canvas.drawCircle(
    Offset(s * 0.80, s * 0.17),
    s * 0.13,
    Paint()..color = palette.sunGlow.withValues(alpha: 0.55),
  );
  canvas.drawCircle(
    Offset(s * 0.80, s * 0.17),
    s * 0.085,
    Paint()..color = palette.sunCore,
  );

  // Two rounded hills so the icon still reads as the app's meadow.
  final far = Path()
    ..moveTo(-s * 0.10, s * 0.86)
    ..quadraticBezierTo(s * 0.34, s * 0.62, s * 0.86, s * 0.84)
    ..quadraticBezierTo(s * 0.95, s * 0.86, s * 1.05, s * 0.85)
    ..lineTo(s * 1.05, s * 1.05)
    ..lineTo(-s * 0.10, s * 1.05)
    ..close();
  canvas.drawPath(far, Paint()..color = palette.hills[1]);
  final near = Path()
    ..moveTo(-s * 0.10, s * 0.96)
    ..quadraticBezierTo(s * 0.50, s * 0.80, s * 1.05, s * 0.95)
    ..lineTo(s * 1.05, s * 1.05)
    ..lineTo(-s * 0.10, s * 1.05)
    ..close();
  canvas.drawPath(near, Paint()..color = palette.hills[2]);

  // Milo's whole head, centred so the ears keep clear of the rounded corners.
  const headFraction = 0.66;
  final head = s * headFraction;
  canvas.save();
  canvas.translate((s - head) / 2, s * 0.50 - head / 2);
  BuddyHeadPainter(
    character: BuddyCharacter.milo,
    mood: BuddyMood.happy,
    outfit: MiloOutfit.none,
    pose: BuddyPose.still,
  ).paint(canvas, Size(head, head));
  canvas.restore();
  canvas.restore();
}

/// The adaptive foreground: transparent, with only the head inside the safe
/// circle, so any phone mask (circle, squircle, teardrop) crops nothing.
void _paintForeground(Canvas canvas, Size size) {
  final s = size.width;
  final head = s * 0.52;
  canvas.save();
  canvas.translate((s - head) / 2, (s - head) / 2);
  BuddyHeadPainter(
    character: BuddyCharacter.milo,
    mood: BuddyMood.happy,
    outfit: MiloOutfit.none,
    pose: BuddyPose.still,
  ).paint(canvas, Size(head, head));
  canvas.restore();
}

Future<void> _write(
  String path,
  int px,
  void Function(Canvas canvas, Size size) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paint(canvas, Size(px.toDouble(), px.toDouble()));
  final image = await recorder.endRecording().toImage(px, px);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('wrote $path (${px}px)');
}
