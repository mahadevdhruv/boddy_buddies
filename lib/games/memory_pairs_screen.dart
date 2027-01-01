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

/// Memory Pairs: turn over two cards at a time and find the matching pairs.
///
/// There are no timers. Two cards that do not match simply stay visible until
/// the next tap, which gives the child as long as they like to look.
class MemoryPairsScreen extends StatefulWidget {
  const MemoryPairsScreen({super.key, this.faces});

  /// Lets a test choose the cards. Real plays always use the built-in deck.
  final List<String>? faces;

  @override
  State<MemoryPairsScreen> createState() => _MemoryPairsScreenState();
}

class _MemoryPairsScreenState extends State<MemoryPairsScreen> {
  static const int _maxStars = 3;
  static const List<String> _deck = [
    '🐶',
    '🐰',
    '🐼',
    '🐧',
    '🤖',
    '🐢',
    '🦉',
    '🐵',
    '🦓',
    '🍎',
    '🌻',
    '🚀',
  ];

  late final int _pairs =
      widget.faces?.length ??
      switch (Progress.instance.level) {
        Level.little => 3,
        Level.middle => 4,
        Level.big => 5,
      };

  final math.Random _random = math.Random();
  late List<String> _cards = _makeDeck();
  final Set<int> _matched = {};
  final List<int> _flipped = [];

  bool _started = false;
  bool _done = false;
  int _earned = 0;
  String _message = '';

  List<String> _makeDeck() {
    final faces = widget.faces;
    if (faces != null) return [...faces, ...faces];
    final shuffled = List.of(_deck)..shuffle(_random);
    final chosen = shuffled.take(_pairs).toList();
    return [...chosen, ...chosen]..shuffle(_random);
  }

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    Speech.instance.speakContent(S.memoryPairsBody);
  }

  void _tap(int index) {
    if (!_started || _done) return;
    if (_matched.contains(index) || _flipped.contains(index)) return;

    // A mismatched pair stays face up until the next tap, so the child can
    // take as long as they like to remember it.
    if (_flipped.length == 2) {
      setState(() {
        _flipped.clear();
        _message = '';
      });
    }

    setState(() => _flipped.add(index));
    Sounds.instance.pop();
    Haptics.tap();

    if (_flipped.length < 2) return;

    final first = _cards[_flipped[0]];
    final second = _cards[_flipped[1]];
    if (first == second) {
      setState(() {
        _matched.addAll(_flipped);
        _flipped.clear();
        _earned = (_earned + 1).clamp(0, _maxStars);
        _message = S.gameMatch;
      });
      Sounds.instance.cheer();
      Haptics.correct();
      Speech.instance.speak(S.gameMatch);
      if (_matched.length == _cards.length) _finish();
    } else {
      setState(() => _message = S.gameNoMatch);
      Sounds.instance.oops();
      Speech.instance.speak(S.gameNoMatch);
    }
  }

  Future<void> _finish() async {
    final bonus = await finishGame(stars: _earned, seconds: _pairs * 20);
    if (!mounted) return;
    setState(() => _done = true);
    await Speech.instance.speak(S.gameBonus(bonus));
    Sounds.instance.cheer();
    Haptics.success();
  }

  void _newBoard() {
    setState(() {
      _cards = _makeDeck();
      _matched.clear();
      _flipped.clear();
      _earned = 0;
      _done = false;
      _message = '';
    });
    Speech.instance.speakContent(S.memoryPairsBody);
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.memoryPairs,
      hud: [
        GameHudPill(text: S.gamePairsFound(_matched.length ~/ 2, _pairs)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🃏',
              title: S.memoryPairs,
              body: S.memoryPairsBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🃏',
              title: S.gameBoardDone,
              bonus: _earned,
              onReplay: _newBoard,
              extraLabel: S.gameNextBoard,
              onExtra: _newBoard,
            )
          : null,
      child: _board(),
    );
  }

  Widget _board() {
    final columns = _pairs >= 4 ? 4 : 3;
    return Column(
      children: [
        if (_message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _messagePill(),
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: GridView.count(
                  crossAxisCount: columns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.86,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var i = 0; i < _cards.length; i++)
                      _MemoryCard(
                        face: _cards[i],
                        faceUp: _matched.contains(i) || _flipped.contains(i),
                        matched: _matched.contains(i),
                        onTap: () => _tap(i),
                        index: i,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _messagePill() {
    final good = _message == S.gameMatch;
    return Container(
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

/// One card. The back shows a soft question mark; the front shows the animal.
class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.face,
    required this.faceUp,
    required this.matched,
    required this.onTap,
    required this.index,
  });

  final String face;
  final bool faceUp;
  final bool matched;
  final VoidCallback onTap;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = matched ? KidColors.green : KidColors.blue;
    return Semantics(
      button: !faceUp,
      label: faceUp ? face : S.cardNumber(index + 1),
      onTap: faceUp ? null : onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: faceUp ? null : onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.65),
                width: 2,
              ),
              boxShadow: KidColors.lift(color, depth: 4),
            ),
            child: Center(
              child: faceUp
                  ? Text(face, style: const TextStyle(fontSize: 34))
                  : const Text(
                      '❓',
                      style: TextStyle(fontSize: 28, color: Colors.white),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
