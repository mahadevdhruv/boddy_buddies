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

/// Bubble Count: bubbles float on the screen, the child pops every one, then
/// taps how many there were.
///
/// There is no timer. A wrong number is always gentle: the child tries again,
/// and after two misses the right number turns green.
class BubbleCountScreen extends StatefulWidget {
  const BubbleCountScreen({super.key});

  @override
  State<BubbleCountScreen> createState() => _BubbleCountScreenState();
}

class _BubbleCountScreenState extends State<BubbleCountScreen> {
  static const int _maxStars = 3;

  late final List<int> _counts = switch (Progress.instance.level) {
    Level.little => const [3, 4, 5],
    Level.middle => const [4, 6, 7],
    Level.big => const [6, 8, 9],
  };

  final math.Random _random = math.Random();
  final Set<int> _popped = {};

  bool _started = false;
  bool _done = false;
  int _round = 0;
  int _earned = 0;
  int _misses = 0;
  bool _solved = false;
  bool _revealed = false;
  String _message = '';
  late List<int> _options;

  int get _count => _counts[_round];
  bool get _allPopped => _popped.length >= _count;

  @override
  void initState() {
    super.initState();
    _options = _makeOptions(_count);
  }

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    Speech.instance.speakContent(S.bubblePopAll);
  }

  /// Four possible answers: the right number and three neighbours.
  List<int> _makeOptions(int count) {
    final options = <int>{count};
    var guard = 0;
    while (options.length < 4 && guard++ < 100) {
      final offset = _random.nextInt(5) - 2;
      final candidate = count + offset;
      if (candidate >= 1 && candidate <= 12) options.add(candidate);
    }
    var extra = 1;
    while (options.length < 4) {
      options.add(count + extra++);
    }
    return options.toList()..shuffle(_random);
  }

  void _pop(int index) {
    if (!_started || _done || _allPopped || _popped.contains(index)) return;
    setState(() => _popped.add(index));
    Sounds.instance.pop();
    Haptics.tap();
    if (_allPopped) {
      Speech.instance.speak(S.bubbleHowMany);
    }
  }

  void _answer(int value) {
    if (_solved) return;
    if (value == _count) {
      setState(() {
        _solved = true;
        _earned = (_earned + 1).clamp(0, _maxStars);
        _message = S.bubblesPopped(_count);
      });
      Sounds.instance.cheer();
      Haptics.correct();
      Speech.instance.speak(_message);
      return;
    }

    _misses++;
    setState(() {
      _revealed = _misses >= 2;
      _message = _revealed ? S.greenAnswer : S.tryAgain;
    });
    Sounds.instance.oops();
    Speech.instance.speak(_message);
  }

  Future<void> _next() async {
    if (_round + 1 >= _counts.length) {
      await _finish();
      return;
    }
    setState(() {
      _round++;
      _popped.clear();
      _misses = 0;
      _solved = false;
      _revealed = false;
      _message = '';
      _options = _makeOptions(_count);
    });
    Speech.instance.speakContent(S.bubblePopAll);
  }

  Future<void> _finish() async {
    final bonus = await finishGame(
      stars: _earned,
      seconds: _counts.length * 15,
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
      _popped.clear();
      _misses = 0;
      _solved = false;
      _revealed = false;
      _done = false;
      _message = '';
      _options = _makeOptions(_count);
    });
    Speech.instance.speakContent(S.bubblePopAll);
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.bubbleCount,
      hud: [
        GameHudPill(text: S.gameRound(_round + 1, _counts.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🫧',
              title: S.bubbleCount,
              body: S.bubbleCountBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🫧',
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
            _allPopped ? S.bubbleHowMany : S.bubblePopAll,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
        ),
        if (_message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: _messagePill(),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < _count; i++)
                    _Bubble(
                      index: i,
                      popped: _popped.contains(i),
                      onTap: () => _pop(i),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (_allPopped) _answers(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _answers() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final option in _options)
                _NumberTile(
                  number: option,
                  highlight: (_revealed || _solved) && option == _count,
                  onTap: () => _answer(option),
                ),
            ],
          ),
          if (_solved) ...[
            const SizedBox(height: 10),
            ChunkyButton(
              label: S.nextTooltip,
              icon: Icons.arrow_forward_rounded,
              color: KidColors.green,
              onTap: _next,
            ),
          ],
        ],
      ),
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

/// One round, tappable bubble. A popped bubble stays in place, faint and
/// sparkly, so the board never jumps around.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.index,
    required this.popped,
    required this.onTap,
  });

  final int index;
  final bool popped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !popped,
      label: S.bubbleNumber(index + 1),
      onTap: popped ? null : onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: popped ? null : onTap,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: popped ? 0.28 : 1,
            child: AnimatedScale(
              duration: const Duration(milliseconds: 220),
              scale: popped ? 0.82 : 1,
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  gradient: KidColors.tileGradient(
                    popped ? KidColors.teal : KidColors.blue,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.85),
                    width: 2.5,
                  ),
                  boxShadow: KidColors.lift(KidColors.blue, depth: 4),
                ),
                child: Center(
                  child: Text(
                    popped ? '✨' : '🫧',
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A big number the child can tap.
class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.number,
    required this.highlight,
    required this.onTap,
  });

  final int number;
  final bool highlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = highlight ? KidColors.green : KidColors.orange;
    return Semantics(
      button: true,
      label: '$number',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 2,
              ),
              boxShadow: KidColors.lift(color, depth: 4),
            ),
            child: Center(
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
