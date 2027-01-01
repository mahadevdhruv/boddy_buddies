import 'dart:math';

import 'package:flutter/material.dart';

import '../data/flags.dart';
import '../data/haptics.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import 'game_shell.dart';

/// The flag the child is looking at. A test uses this key to read which
/// country was drawn, so it can tap the right answer without guessing.
const Key flagCanvasKey = Key('flag-canvas');

/// Flag Match: see a flag, then tap the country it belongs to.
///
/// There is no timer and no typing. A wrong tap is gentle and never a red X;
/// after two misses the app shows the first letter of the country's name, which
/// narrows the choice without giving it away. One bonus star is earned for each
/// flag up to three, so a play always fits the sticker and island pacing.
class FlagMatchScreen extends StatefulWidget {
  const FlagMatchScreen({super.key, this.countries});

  /// Lets a test fix the flags on offer. A real play uses all of them.
  final List<FlagCountry>? countries;

  @override
  State<FlagMatchScreen> createState() => _FlagMatchScreenState();
}

class _FlagMatchScreenState extends State<FlagMatchScreen> {
  static const int _maxStars = 3;
  static const int _roundCount = 5;
  static const int _secondsPerRound = 20;

  final Random _random = Random();

  late final List<FlagCountry> _order = _pickOrder();
  late List<FlagCountry> _options = _optionsFor(_order.first);

  bool _started = false;
  bool _done = false;
  int _round = 0;
  int _earned = 0;
  int _misses = 0;
  bool _solved = false;
  bool _hintShown = false;
  String _message = '';

  FlagCountry get _target => _order[_round];

  /// Five different flags, shuffled so a play is never the same twice.
  List<FlagCountry> _pickOrder() {
    final pool = List<FlagCountry>.of(widget.countries ?? allFlagCountries)
      ..shuffle(_random);
    if (pool.length > _roundCount) pool.removeRange(_roundCount, pool.length);
    return pool;
  }

