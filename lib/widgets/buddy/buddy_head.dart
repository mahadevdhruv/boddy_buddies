import 'package:flutter/material.dart';

import '../../data/models.dart';
import 'buddy_mood.dart';
import 'buddy_palette.dart';
import 'buddy_pose.dart';

/// Draws one friend's head in a square box.
///
/// The head is the same art that the app shipped with before full bodies: the
/// ears, eyes, muzzle, beak and mood all live here. A full body simply draws
/// this head, scaled, on top of a shared body. [mouthOpen] and [blink] are the
/// only animated parts; everything else changes with [mood].
///
/// When [scarf] is false the scarf is skipped, because a full body draws it at
/// the neck instead of at the bottom of the head.
void paintBuddyHead(
  Canvas canvas,
  Size size, {
  required BuddyCharacter character,
  required BuddyMood mood,
  double mouthOpen = 0,
  double blink = 0,
  MiloOutfit outfit = MiloOutfit.none,
  bool scarf = true,
}) {
  final w = size.width;
  final h = size.height;
  final palette = BuddyPalette.of(character);
  final open = mouthOpen.clamp(0.0, 1.0);

  final fur = Paint()..color = palette.fur;
  final muzzle = Paint()..color = palette.muzzle;
  final ink = Paint()..color = palette.ink;
  final nose = Paint()..color = palette.nose;
  final cheek = Paint()..color = palette.cheek;
  final accent = Paint()..color = palette.accent ?? palette.nose;
  final shine = Paint()..color = const Color(0xFFFFFFFF);
  final tongue = Paint()..color = const Color(0xFFFF6F91);
  final mouthLine = Paint()
    ..color = palette.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = w * 0.03
    ..strokeCap = StrokeCap.round;

  Rect oval(double l, double t, double r, double b) =>
      Rect.fromLTWH(l * w, t * h, (r - l) * w, (b - t) * h);

  // 1. Ears, hats, antennae and other head extras, drawn behind the head.
  switch (character) {
    case BuddyCharacter.milo:
      canvas.drawOval(oval(0.10, 0.05, 0.38, 0.45), fur);
      canvas.drawOval(oval(0.62, 0.05, 0.90, 0.45), fur);
    case BuddyCharacter.lulu:
      // Long bunny ears with pink insides. They start at the top of the head
      // box so they stay inside the painted area.
      canvas.drawOval(oval(0.26, 0.00, 0.44, 0.48), fur);
      canvas.drawOval(oval(0.56, 0.00, 0.74, 0.48), fur);
      final inner = Paint()..color = const Color(0xFFFFC1D6);
      canvas.drawOval(oval(0.30, 0.06, 0.40, 0.42), inner);
      canvas.drawOval(oval(0.60, 0.06, 0.70, 0.42), inner);
    case BuddyCharacter.bao:
      // Round black panda ears.
      canvas.drawCircle(Offset(w * 0.24, h * 0.15), w * 0.13, ink);
      canvas.drawCircle(Offset(w * 0.76, h * 0.15), w * 0.13, ink);
    case BuddyCharacter.pip:
      // A little feather tuft and two dark flippers.
      canvas.drawCircle(Offset(w * 0.50, h * 0.10), w * 0.055, fur);
      canvas.drawOval(oval(0.02, 0.48, 0.18, 0.86), ink);
      canvas.drawOval(oval(0.82, 0.48, 0.98, 0.86), ink);
    case BuddyCharacter.rosie:
      // Antenna with a glowing ball.
      canvas.drawLine(
        Offset(w * 0.5, h * 0.12),
        Offset(w * 0.5, h * 0.24),
        Paint()
          ..color = palette.ink
          ..strokeWidth = w * 0.025
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(Offset(w * 0.5, h * 0.10), w * 0.055, accent);
    case BuddyCharacter.tiko:
      // A turtle shell behind the head, with little round ears.
      canvas.drawOval(oval(0.08, 0.02, 0.92, 0.62), accent);
      canvas.drawOval(oval(0.24, 0.08, 0.76, 0.50), muzzle);
      canvas.drawOval(oval(0.18, 0.32, 0.32, 0.48), fur);
      canvas.drawOval(oval(0.68, 0.32, 0.82, 0.48), fur);
    case BuddyCharacter.ollie:
      // Two feather tufts.
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.28, h * 0.28)
          ..lineTo(w * 0.18, h * 0.04)
          ..lineTo(w * 0.42, h * 0.18)
          ..close(),
        fur,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.72, h * 0.28)
          ..lineTo(w * 0.82, h * 0.04)
          ..lineTo(w * 0.58, h * 0.18)
          ..close(),
        fur,
      );
    case BuddyCharacter.kiki:
      // Big monkey ears with pale insides.
      canvas.drawCircle(Offset(w * 0.20, h * 0.36), w * 0.14, fur);
      canvas.drawCircle(Offset(w * 0.80, h * 0.36), w * 0.14, fur);
      canvas.drawCircle(Offset(w * 0.20, h * 0.36), w * 0.08, muzzle);
      canvas.drawCircle(Offset(w * 0.80, h * 0.36), w * 0.08, muzzle);
    case BuddyCharacter.zuri:
      // Pointed zebra ears and a dark mane.
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.26, h * 0.30)
          ..lineTo(w * 0.18, h * 0.03)
          ..lineTo(w * 0.44, h * 0.20)
          ..close(),
        fur,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.74, h * 0.30)
          ..lineTo(w * 0.82, h * 0.03)
          ..lineTo(w * 0.56, h * 0.20)
          ..close(),
        fur,
      );
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset(w * (0.32 + i * 0.09), h * 0.16),
          w * 0.045,
          ink,
        );
      }
    case BuddyCharacter.fern:
      // Soft deer ears and two little antlers.
      canvas.drawOval(oval(0.10, 0.16, 0.30, 0.44), fur);
      canvas.drawOval(oval(0.70, 0.16, 0.90, 0.44), fur);
      final antler = Paint()
        ..color = palette.accent ?? palette.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..strokeCap = StrokeCap.round;
      for (final x in [0.34, 0.66]) {
        final dir = x < 0.5 ? -1.0 : 1.0;
        canvas.drawLine(
          Offset(w * x, h * 0.18),
          Offset(w * (x + dir * 0.07), h * 0.01),
          antler,
        );
        canvas.drawLine(
          Offset(w * (x + dir * 0.02), h * 0.10),
          Offset(w * (x + dir * 0.11), h * 0.06),
          antler,
        );
      }
    case BuddyCharacter.nila:
      // A fan of peacock crest feathers.
      for (var i = 0; i < 5; i++) {
        final dx = (i - 2) * 0.075;
        canvas.drawOval(
          oval(
            0.5 + dx - 0.038,
            0.01 + (i.isEven ? 0.0 : 0.03),
            0.5 + dx + 0.038,
            0.24 + (i.isEven ? 0.0 : 0.03),
          ),
          i.isEven ? accent : fur,
        );
      }
    case BuddyCharacter.coco:
      // Rounded camel ears and a little hump behind the head.
      canvas.drawOval(oval(0.08, 0.14, 0.28, 0.38), fur);
      canvas.drawOval(oval(0.72, 0.14, 0.92, 0.38), fur);
      canvas.drawOval(oval(0.28, 0.02, 0.72, 0.26), accent);
    case BuddyCharacter.pixel:
      // Pointy cat ears with pink insides.
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.18, h * 0.30)
          ..lineTo(w * 0.24, h * 0.02)
          ..lineTo(w * 0.44, h * 0.20)
          ..close(),
        fur,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.82, h * 0.30)
          ..lineTo(w * 0.76, h * 0.02)
          ..lineTo(w * 0.56, h * 0.20)
          ..close(),
        fur,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.24, h * 0.26)
          ..lineTo(w * 0.27, h * 0.09)
          ..lineTo(w * 0.39, h * 0.20)
          ..close(),
        Paint()..color = const Color(0xFFFFC1D6),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.76, h * 0.26)
          ..lineTo(w * 0.73, h * 0.09)
          ..lineTo(w * 0.61, h * 0.20)
          ..close(),
        Paint()..color = const Color(0xFFFFC1D6),
      );
  }

  // 2. Head. Rosie has a friendly square robot head with a screen.
  if (character == BuddyCharacter.rosie) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        oval(0.16, 0.20, 0.84, 0.84),
        Radius.circular(w * 0.16),
      ),
      fur,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        oval(0.24, 0.30, 0.76, 0.66),
        Radius.circular(w * 0.08),
      ),
      muzzle,
    );
    // Side bolts.
    canvas.drawCircle(Offset(w * 0.14, h * 0.52), w * 0.035, ink);
    canvas.drawCircle(Offset(w * 0.86, h * 0.52), w * 0.035, ink);
  } else {
    canvas.drawOval(oval(0.15, 0.18, 0.85, 0.80), fur);
  }

  // 3. Muzzle or face patch.
  switch (character) {
    case BuddyCharacter.kiki:
      canvas.drawOval(oval(0.27, 0.38, 0.73, 0.80), muzzle);
    case BuddyCharacter.pip:
      // A white penguin face.
      canvas.drawOval(oval(0.24, 0.32, 0.76, 0.82), muzzle);
    case BuddyCharacter.ollie:
      // Owl facial discs.
      canvas.drawCircle(Offset(w * 0.36, h * 0.42), w * 0.17, muzzle);
      canvas.drawCircle(Offset(w * 0.64, h * 0.42), w * 0.17, muzzle);
    case BuddyCharacter.rosie:
      break; // the screen is the face
    case BuddyCharacter.nila:
      // A pale peacock face patch around the eyes.
      canvas.drawOval(oval(0.29, 0.36, 0.71, 0.78), muzzle);
    case BuddyCharacter.milo:
    case BuddyCharacter.lulu:
    case BuddyCharacter.bao:
    case BuddyCharacter.tiko:
    case BuddyCharacter.zuri:
    case BuddyCharacter.fern:
    case BuddyCharacter.coco:
    case BuddyCharacter.pixel:
      canvas.drawOval(oval(0.33, 0.52, 0.67, 0.76), muzzle);
  }

  // 4. Eyes (pandas get big black patches first, robots get glowing ones).
  if (character == BuddyCharacter.bao) {
    for (final x in [0.36, 0.64]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * x, h * 0.40),
          width: w * 0.22,
          height: h * 0.26,
        ),
        ink,
      );
    }
  }
  if (character == BuddyCharacter.rosie) {
    final eye = Paint()..color = palette.accent ?? palette.ink;
    for (final x in [0.36, 0.64]) {
      canvas.save();
      canvas.translate(w * x, h * 0.42);
      canvas.scale(1, (1 - blink * 0.9).clamp(0.08, 1.0));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.12,
            height: w * 0.12,
          ),
          Radius.circular(w * 0.03),
        ),
        eye,
      );
      canvas.restore();
    }
  } else if (character == BuddyCharacter.ollie) {
    for (final x in [0.36, 0.64]) {
      _paintEye(
        canvas,
        center: Offset(w * x, h * 0.42),
        radius: w * 0.075,
        ink: ink,
        shine: shine,
        blink: blink,
        lidWidth: w * 0.04,
      );
    }
  } else if (mood == BuddyMood.sleepy || mood == BuddyMood.proud) {
    // Content, closed eyes: drooping for sleepy, lifted for proud.
    final lid = Paint()
      ..color = palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.03
      ..strokeCap = StrokeCap.round;
    final up = mood == BuddyMood.proud;
    for (final x in [0.36, 0.64]) {
      final lidPath = Path()
        ..moveTo(w * (x - 0.055), h * (up ? 0.42 : 0.38))
        ..quadraticBezierTo(
          w * x,
          h * (up ? 0.34 : 0.44),
          w * (x + 0.055),
          h * (up ? 0.42 : 0.38),
        );
      canvas.drawPath(lidPath, lid);
    }
  } else {
    for (final x in [0.36, 0.64]) {
      _paintEye(
        canvas,
        center: Offset(w * x, h * 0.40),
        radius: w * 0.05,
        ink: ink,
        shine: shine,
        blink: blink,
        lidWidth: w * 0.03,
      );
    }
  }

  // 5. Nose, beak or robot nose.
  switch (character) {
    case BuddyCharacter.pip:
    case BuddyCharacter.ollie:
    case BuddyCharacter.nila:
      // Orange beaks; the peacock's is golden. The lower half opens a little
      // while the friend is talking, like a chirp.
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.43, h * 0.55)
          ..lineTo(w * 0.57, h * 0.55)
          ..lineTo(w * 0.50, h * 0.65)
          ..close(),
        nose,
      );
      if (open > 0.04) {
        canvas.save();
        canvas.translate(w * 0.5, h * 0.55);
        canvas.rotate(open * 0.4);
        canvas.translate(-w * 0.5, -h * 0.55);
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.44, h * 0.55)
            ..lineTo(w * 0.56, h * 0.55)
            ..lineTo(w * 0.50, h * 0.67)
            ..close(),
          Paint()
            ..color = Color.lerp(palette.nose, const Color(0xFF000000), 0.22)!,
        );
        canvas.restore();
      }
    case BuddyCharacter.rosie:
      // The screen mouth grows while Rosie talks.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.58),
            width: w * 0.09,
            height: w * (0.05 + 0.09 * open),
          ),
          Radius.circular(w * 0.02),
        ),
        ink,
      );
    case BuddyCharacter.milo:
    case BuddyCharacter.lulu:
    case BuddyCharacter.bao:
    case BuddyCharacter.tiko:
    case BuddyCharacter.kiki:
    case BuddyCharacter.zuri:
    case BuddyCharacter.fern:
    case BuddyCharacter.coco:
    case BuddyCharacter.pixel:
      canvas.drawOval(oval(0.44, 0.54, 0.56, 0.61), nose);
  }

  // 6. Cheeks (robots glow instead).
  if (character != BuddyCharacter.rosie) {
    for (final x in [0.30, 0.70]) {
      canvas.drawCircle(Offset(w * x, h * 0.56), w * 0.05, cheek);
    }
  }

  // 7. Zebra stripes on the cheeks.
  if (character == BuddyCharacter.zuri) {
    final stripe = Paint()
      ..color = palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.02
      ..strokeCap = StrokeCap.round;
    for (final x in [0.22, 0.78]) {
      canvas.drawLine(
        Offset(w * x, h * 0.50),
        Offset(w * (x + (x < 0.5 ? 0.04 : -0.04)), h * 0.60),
        stripe,
      );
      canvas.drawLine(
        Offset(w * x, h * 0.62),
        Offset(w * (x + (x < 0.5 ? 0.04 : -0.04)), h * 0.72),
        stripe,
      );
    }
  }

  // 7b. Pixel the cat has three whiskers on each side.
  if (character == BuddyCharacter.pixel) {
    final whisker = Paint()
      ..color = palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014
      ..strokeCap = StrokeCap.round;
    for (final dir in [-1.0, 1.0]) {
      for (var i = 0; i < 3; i++) {
        final y = 0.58 + i * 0.035;
        canvas.drawLine(
          Offset(w * (0.5 + dir * 0.08), h * y),
          Offset(w * (0.5 + dir * 0.23), h * (y - 0.02 + i * 0.02)),
          whisker,
        );
      }
    }
  }

  // 8. Mouth changes with the mood, and opens while the voice is playing.
  // Beaks and Rosie's screen have their own moving mouth above.
  final cx = w * 0.5;
  final my = h * 0.66;
  if (character != BuddyCharacter.pip &&
      character != BuddyCharacter.ollie &&
      character != BuddyCharacter.nila &&
      character != BuddyCharacter.rosie) {
    if (open > 0.04) {
      final mouthHeight = h * (0.03 + 0.10 * open);
      final mouthWidth = w * (0.15 + 0.05 * open);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, my + mouthHeight * 0.35),
          width: mouthWidth,
          height: mouthHeight,
        ),
        ink,
      );
      if (open > 0.45) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, my + mouthHeight * 0.78),
            width: mouthWidth * 0.5,
            height: mouthHeight * 0.32,
          ),
          tongue,
        );
      }
    } else {
      switch (mood) {
        case BuddyMood.cheering:
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, my + h * 0.02),
              width: w * 0.2,
              height: h * 0.1,
            ),
            ink,
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, my + h * 0.05),
              width: w * 0.1,
              height: h * 0.04,
            ),
            tongue,
          );
        case BuddyMood.thinking:
          canvas.drawLine(
            Offset(cx - w * 0.08, my),
            Offset(cx + w * 0.08, my - h * 0.02),
            mouthLine,
          );
        case BuddyMood.sleepy:
          // A small yawn.
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(cx, my + h * 0.01),
              width: w * 0.09,
              height: h * 0.06,
            ),
            ink,
          );
        case BuddyMood.proud:
          // A wide, quiet smile, a little bigger than the everyday one.
          final grin = Path()
            ..moveTo(cx - w * 0.13, my)
            ..quadraticBezierTo(cx, my + h * 0.12, cx + w * 0.13, my);
          canvas.drawPath(grin, mouthLine);
        case BuddyMood.happy:
        case BuddyMood.encouraging:
          final smile = Path()
            ..moveTo(cx - w * 0.1, my)
            ..quadraticBezierTo(cx, my + h * 0.08, cx + w * 0.1, my);
          canvas.drawPath(smile, mouthLine);
      }
    }
  }

  // 9. Outfits are Milo's reward for collecting stars.
  paintBuddyOutfit(canvas, size, outfit, scarf: scarf);
}

