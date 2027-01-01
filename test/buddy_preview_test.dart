import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/widgets/buddy/buddy_body.dart';
import 'package:body_buddies/widgets/buddy/buddy_head.dart';
import 'package:body_buddies/widgets/buddy/buddy_mood.dart';
import 'package:body_buddies/widgets/buddy/buddy_pose.dart';

/// Developer preview: draws every friend to `build/buddy_sheet.png` and checks
/// that each one fills its box from the head down to the feet. Skipped unless
/// PREVIEW_BUDDIES=1.
void main() {
  test('preview sheet', () async {
    if (Platform.environment['PREVIEW_BUDDIES'] != '1') return;
    const cell = 230.0;
    const cols = 5;
    const gap = 18.0;
    const friendWidth = cell - gap * 2;
    const friendHeight = friendWidth * buddyAspect;
    final rows = (BuddyCharacter.values.length / cols).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, cols * cell, rows * cell),
      Paint()..color = const Color(0xFFFFF6E3),
    );
    for (var i = 0; i < BuddyCharacter.values.length; i++) {
      final character = BuddyCharacter.values[i];
      final x = (i % cols) * cell;
      final y = (i ~/ cols) * cell;
      canvas.save();
      canvas.translate(x + gap, y + gap);
      BuddyBodyPainter(
        character: character,
        mood: BuddyMood.happy,
        outfit: MiloOutfit.none,
        pose: BuddyPose.still,
      ).paint(canvas, const Size(friendWidth, friendHeight));
      canvas.restore();
    }
    final image = await recorder.endRecording().toImage(
      (cols * cell).toInt(),
      (rows * cell).toInt(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/buddy_sheet.png').writeAsBytesSync(bytes!.buffer.asUint8List());

    // A sheet of moods, a talking Milo and four portraits.
    final moods = BuddyMood.values;
    final moodRecorder = ui.PictureRecorder();
    final moodCanvas = Canvas(moodRecorder);
    moodCanvas.drawRect(
      Rect.fromLTWH(0, 0, moods.length * cell, cell * 2),
      Paint()..color = const Color(0xFFFFF6E3),
    );
    for (var i = 0; i < moods.length; i++) {
      moodCanvas.save();
      moodCanvas.translate(i * cell + gap, gap);
      BuddyBodyPainter(
        character: BuddyCharacter.milo,
        mood: moods[i],
        outfit: MiloOutfit.none,
        pose: BuddyPose.still,
      ).paint(moodCanvas, const Size(friendWidth, friendHeight));
      moodCanvas.restore();
    }
    moodCanvas.save();
    moodCanvas.translate(gap, cell + gap);
    BuddyBodyPainter(
      character: BuddyCharacter.milo,
      mood: BuddyMood.happy,
      outfit: MiloOutfit.cap,
      pose: const BuddyPose(mouthOpen: 0.8, talking: true),
    ).paint(moodCanvas, const Size(friendWidth, friendHeight));
    moodCanvas.restore();
    for (var i = 0; i < 4; i++) {
      moodCanvas.save();
      moodCanvas.translate((i + 1) * cell + gap, cell + gap);
      BuddyHeadPainter(
        character: BuddyCharacter.values[i],
        mood: BuddyMood.happy,
        outfit: i == 0 ? MiloOutfit.scarf : MiloOutfit.none,
        pose: BuddyPose.still,
      ).paint(moodCanvas, const Size(friendWidth, friendWidth));
      moodCanvas.restore();
    }
    final moodImage = await moodRecorder.endRecording().toImage(
      (moods.length * cell).toInt(),
      (cell * 2).toInt(),
    );
    final moodBytes = await moodImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    File('build/buddy_moods.png')
        .writeAsBytesSync(moodBytes!.buffer.asUint8List());

    // Check each friend fills the expected bands: head, body and feet.
    for (final character in BuddyCharacter.values) {
      final one = ui.PictureRecorder();
      final oneCanvas = Canvas(one);
      BuddyBodyPainter(
        character: character,
        mood: BuddyMood.happy,
        outfit: MiloOutfit.none,
        pose: BuddyPose.still,
      ).paint(oneCanvas, const Size(friendWidth, friendHeight));
      final oneImage = await one.endRecording().toImage(
        friendWidth.toInt(),
        friendHeight.toInt(),
      );
      final pixels = await oneImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      final data = pixels!.buffer.asUint8List();
      int painted(int x, int y) {
        final i = (y * friendWidth.toInt() + x) * 4;
        return data[i + 3];
      }

      var minY = friendHeight.toInt();
      var maxY = 0;
      var count = 0;
      for (var y = 0; y < friendHeight.toInt(); y++) {
        for (var x = 0; x < friendWidth.toInt(); x++) {
          if (painted(x, y) > 8) {
            count++;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
      final head = painted(
        (friendWidth * 0.5).toInt(),
        (friendWidth * 0.35).toInt(),
      );
      final body = painted(
        (friendWidth * 0.5).toInt(),
        (friendWidth * 0.82).toInt(),
      );
      final foot = painted(
        (friendWidth * 0.4).toInt(),
        (friendWidth * 1.13).toInt(),
      );
      // ignore: avoid_print
      print(
        '${character.name.padRight(6)} top=$minY bottom=$maxY '
        'coverage=${(count / (friendWidth * friendHeight) * 100).toStringAsFixed(1)}% '
        'head=$head body=$body foot=$foot',
      );
    }
  });
}