  /// The right answer plus up to three different countries to choose from.
  List<FlagCountry> _optionsFor(FlagCountry target) {
    final others = [
      for (final country in widget.countries ?? allFlagCountries)
        if (country.id != target.id) country,
    ]..shuffle(_random);
    return [target, ...others.take(3)]..shuffle(_random);
  }

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    _sayQuestion();
  }

  void _sayQuestion() {
    Speech.instance.speak(S.flagMatchQuestion);
  }

  void _choose(FlagCountry country) {
    if (!_started || _done || _solved) return;
    if (country.id == _target.id) {
      setState(() {
        _solved = true;
        _earned = (_earned + 1).clamp(0, _maxStars);
        _message = S.flagMatchRight(S.flagCountryName(country.id));
      });
      Sounds.instance.cheer();
      Haptics.correct();
      Speech.instance.speak(_message);
      return;
    }

    setState(() {
      _misses++;
      _hintShown = _misses >= 2;
      _message = S.flagMatchWrong;
    });
    Sounds.instance.oops();
    Haptics.tap();
    Speech.instance.speak(_message);
  }

  Future<void> _next() async {
    if (_round + 1 >= _order.length) {
      await _finish();
      return;
    }
    setState(() {
      _round++;
      _options = _optionsFor(_target);
      _misses = 0;
      _solved = false;
      _hintShown = false;
      _message = '';
    });
    _sayQuestion();
  }

  Future<void> _finish() async {
    final bonus = await finishGame(
      stars: _earned,
      seconds: _order.length * _secondsPerRound,
    );
    if (!mounted) return;
    setState(() => _done = true);
    await Speech.instance.speak(S.gameBonus(bonus));
    Sounds.instance.cheer();
    Haptics.success();
  }

  void _restart() {
    setState(() {
      _round = 0;
      _earned = 0;
      _misses = 0;
      _solved = false;
      _hintShown = false;
      _done = false;
      _message = '';
      _options = _optionsFor(_target);
    });
    _sayQuestion();
  }

  /// The first letter of the country's name in the app language. It points the
  /// child at the right word without saying the whole name.
  String _hint() {
    final name = S.flagCountryName(_target.id);
    return S.flagMatchHint(name.substring(0, 1));
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.flagMatchTitle,
      hud: [
        GameHudPill(text: S.gameRound(_round + 1, _order.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🚩',
              title: S.flagMatchTitle,
              body: S.flagMatchBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🚩',
              title: S.gameFinished,
              bonus: _earned,
              onReplay: _restart,
            )
          : null,
      child: _board(),
    );
  }

  Widget _board() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              children: [
                _flagCard(),
                const SizedBox(height: 10),
                Text(
                  S.flagMatchQuestion,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _optionsGrid(),
                if (_message.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _messagePill(),
                ],
                if (_hintShown && !_solved) ...[
                  const SizedBox(height: 8),
                  Text(
                    _hint(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: KidColors.inkSoft,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_solved)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: ChunkyButton(
              label: S.flagMatchNext,
              icon: Icons.arrow_forward_rounded,
              color: KidColors.green,
              onTap: _next,
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _flagCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Semantics(
        image: true,
        label: '${S.flagMatchFlagLabel}. ${S.flagMatchQuestion}',
        child: ExcludeSemantics(
          child: SizedBox(
            width: 220,
            height: 138,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(
                key: flagCanvasKey,
                painter: FlagPainter(_target),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.7,
      children: [
        for (final country in _options)
          ChunkyButton(
            label: S.flagCountryName(country.id),
            color: KidColors.teal,
            expand: true,
            fontSize: 15,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            onTap: () => _choose(country),
          ),
      ],
    );
  }

  Widget _messagePill() {
    final good = _solved;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: good ? KidColors.okSoft : KidColors.notice,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: good ? KidColors.okEdge : KidColors.panelEdge,
          width: 2,
        ),
      ),
      child: Text(
        _message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: good ? KidColors.okInk : KidColors.warmInk,
        ),
      ),
    );
  }
}

/// Paints a flag from its bands and emblem. No picture files, so the game stays
/// offline and the flag is sharp on every screen.
class FlagPainter extends CustomPainter {
  const FlagPainter(this.country);

  final FlagCountry country;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final bands = country.colours.length;
    for (var i = 0; i < bands; i++) {
      paint.color = country.colours[i];
      if (country.layout == FlagLayout.horizontal) {
        final h = size.height / bands;
        canvas.drawRect(Rect.fromLTWH(0, i * h, size.width, h + 0.5), paint);
      } else {
        final w = size.width / bands;
        canvas.drawRect(Rect.fromLTWH(i * w, 0, w + 0.5, size.height), paint);
      }
    }

    final centre = Offset(
      size.width * (0.5 + country.emblemOffset.dx),
      size.height * (0.5 + country.emblemOffset.dy),
    );
    final short = size.shortestSide;
    switch (country.emblem) {
      case FlagEmblem.none:
        break;
      case FlagEmblem.circle:
        paint.color = country.emblemColour;
        canvas.drawCircle(centre, short * 0.19, paint);
      case FlagEmblem.chakra:
        _drawChakra(canvas, centre, short * 0.2, country.emblemColour);
      case FlagEmblem.star:
        paint.color = country.emblemColour;
        canvas.drawPath(_star(centre, short * 0.17), paint);
    }

    // A thin edge keeps a white flag visible on a pale card.
    canvas.drawRect(
      (Offset.zero & size).deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x33000000),
    );
  }

  /// A ring with 24 spokes, like the wheel on India's flag.
  void _drawChakra(Canvas canvas, Offset centre, double radius, Color colour) {
    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..color = colour
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.14,
    );
    final spoke = Paint()
      ..color = colour
      ..strokeWidth = radius * 0.055;
    for (var i = 0; i < 24; i++) {
      final angle = i * pi / 12;
      canvas.drawLine(
        centre,
        centre + Offset(cos(angle), sin(angle)) * radius,
        spoke,
      );
    }
    canvas.drawCircle(centre, radius * 0.16, Paint()..color = colour);
  }

  /// A five-point star, drawn from the middle outwards.
  Path _star(Offset centre, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.42;
      final angle = -pi / 2 + i * pi / 5;
      final point = centre + Offset(cos(angle), sin(angle)) * r;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    return path..close();
  }

  @override
  bool shouldRepaint(FlagPainter oldDelegate) => oldDelegate.country != country;
}