/// One eye, squashed shut for a blink.
void _paintEye(
  Canvas canvas, {
  required Offset center,
  required double radius,
  required Paint ink,
  required Paint shine,
  required double blink,
  required double lidWidth,
}) {
  if (blink > 0.55) {
    final lid = Paint()
      ..color = ink.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = lidWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - radius * 1.2, center.dy)
        ..quadraticBezierTo(
          center.dx,
          center.dy + radius * 0.9,
          center.dx + radius * 1.2,
          center.dy,
        ),
      lid,
    );
    return;
  }
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(1, (1 - blink).clamp(0.1, 1.0));
  canvas.drawCircle(Offset.zero, radius, ink);
  canvas.drawCircle(Offset(radius * 0.2, -radius * 0.3), radius * 0.3, shine);
  canvas.restore();
}

/// Draws Milo's cap, scarf or crown.
///
/// [size] is the box the outfit is measured against. For a portrait that is
/// the whole friend; for a full body it is the head, with the scarf drawn by
/// the body instead.
void paintBuddyOutfit(
  Canvas canvas,
  Size size,
  MiloOutfit outfit, {
  bool scarf = true,
}) {
  final w = size.width;
  final h = size.height;
  switch (outfit) {
    case MiloOutfit.none:
      return;
    case MiloOutfit.cap:
      final red = Paint()..color = const Color(0xFFE53935);
      final dark = Paint()..color = const Color(0xFFB71C1C);
      // Soft dome over the top of his head.
      final dome = Path()
        ..moveTo(w * 0.20, h * 0.26)
        ..quadraticBezierTo(w * 0.50, h * -0.06, w * 0.80, h * 0.26)
        ..close();
      canvas.drawPath(dome, red);
      // Brim, a little wider than the dome.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.15, h * 0.22, w * 0.70, h * 0.07),
          Radius.circular(w * 0.035),
        ),
        dark,
      );
      // A tiny pale button on top.
      canvas.drawCircle(
        Offset(w * 0.50, h * 0.035),
        w * 0.025,
        Paint()..color = const Color(0xFFFFF8E1),
      );
    case MiloOutfit.scarf:
      if (!scarf) return;
      final green = Paint()..color = const Color(0xFF2E7D32);
      final darkGreen = Paint()..color = const Color(0xFF1B5E20);
      // Wrap around the neck.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.28, h * 0.75, w * 0.44, h * 0.09),
          Radius.circular(w * 0.045),
        ),
        green,
      );
      // A short tail hanging down on one side.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.58, h * 0.80, w * 0.13, h * 0.18),
          Radius.circular(w * 0.04),
        ),
        darkGreen,
      );
    case MiloOutfit.crown:
      final gold = Paint()..color = const Color(0xFFFFC107);
      final shine = Paint()..color = const Color(0xFFFFF8E1);
      final crown = Path()
        ..moveTo(w * 0.30, h * 0.24)
        ..lineTo(w * 0.35, h * 0.05)
        ..lineTo(w * 0.43, h * 0.19)
        ..lineTo(w * 0.50, h * 0.02)
        ..lineTo(w * 0.57, h * 0.19)
        ..lineTo(w * 0.65, h * 0.05)
        ..lineTo(w * 0.70, h * 0.24)
        ..close();
      canvas.drawPath(crown, gold);
      // Three little jewels along the band.
      for (final x in [0.36, 0.50, 0.64]) {
        canvas.drawCircle(Offset(w * x, h * 0.21), w * 0.022, shine);
      }
    case MiloOutfit.glasses:
      final frame = Paint()
        ..color = const Color(0xFF37474F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.022;
      final lens = Paint()..color = const Color(0x33B3E5FC);
      for (final x in [0.36, 0.64]) {
        final lensRect = Rect.fromCenter(
          center: Offset(w * x, h * 0.40),
          width: w * 0.24,
          height: h * 0.18,
        );
        final rounded = RRect.fromRectAndRadius(
          lensRect,
          Radius.circular(w * 0.06),
        );
        canvas.drawRRect(rounded, lens);
        canvas.drawRRect(rounded, frame);
      }
      // The bridge over the nose and the two arms to the sides.
      canvas.drawLine(
        Offset(w * 0.48, h * 0.40),
        Offset(w * 0.52, h * 0.40),
        frame,
      );
      canvas.drawLine(
        Offset(w * 0.24, h * 0.39),
        Offset(w * 0.17, h * 0.37),
        frame,
      );
      canvas.drawLine(
        Offset(w * 0.76, h * 0.39),
        Offset(w * 0.83, h * 0.37),
        frame,
      );
    case MiloOutfit.bowTie:
      final red = Paint()..color = const Color(0xFFD32F2F);
      final dark = Paint()..color = const Color(0xFF8E0000);
      final leftWing = Path()
        ..moveTo(w * 0.50, h * 0.88)
        ..lineTo(w * 0.30, h * 0.80)
        ..lineTo(w * 0.30, h * 0.96)
        ..close();
      final rightWing = Path()
        ..moveTo(w * 0.50, h * 0.88)
        ..lineTo(w * 0.70, h * 0.80)
        ..lineTo(w * 0.70, h * 0.96)
        ..close();
      canvas.drawPath(leftWing, red);
      canvas.drawPath(rightWing, red);
      canvas.drawCircle(Offset(w * 0.50, h * 0.88), w * 0.045, dark);
    case MiloOutfit.partyHat:
      final pink = Paint()..color = const Color(0xFFEC407A);
      final yellow = Paint()..color = const Color(0xFFFFEB3B);
      final cone = Path()
        ..moveTo(w * 0.30, h * 0.30)
        ..lineTo(w * 0.50, h * 0.04)
        ..lineTo(w * 0.70, h * 0.30)
        ..close();
      canvas.drawPath(cone, pink);
      // Two pale bands across the cone, clipped so they stay inside it.
      canvas.save();
      canvas.clipPath(cone);
      for (var i = 0; i < 2; i++) {
        canvas.drawRect(
          Rect.fromLTWH(w * 0.22, h * (0.12 + i * 0.08), w * 0.56, h * 0.03),
          yellow,
        );
      }
      canvas.restore();
      // The pom-pom on top and the band at the bottom.
      canvas.drawCircle(Offset(w * 0.50, h * 0.045), w * 0.045, yellow);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.30, h * 0.28, w * 0.40, h * 0.04),
          Radius.circular(w * 0.02),
        ),
        yellow,
      );
  }
}

/// A head-only portrait, used where a full body would be too small to read.
class BuddyHeadPainter extends CustomPainter {
  const BuddyHeadPainter({
    required this.character,
    required this.mood,
    required this.outfit,
    required this.pose,
  });

  final BuddyCharacter character;
  final BuddyMood mood;
  final MiloOutfit outfit;
  final BuddyPose pose;

  @override
  void paint(Canvas canvas, Size size) {
    paintBuddyHead(
      canvas,
      size,
      character: character,
      mood: mood,
      mouthOpen: pose.mouthOpen,
      blink: pose.blink,
      outfit: outfit,
    );
  }

  @override
  bool shouldRepaint(BuddyHeadPainter old) =>
      old.character != character ||
      old.mood != mood ||
      old.outfit != outfit ||
      old.pose != pose;
}
