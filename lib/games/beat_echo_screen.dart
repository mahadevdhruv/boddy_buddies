import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/haptics.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import 'game_shell.dart';

/// Beat Echo: four pads light up one after another, and the child taps them
/// back in the same order.
///
/// The flashing uses a single [AnimationController] rather than timers, so the
/// beat always stops cleanly when the screen closes. A wrong tap is gentle: the
/// beat simply plays again.
class BeatEchoScreen extends StatefulWidget {
  const BeatEchoScreen({super.key, this.sequences});

  /// Lets a test fix the beats. Real plays always make new ones.
  final List<List<int>>? sequences;

  @override
  State<BeatEchoScreen> createState() => _BeatEchoScreenState();
}

class _BeatEchoScreenState extends State<BeatEchoScreen>
    with SingleTickerProviderStateMixin {
  static const int _maxStars = 3;
  static final List<Color> _padColors = [
    KidColors.orange,
    KidColors.blue,
    KidColors.green,
    KidColors.purple,
  ];
  static const List<String> _padEmoji = ['🔴', '🔵', '🟢', '🟣'];

  late final List<int> _lengths = switch (Progress.instance.level) {
    Level.little => const [2, 3, 3],
    Level.middle => const [3, 3, 4],
    Level.big => const [3, 4, 5],
  };

  final math.Random _random = math.Random();
  late final List<List<int>> _rounds = widget.sequences ?? _buildSequences();
  late final AnimationController _watch = AnimationController(vsync: this)
    ..addListener(_onWatchTick)
    ..addStatusListener(_onWatchStatus);

  List<List<int>> _buildSequences() => [
    for (final length in _lengths) _makeSequence(length),
  ];

  List<int> _sequence = const [];
  int _lit = -1;
  int _tapIndex = 0;
  int _round = 0;
  int _earned = 0;
  int _misses = 0;

  bool _started = false;
  bool _watching = false;
  bool _solvedRound = false;
  bool _done = false;
  String _message = '';

  @override
  void dispose() {
    _watch.dispose();
    Speech.instance.stop();
    super.dispose();
  }

  List<int> _makeSequence(int length) {
    final sequence = <int>[];
    while (sequence.length < length) {
      final next = _random.nextInt(_padColors.length);
      // Never repeat the same pad twice in a row: it is much easier to see.
      if (sequence.isNotEmpty && sequence.last == next) continue;
      sequence.add(next);
    }
    return sequence;
  }

  void _start() {
    setState(() => _started = true);
    _startRound();
  }

  void _startRound() {
    _sequence = _rounds[_round];
    setState(() {
      _watching = true;
      _solvedRound = false;
      _tapIndex = 0;
      _lit = -1;
      _message = _misses > 0 ? S.beatEchoWrong : S.beatEchoWatch;
    });
    _watch
      ..duration = Duration(milliseconds: 350 + _sequence.length * 620)
      ..forward(from: 0);
    Speech.instance.speak(
      _misses > 0 ? '${S.beatEchoWrong} ${S.beatEchoWatch}' : S.beatEchoWatch,
    );
  }

  void _onWatchTick() {
    if (!_watching || _sequence.isEmpty) return;
    final step = (_watch.value * _sequence.length).floor().clamp(
      0,
      _sequence.length - 1,
    );
    if (step != _lit) setState(() => _lit = step);
  }

  void _onWatchStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_watching) return;
    setState(() {
      _watching = false;
      _lit = -1;
      _message = S.beatEchoYourTurn;
    });
    Speech.instance.speak(S.beatEchoYourTurn);
  }

  void _tapPad(int pad) {
    if (!_started || _done || _watching || _solvedRound) return;

    if (_sequence[_tapIndex] == pad) {
      _tapIndex++;
      Sounds.instance.pop();
      Haptics.tap();
      if (_tapIndex >= _sequence.length) {
        setState(() {
          _solvedRound = true;
          _earned = (_earned + 1).clamp(0, _maxStars);
          _message = S.brilliant;
        });
        Sounds.instance.cheer();
        Haptics.correct();
        Speech.instance.speak(S.brilliant);
      }
      return;
    }

    _misses++;
    Sounds.instance.oops();
    _startRound();
  }

  Future<void> _next() async {
    if (_round + 1 >= _rounds.length) {
      await _finish();
      return;
    }
    setState(() {
      _round++;
      _misses = 0;
      _message = '';
    });
    _startRound();
  }

  Future<void> _finish() async {
    final bonus = await finishGame(
      stars: _earned,
      seconds: _rounds.length * 20,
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
      _done = false;
      _message = '';
    });
    _startRound();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.beatEcho,
      hud: [
        GameHudPill(text: S.gameRound(_round + 1, _rounds.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🥁',
              title: S.beatEcho,
              body: S.beatEchoBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🥁',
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          child: Text(
            _message.isEmpty ? S.beatEchoWatch : _message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = math
                  .min((constraints.maxWidth - 56) / 2, 150.0)
                  .clamp(70.0, 150.0);
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _pad(0, size),
                        const SizedBox(width: 12),
                        _pad(1, size),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _pad(2, size),
                        const SizedBox(width: 12),
                        _pad(3, size),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (_solvedRound && !_done)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: ChunkyButton(
              label: _round + 1 >= _rounds.length
                  ? S.gameFinished
                  : S.nextTooltip,
              icon: Icons.arrow_forward_rounded,
              color: KidColors.green,
              onTap: _next,
            ),
          )
        else
          const SizedBox(height: 12),
      ],
    );
  }

  Widget _pad(int index, double size) {
    final color = _padColors[index];
    final lit =
        _lit >= 0 &&
        _sequence.isNotEmpty &&
        _lit < _sequence.length &&
        _sequence[_lit] == index;
    final face = lit ? KidColors.shade(color, 0.22) : color;

    return Semantics(
      button: true,
      label: S.padNumber(index + 1),
      onTap: () => _tapPad(index),
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: () => _tapPad(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(face),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: lit ? 1 : 0.55),
                width: lit ? 4 : 2,
              ),
              boxShadow: KidColors.lift(color, depth: lit ? 10 : 5),
            ),
            child: Center(
              child: AnimatedScale(
                duration: const Duration(milliseconds: 140),
                scale: lit ? 1.18 : 1,
                child: Text(
                  _padEmoji[index],
                  style: TextStyle(fontSize: size * 0.38),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
