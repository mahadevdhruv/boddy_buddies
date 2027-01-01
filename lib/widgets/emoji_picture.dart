import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A picture drawn from an emoji, in the middle of the space it is given.
///
/// Two things about the phone's emoji font are worth knowing, both measured on
/// a phone:
///
///  * a picture's text box is 1.25 times its font size across, so a picture
///    sized by its height alone is drawn wider than a card and cut off;
///  * the picture inside that box is not always in the middle of it. A bus sits
///    13 dp low in its box while a cat is almost centred, so centring the box
///    alone still leaves some pictures resting on the bottom of the card.
///
/// The caller fits the size to the card; this widget then measures where the
/// picture really is: it is drawn once into a small offscreen image, the edges
/// of what was actually painted are read, and the difference between that
/// picture's middle and the middle of its box is remembered for the rest of the
/// session. The picture is moved by that difference and nothing else changes.
///
/// A picture that cannot be measured (a character the phone has no picture for)
/// is left exactly where the font puts it, so nothing is ever worse than before.
class EmojiPicture extends StatefulWidget {
  const EmojiPicture({
    super.key,
    required this.emoji,
    required this.size,
    this.centre = true,
  });

  /// The picture, as one emoji.
  final String emoji;

  /// The font size to draw at, already fitted to the room the card has.
  final double size;

  /// Whether to move the picture into the middle of its box.
  ///
  /// A card with a word under the picture leaves this off, so the picture keeps
  /// sitting on its word the way the font draws it.
  final bool centre;

  @override
  State<EmojiPicture> createState() => _EmojiPictureState();
}

class _EmojiPictureState extends State<EmojiPicture> {
  /// How far the picture's middle is from the middle of its box, as a fraction
  /// of the font size. Null until measured.
  Offset? _shift;

  @override
  void initState() {
    super.initState();
    _look();
  }

  @override
  void didUpdateWidget(EmojiPicture old) {
    super.didUpdateWidget(old);
    if (old.emoji != widget.emoji || old.centre != widget.centre) _look();
  }

  void _look() {
    _shift = null;
    if (!widget.centre) return;
    if (PictureInk.has(widget.emoji)) {
      _shift = PictureInk.known(widget.emoji);
      return;
    }
    PictureInk.measure(widget.emoji).then((shift) {
      if (!mounted || shift == null) return;
      setState(() => _shift = shift);
    });
  }

  @override
  Widget build(BuildContext context) {
    // A picture is an image, not a word, so it is not scaled again by the
    // phone's text setting: the size has already been fitted to the card.
    final text = Text(
      widget.emoji,
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      style: TextStyle(fontSize: widget.size),
    );
    final shift = widget.centre ? _shift : null;
    if (shift == null) return text;
    // Only the painting moves; the card keeps the same size.
    return Transform.translate(offset: shift * -widget.size, child: text);
  }
}

/// Where each picture's ink sits, measured once and remembered.
abstract final class PictureInk {
  /// The size a picture is measured at. The answer is a fraction of this, so the
  /// same measurement works at every size.
  static const double _probe = 64;

  static final Map<String, Offset?> _done = {};
  static final Map<String, Future<Offset?>> _running = {};

  static bool has(String emoji) => _done.containsKey(emoji);

  static Offset? known(String emoji) => _done[emoji];

  /// Measures one picture, or hands back the measurement already running.
  static Future<Offset?> measure(String emoji) {
    final running = _running[emoji];
    if (running != null) return running;
    final started = _measure(emoji).then((shift) {
      _done[emoji] = shift;
      _running.remove(emoji);
      return shift;
    });
    _running[emoji] = started;
    return started;
  }

  static Future<Offset?> _measure(String emoji) async {
    try {
      return await _measureOnce(emoji);
    } catch (_) {
      // A phone that cannot draw the picture offscreen simply keeps the font's
      // own placement, so a picture is never made worse.
      return null;
    }
  }

  static Future<Offset?> _measureOnce(String emoji) async {
    final painter = TextPainter(
      text: TextSpan(
        text: emoji,
        style: const TextStyle(fontSize: _probe),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final box = Size(painter.width, painter.height);
    if (box.isEmpty) {
      painter.dispose();
      return null;
    }
    // A picture can hang outside its own text box, so it is drawn with a whole
    // font size of room to spare on every side.
    const margin = _probe;
    final width = (box.width + margin * 2).ceil();
    final height = (box.height + margin * 2).ceil();
    final recorder = ui.PictureRecorder();
    painter.paint(
      Canvas(
        recorder,
        Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ),
      const Offset(margin, margin),
    );
    painter.dispose();
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final imageWidth = image.width;
    final imageHeight = image.height;
    image.dispose();
    if (data == null) return null;

    // The edges of what was actually painted, in the probe image's pixels.
    final pixels = data.buffer.asUint8List();
    var minX = imageWidth, maxX = -1, minY = imageHeight, maxY = -1;
    for (var y = 0; y < imageHeight; y++) {
      final row = y * imageWidth * 4;
      for (var x = 0; x < imageWidth; x++) {
        if (pixels[row + x * 4 + 3] < 8) continue;
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
    if (maxX < 0) return null;

    final boxMiddle = Offset(margin + box.width / 2, margin + box.height / 2);
    final pictureMiddle = Offset((minX + maxX + 1) / 2, (minY + maxY + 1) / 2);
    final shift = pictureMiddle - boxMiddle;
    return Offset(shift.dx / _probe, shift.dy / _probe);
  }
}
