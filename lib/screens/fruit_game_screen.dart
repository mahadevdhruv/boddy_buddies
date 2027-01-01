import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../data/haptics.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/milo.dart';
import '../widgets/scene_background.dart';

/// A little reward game: fruit falls from the sky and the child taps it to
/// catch it. Every catch earns a bonus star, up to five per game.
///
/// Only Flutter's built-in animation tools are used (a [Ticker] and
/// [Positioned] widgets), and the game works fully offline.
class FruitGameScreen extends StatefulWidget {
  const FruitGameScreen({super.key});

  @override
  State<FruitGameScreen> createState() => _FruitGameScreenState();
}

class _FruitGameScreenState extends State<FruitGameScreen>
    with SingleTickerProviderStateMixin {
  static const int _gameSeconds = 20;
  static const int _maxBonus = 5;
  static const List<String> _fruitEmoji = ['🍎', '🍌', '🍓', '🍊', '🍇', '🍐'];

  final math.Random _random = math.Random();
  final List<_Fruit> _fruits = [];

  late final Ticker _ticker;

  Duration _last = Duration.zero;
  double _elapsed = 0;
  double _spawnIn = 0;
  int _caught = 0;
  bool _running = false;
  bool _done = false;

  int get _bonus => math.min(_caught, _maxBonus);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Speech.instance.speakAs(BuddyCharacter.milo, S.fruitGameBody);
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() {
      _fruits.clear();
      _elapsed = 0;
      _spawnIn = 0;
      _caught = 0;
      _running = true;
      _done = false;
    });
    _last = Duration.zero;
    _ticker.stop();
    _ticker.start();
    Sounds.instance.pop();
    Speech.instance.speakAs(BuddyCharacter.milo, S.fruitGameHint);
  }

  void _tick(Duration now) {
    if (!_running) return;
    final dt = _last == Duration.zero
        ? 0.0
        : (now - _last).inMicroseconds / Duration.microsecondsPerSecond;
    _last = now;
    // Never jump more than a frame or two, so a paused app cannot drop fruit.
    final step = dt.clamp(0.0, 0.05);

    _elapsed += step;
    _spawnIn -= step;

    if (_spawnIn <= 0) {
      _spawnIn = 0.55 + _random.nextDouble() * 0.35;
      _fruits.add(
        _Fruit(
          emoji: _fruitEmoji[_random.nextInt(_fruitEmoji.length)],
          x: 0.10 + _random.nextDouble() * 0.80,
          speed: 0.30 + _random.nextDouble() * 0.16,
        ),
      );
    }

    for (final fruit in _fruits) {
      fruit.y += fruit.speed * step;
    }
    _fruits.removeWhere((fruit) => fruit.y > 1.15);

    if (_elapsed >= _gameSeconds) {
      _finish();
      return;
    }
    setState(() {});
  }

  Future<void> _finish() async {
    _ticker.stop();
    final bonus = _bonus;
    setState(() {
      _running = false;
      _done = true;
      _fruits.clear();
    });
    await Progress.instance.addBonusStars(bonus);
    await Progress.instance.recordGame();
    await Progress.instance.addPlaySeconds(_gameSeconds);
    await Speech.instance.speakAs(
      BuddyCharacter.milo,
      '${S.fruitGameDone(_caught)} ${S.fruitBonus(bonus)}',
    );
    Sounds.instance.cheer();
    Haptics.success();
  }

  void _catch(_Fruit fruit) {
    if (!_running) return;
    setState(() {
      _fruits.remove(fruit);
      _caught++;
    });
    Sounds.instance.pop();
    Haptics.tap();
  }

  @override
  Widget build(BuildContext context) {
    return KidScaffold(
      title: S.fruitGameTitle,
      mood: SceneMood.day,
      maxWidth: 900,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              if (_running)
                for (final fruit in _fruits)
                  Positioned(
                    left: fruit.x * w - 26,
                    top: fruit.y * h - 26,
                    child: Semantics(
                      button: true,
                      label: S.fruitLabel,
                      onTap: () => _catch(fruit),
                      child: ExcludeSemantics(
                        child: GestureDetector(
                          onTap: () => _catch(fruit),
                          child: SizedBox(
                            width: 52,
                            height: 52,
                            child: Center(
                              child: _FruitBubble(emoji: fruit.emoji),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              Positioned(top: 10, left: 12, right: 12, child: _hud()),
              if (!_running)
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _done ? _resultCard() : _startCard(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _hud() {
    // A Wrap keeps the three counters readable on small phones and when the
    // phone's text size is set to large.
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      alignment: WrapAlignment.spaceBetween,
      children: [
        _pill(
          '⏱ ${S.fruitTimeLeft(math.max(0, _gameSeconds - _elapsed.floor()))}',
        ),
        _pill('🧺 ${S.fruitCaught(_caught)}'),
        _pill('⭐ $_bonus / $_maxBonus'),
      ],
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: KidColors.soft,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: KidColors.ink,
        ),
      ),
    );
  }

  Widget _startCard() {
    return ChunkyCard(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Buddy(size: 90),
          const SizedBox(height: 6),
          Text(
            S.fruitGameTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            S.fruitGameBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: S.fruitGameStart,
            icon: Icons.play_arrow_rounded,
            color: KidColors.orangeDeep,
            fontSize: 18,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            onTap: _start,
          ),
        ],
      ),
    );
  }

  Widget _resultCard() {
    return ChunkyCard(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EmojiBadge(emoji: '🧺', size: 76, emojiSize: 42),
          const SizedBox(height: 10),
          Text(
            S.fruitGameDone(_caught),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: KidColors.notice,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KidColors.panelEdge, width: 2),
            ),
            child: Text(
              S.fruitBonus(_bonus),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: KidColors.warmInk,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              ChunkyButton(
                label: S.replayTooltip,
                icon: Icons.replay_rounded,
                color: KidColors.orangeDeep,
                onTap: _start,
              ),
              ChunkyButton(
                label: S.home,
                icon: Icons.home_rounded,
                color: KidColors.teal,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The round, shadowed fruit the child taps.
class _FruitBubble extends StatelessWidget {
  const _FruitBubble({required this.emoji});

  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.35),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            offset: const Offset(0, 4),
            blurRadius: 8,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 30))),
    );
  }
}

/// One piece of falling fruit.
class _Fruit {
  _Fruit({required this.emoji, required this.x, required this.speed});

  final String emoji;

  /// Where it is across the screen, 0 to 1.
  final double x;

  /// How fast it falls, in screen heights per second.
  final double speed;

  /// How far down the screen it has fallen, 0 to 1.
  double y = -0.08;
}
