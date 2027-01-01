import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models.dart';
import 'buddy_head.dart';
import 'buddy_mood.dart';
import 'buddy_palette.dart';
import 'buddy_pose.dart';

/// The height of a full-body friend divided by its width.
///
/// Every friend is built in the same tall box so the head, the mound and the
/// feet line up in every screen.
const double buddyAspect = 1.24;

typedef _Arms = ({Offset lElbow, Offset lHand, Offset rElbow, Offset rHand});

/// Draws a whole friend: feet, body, arms, tail and the shared head.
///
/// One rig is used for all thirteen characters. The differences live in small
/// switches per part (penguin flippers, turtle shell, peacock train, camel hump
/// and so on), so a new friend only needs a palette and a few traits.
class BuddyBodyPainter extends CustomPainter {
  BuddyBodyPainter({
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
    final w = size.width;
    final p = BuddyPalette.of(character);

    Offset o(double dx, double dy) => Offset(dx * w, dy * w);
    Rect r(double l, double t, double right, double b) =>
        Rect.fromLTRB(l * w, t * w, right * w, b * w);

    // 1. A soft shadow on the ground. It shrinks a little during a hop.
    final lift = (pose.hop + pose.bob * 0.3).clamp(0.0, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: o(0.5, 1.185),
        width: w * (0.54 - lift * 0.10),
        height: w * 0.055,
      ),
      Paint()..color = const Color(0x22000000),
    );

    // 2. Everything that sits behind the body.
    _paintBehind(canvas, w, p, r);

    // 3. Tail, then legs, then neck, then the body.
    _paintTail(canvas, w, p);
    _paintLegs(canvas, w, p);
    _paintNeck(canvas, w, p, r);
    _paintTorso(canvas, w, p, r);

    // 4. Arms rest against the sides of the body.
    _paintArms(canvas, w, p);

    // 5. The head, tilted and nodding around the neck. It sits low enough that
    //    Lulu's long ears and Fern's antlers stay inside the box.
    final headSide = 0.66 * w;
    final headTop = 0.045 * w;
    canvas.save();
    canvas.translate(0.5 * w, headTop + headSide + pose.headNod * 0.01 * w);
    canvas.rotate(pose.headTilt);
    canvas.translate(-headSide / 2, -headSide);
    paintBuddyHead(
      canvas,
      Size(headSide, headSide),
      character: character,
      mood: mood,
      mouthOpen: pose.mouthOpen,
      blink: pose.blink,
      outfit: outfit,
      scarf: false,
    );
    canvas.restore();

    // 6. Milo's scarf sits at the neck, so it is drawn in body coordinates.
    if (character == BuddyCharacter.milo && outfit == MiloOutfit.scarf) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          r(0.34, 0.66, 0.66, 0.73),
          Radius.circular(w * 0.04),
        ),
        Paint()..color = const Color(0xFF2E7D32),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          r(0.58, 0.71, 0.67, 0.86),
          Radius.circular(w * 0.035),
        ),
        Paint()..color = const Color(0xFF1B5E20),
      );
    }
  }

  // -------------------------------------------------------------------------
  // Behind the body
  // -------------------------------------------------------------------------

  void _paintBehind(
    Canvas canvas,
    double w,
    BuddyPalette p,
    Rect Function(double, double, double, double) r,
  ) {
    switch (character) {
      case BuddyCharacter.nila:
        // A peacock train fans out behind the body and sways with the tail.
        final sway = pose.tailWag * 0.06;
        for (var i = 0; i < 5; i++) {
          final angle = -1.0 + i * 0.5 + sway;
          canvas.save();
          canvas.translate(0.5 * w, 0.94 * w);
          canvas.rotate(angle);
          canvas.drawOval(
            Rect.fromLTRB(-0.065 * w, -0.58 * w, 0.065 * w, -0.10 * w),
            Paint()..color = p.accentColor.withValues(alpha: 0.85),
          );
          canvas.drawCircle(
            Offset(0, -0.52 * w),
            w * 0.045,
            Paint()..color = p.ink.withValues(alpha: 0.45),
          );
          canvas.restore();
        }
      case BuddyCharacter.coco:
        // A soft hump behind the shoulders.
        canvas.drawOval(
          r(0.30, 0.58, 0.70, 0.82),
          Paint()..color = p.accentColor.withValues(alpha: 0.9),
        );
      case BuddyCharacter.ollie:
        // Three short tail feathers.
        for (final dx in [-0.06, 0.0, 0.06]) {
          canvas.drawPath(
            Path()
              ..moveTo((0.5 + dx) * w, 0.96 * w)
              ..lineTo((0.5 + dx + 0.035) * w, 1.10 * w)
              ..lineTo((0.5 + dx - 0.035) * w, 1.10 * w)
              ..close(),
            Paint()..color = p.shade,
          );
        }
      case BuddyCharacter.pip:
      case BuddyCharacter.rosie:
      case BuddyCharacter.tiko:
      case BuddyCharacter.lulu:
      case BuddyCharacter.bao:
      case BuddyCharacter.milo:
      case BuddyCharacter.kiki:
      case BuddyCharacter.zuri:
      case BuddyCharacter.fern:
      case BuddyCharacter.pixel:
        break;
    }
  }

  // -------------------------------------------------------------------------
  // Tail
  // -------------------------------------------------------------------------

  void _paintTail(Canvas canvas, double w, BuddyPalette p) {
    canvas.save();
    canvas.translate(0.5 * w, 0.95 * w);
    canvas.rotate(pose.tailWag * 0.3);
    switch (character) {
      case BuddyCharacter.milo:
      case BuddyCharacter.pixel:
      case BuddyCharacter.kiki:
        // A thick, friendly curl.
        final tail = Paint()
          ..color = p.shade
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.075
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(0.16 * w, -0.02 * w, 0.22 * w, -0.16 * w),
          tail,
        );
        canvas.drawCircle(
          Offset(0.22 * w, -0.16 * w),
          w * 0.045,
          Paint()..color = p.light,
        );
      case BuddyCharacter.lulu:
      case BuddyCharacter.bao:
        // A round cotton tail.
        canvas.drawCircle(
          Offset(0.15 * w, -0.02 * w),
          w * 0.075,
          Paint()..color = p.muzzle,
        );
        canvas.drawCircle(
          Offset(0.17 * w, -0.04 * w),
          w * 0.035,
          Paint()..color = p.cheek,
        );
      case BuddyCharacter.zuri:
      case BuddyCharacter.fern:
      case BuddyCharacter.coco:
        // A slim tail with a dark tuft.
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(0.10 * w, -0.05 * w, 0.14 * w, -0.14 * w),
          Paint()
            ..color = p.shade
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.045
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(
          Offset(0.14 * w, -0.14 * w),
          w * 0.04,
          Paint()..color = p.ink,
        );
      case BuddyCharacter.ollie:
      case BuddyCharacter.pip:
      case BuddyCharacter.rosie:
      case BuddyCharacter.tiko:
      case BuddyCharacter.nila:
        break;
    }
    canvas.restore();
  }

  // -------------------------------------------------------------------------
  // Legs and feet
  // -------------------------------------------------------------------------

  void _paintLegs(Canvas canvas, double w, BuddyPalette p) {
    final legPaint = Paint()
      ..color = _limbColor(p)
      ..strokeWidth = w * 0.10
      ..strokeCap = StrokeCap.round;
    for (final side in [-1.0, 1.0]) {
      final step = pose.step * side;
      final hip = Offset((0.5 + side * 0.095) * w, 0.93 * w);
      final foot = Offset(
        (0.5 + side * 0.105) * w + step * 0.018 * w,
        (1.145 - (step > 0 ? 0.012 : 0.0)) * w,
      );
      canvas.drawLine(hip, foot, legPaint);
      _paintFoot(canvas, w, p, foot + Offset(side * 0.012 * w, 0.02 * w), side);
    }
  }

  void _paintFoot(
    Canvas canvas,
    double w,
    BuddyPalette p,
    Offset at,
    double side,
  ) {
    if (character == BuddyCharacter.pip) {
      // Orange webbed feet.
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - w * 0.075, at.dy)
          ..lineTo(at.dx + w * 0.075, at.dy)
          ..lineTo(at.dx, at.dy + w * 0.055)
          ..close(),
        Paint()..color = const Color(0xFFF57C00),
      );
      return;
    }
    if (character == BuddyCharacter.rosie) {
      // A rounded hover pad.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: at, width: w * 0.15, height: w * 0.055),
          Radius.circular(w * 0.025),
        ),
        Paint()..color = p.accentColor,
      );
      return;
    }
    final colour = switch (character) {
      BuddyCharacter.zuri => p.ink,
      BuddyCharacter.bao => p.ink,
      _ => p.shade,
    };
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(at.dx + side * 0.012 * w, at.dy),
        width: w * 0.16,
        height: w * 0.07,
      ),
      Paint()..color = colour,
    );
  }

  // -------------------------------------------------------------------------
  // Neck and body
  // -------------------------------------------------------------------------

  void _paintNeck(
    Canvas canvas,
    double w,
    BuddyPalette p,
    Rect Function(double, double, double, double) r,
  ) {
    final longNeck =
        character == BuddyCharacter.coco ||
        character == BuddyCharacter.nila ||
        character == BuddyCharacter.tiko;
    final halfWidth = longNeck ? 0.075 : 0.085;
    final top = longNeck ? 0.54 : 0.58;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r(0.5 - halfWidth, top, 0.5 + halfWidth, 0.72),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = p.fur,
    );
  }

  void _paintTorso(
    Canvas canvas,
    double w,
    BuddyPalette p,
    Rect Function(double, double, double, double) r,
  ) {
    final fur = Paint()..color = p.fur;
    final belly = Paint()..color = p.muzzle;
    final ink = Paint()..color = p.ink;
    final accent = Paint()..color = p.accentColor;

    if (character == BuddyCharacter.tiko) {
      // The shell is the body.
      canvas.drawOval(r(0.20, 0.60, 0.80, 1.00), accent);
      canvas.drawOval(
        r(0.25, 0.64, 0.75, 0.96),
        Paint()..color = p.muzzle.withValues(alpha: 0.35),
      );
      final plate = Paint()
        ..color = p.ink.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.012;
      for (var i = 1; i < 4; i++) {
        final x = 0.20 + i * 0.15;
        canvas.drawLine(
          Offset(x * w, 0.62 * w),
          Offset(x * w, 0.98 * w),
          plate,
        );
      }
      return;
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r(0.27, 0.66, 0.73, 0.98),
        Radius.circular(w * 0.17),
      ),
      fur,
    );

    switch (character) {
      case BuddyCharacter.pip:
        // A white tummy on the dark body.
        canvas.drawOval(r(0.33, 0.71, 0.67, 0.97), belly);
      case BuddyCharacter.rosie:
        // A little chest screen with three lights.
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            r(0.36, 0.73, 0.64, 0.88),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = p.muzzle,
        );
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(
            Offset((0.42 + i * 0.08) * w, 0.93 * w),
            w * 0.022,
            accent,
          );
        }
      case BuddyCharacter.zuri:
        // Black stripes down both sides.
        for (final y in [0.74, 0.82, 0.90]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              r(0.27, y, 0.36, y + 0.035),
              Radius.circular(w * 0.02),
            ),
            ink,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              r(0.64, y, 0.73, y + 0.035),
              Radius.circular(w * 0.02),
            ),
            ink,
          );
        }
        canvas.drawOval(r(0.38, 0.74, 0.62, 0.96), belly);
      case BuddyCharacter.fern:
        canvas.drawOval(r(0.35, 0.73, 0.65, 0.96), belly);
        for (final spot in [
          [0.31, 0.70],
          [0.36, 0.66],
          [0.69, 0.70],
          [0.64, 0.66],
        ]) {
          canvas.drawCircle(
            Offset(spot[0] * w, spot[1] * w),
            w * 0.018,
            Paint()..color = p.light,
          );
        }
      case BuddyCharacter.ollie:
        canvas.drawOval(r(0.34, 0.72, 0.66, 0.96), belly);
        final feather = Paint()
          ..color = p.shade.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.012
          ..strokeCap = StrokeCap.round;
        for (final y in [0.78, 0.84]) {
          canvas.drawLine(
            Offset(0.42 * w, y * w),
            Offset(0.50 * w, (y + 0.03) * w),
            feather,
          );
          canvas.drawLine(
            Offset(0.58 * w, y * w),
            Offset(0.50 * w, (y + 0.03) * w),
            feather,
          );
        }
      case BuddyCharacter.bao:
        // White on white needs a soft edge to read.
        canvas.drawOval(r(0.35, 0.73, 0.65, 0.96), belly);
        canvas.drawOval(
          r(0.35, 0.73, 0.65, 0.96),
          Paint()
            ..color = p.shade.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.012,
        );
      case BuddyCharacter.milo:
      case BuddyCharacter.lulu:
      case BuddyCharacter.kiki:
      case BuddyCharacter.nila:
      case BuddyCharacter.coco:
      case BuddyCharacter.pixel:
      case BuddyCharacter.tiko:
        canvas.drawOval(r(0.35, 0.73, 0.65, 0.96), belly);
    }
  }

  // -------------------------------------------------------------------------
  // Arms
  // -------------------------------------------------------------------------

  void _paintArms(Canvas canvas, double w, BuddyPalette p) {
    var arms = _armPose();
    if (pose.talking &&
        mood != BuddyMood.cheering &&
        mood != BuddyMood.proud &&
        mood != BuddyMood.sleepy) {
      // One hand comes up and moves a little on each mouth beat.
      final wave = math.sin(pose.talkPhase * math.pi * 2);
      arms = (
        lElbow: arms.lElbow,
        lHand: arms.lHand,
        rElbow: const Offset(0.80, 0.86),
        rHand: Offset(0.84, 0.75 + wave * 0.04),
      );
    }

    final leftShoulder = Offset(0.30 * w, 0.72 * w);
    final rightShoulder = Offset(0.70 * w, 0.72 * w);
    _paintArm(
      canvas,
      w,
      p,
      shoulder: leftShoulder,
      elbow: Offset(arms.lElbow.dx * w, arms.lElbow.dy * w),
      hand: Offset(arms.lHand.dx * w, arms.lHand.dy * w),
    );
    _paintArm(
      canvas,
      w,
      p,
      shoulder: rightShoulder,
      elbow: Offset(arms.rElbow.dx * w, arms.rElbow.dy * w),
      hand: Offset(arms.rHand.dx * w, arms.rHand.dy * w),
    );
  }

  _Arms _armPose() => switch (mood) {
    BuddyMood.happy => (
      lElbow: const Offset(0.24, 0.84),
      lHand: const Offset(0.21, 0.96),
      rElbow: const Offset(0.76, 0.84),
      rHand: const Offset(0.79, 0.96),
    ),
    BuddyMood.thinking => (
      lElbow: const Offset(0.24, 0.84),
      lHand: const Offset(0.21, 0.96),
      rElbow: const Offset(0.80, 0.86),
      rHand: const Offset(0.63, 0.72),
    ),
    BuddyMood.cheering => (
      lElbow: const Offset(0.22, 0.74),
      lHand: const Offset(0.15, 0.56),
      rElbow: const Offset(0.78, 0.74),
      rHand: const Offset(0.85, 0.56),
    ),
    BuddyMood.encouraging => (
      lElbow: const Offset(0.24, 0.84),
      lHand: const Offset(0.21, 0.96),
      rElbow: const Offset(0.80, 0.82),
      rHand: const Offset(0.90, 0.74),
    ),
    BuddyMood.sleepy => (
      lElbow: const Offset(0.26, 0.86),
      lHand: const Offset(0.26, 0.98),
      rElbow: const Offset(0.74, 0.86),
      rHand: const Offset(0.74, 0.98),
    ),
    BuddyMood.proud => (
      lElbow: const Offset(0.20, 0.82),
      lHand: const Offset(0.37, 0.91),
      rElbow: const Offset(0.80, 0.82),
      rHand: const Offset(0.63, 0.91),
    ),
  };

  void _paintArm(
    Canvas canvas,
    double w,
    BuddyPalette p, {
    required Offset shoulder,
    required Offset elbow,
    required Offset hand,
  }) {
    final colour = _limbColor(p);
    final thick = character == BuddyCharacter.pip ? 0.105 : 0.075;
    final arm = Paint()
      ..color = colour
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * thick
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(shoulder.dx, shoulder.dy)
        ..quadraticBezierTo(elbow.dx, elbow.dy, hand.dx, hand.dy),
      arm,
    );

    if (character == BuddyCharacter.rosie) {
      // A visible elbow joint on the robot.
      canvas.drawCircle(elbow, w * 0.032, Paint()..color = p.accentColor);
    }
    canvas.drawCircle(
      hand,
      w * (character == BuddyCharacter.pip ? 0.035 : 0.045),
      Paint()..color = colour,
    );
  }

  Color _limbColor(BuddyPalette p) => switch (character) {
    BuddyCharacter.bao => p.ink,
    BuddyCharacter.pip => p.ink,
    _ => p.shade,
  };

  @override
  bool shouldRepaint(BuddyBodyPainter old) =>
      old.character != character ||
      old.mood != mood ||
      old.outfit != outfit ||
      old.pose != pose;
}
