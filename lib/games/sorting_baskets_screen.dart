import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/haptics.dart';
import '../data/progress.dart';
import '../data/sorting.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import 'game_shell.dart';

/// The item the child is sorting right now. A test reads the name from here so
/// it can tap the right basket without guessing the shuffled order.
const Key sortingItemKey = Key('sorting-item');

/// One basket's card. The key lets a test check the gentle hint highlight.
Key sortingBasketKey(String id) => Key('sorting-basket-$id');

/// Sorting Baskets: one thing at a time, and two baskets to choose from.
///
/// A play has three rounds of three things. The child sees and hears one thing,
/// then taps the basket it belongs in. A wrong basket is gentle and never a red
/// cross; after two misses the right basket glows green. One bonus star is
/// earned for each finished round, up to three, so the game never changes a
/// subject's score or the sticker pacing.
class SortingBasketsScreen extends StatefulWidget {
  const SortingBasketsScreen({super.key, this.rounds});

  /// Lets a test fix the rounds. A real play uses the three rounds for the
  /// child's level.
  final List<SortingRound>? rounds;

  @override
  State<SortingBasketsScreen> createState() => _SortingBasketsScreenState();
}

class _SortingBasketsScreenState extends State<SortingBasketsScreen> {
  static const int _maxStars = 3;
  static const int _secondsPerItem = 10;

  final math.Random _random = math.Random();

  late final List<SortingRound> _rounds = List.of(
    widget.rounds ?? sortingRoundsFor(Progress.instance.level),
  );
  late List<SortingItem> _items = _shuffledItems(_rounds.first);

  final Map<String, List<SortingItem>> _placed = {};

  bool _started = false;
  bool _done = false;
  int _roundIndex = 0;
  int _itemIndex = 0;
  int _earned = 0;
  int _misses = 0;
  bool _hintShown = false;
  bool _solved = false;
  String _message = '';

  SortingRound get _round => _rounds[_roundIndex];
  SortingItem get _item => _items[_itemIndex];
  bool get _lastItem => _itemIndex + 1 >= _items.length;
  bool get _lastRound => _roundIndex + 1 >= _rounds.length;

  List<SortingItem> _shuffledItems(SortingRound round) =>
      List.of(round.items)..shuffle(_random);

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    _sayItem();
  }

  void _sayItem() {
    Speech.instance.speakContent(S.sortingPrompt(S.sortingItemName(_item.id)));
  }

  void _choose(SortingBasket basket) {
    if (!_started || _done || _solved) return;
    if (basket.id == _item.basketId) {
      setState(() {
        _solved = true;
        _message = S.sortingRight(
          S.sortingItemName(_item.id),
          S.sortingBasketName(basket.id),
        );
        _placed.putIfAbsent(basket.id, () => []).add(_item);
      });
      Sounds.instance.cheer();
      Haptics.correct();
      Speech.instance.speak(_message);
      return;
    }

    setState(() {
      _misses++;
      _hintShown = _misses >= 2;
      _message = S.sortingWrong;
    });
    Sounds.instance.oops();
    Haptics.tap();
    Speech.instance.speak(_message);
  }

  Future<void> _next() async {
    if (!_lastItem) {
      setState(() {
        _itemIndex++;
        _misses = 0;
        _hintShown = false;
        _solved = false;
        _message = '';
      });
      _sayItem();
      return;
    }

    // A finished round is worth one star, however many gentle retries it took.
    setState(() => _earned = (_earned + 1).clamp(0, _maxStars));

    if (_lastRound) {
      await _finish();
      return;
    }

    setState(() {
      _roundIndex++;
      _items = _shuffledItems(_round);
      _itemIndex = 0;
      _misses = 0;
      _hintShown = false;
      _solved = false;
      _message = '';
      _placed.clear();
    });
    _sayItem();
  }

  Future<void> _finish() async {
    final bonus = await finishGame(
      stars: _earned,
      seconds: _rounds.length * 3 * _secondsPerItem,
    );
    if (!mounted) return;
    setState(() => _done = true);
    await Speech.instance.speak(S.gameBonus(bonus));
    Sounds.instance.cheer();
    Haptics.success();
  }

  void _restart() {
    setState(() {
      _roundIndex = 0;
      _items = _shuffledItems(_rounds.first);
      _itemIndex = 0;
      _earned = 0;
      _misses = 0;
      _hintShown = false;
      _solved = false;
      _done = false;
      _message = '';
      _placed.clear();
    });
    _sayItem();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.sortingTitle,
      hud: [
        GameHudPill(text: S.gameRound(_roundIndex + 1, _rounds.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🧺',
              title: S.sortingTitle,
              body: S.sortingBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🧺',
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
                _itemCard(),
                const SizedBox(height: 10),
                Text(
                  S.sortingQuestion,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
                if (_message.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _messagePill(),
                ],
                const SizedBox(height: 14),
                _baskets(),
              ],
            ),
          ),
        ),
        if (_solved)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: ChunkyButton(
              label: _lastItem
                  ? (_lastRound ? S.sortingFinish : S.sortingNextRound)
                  : S.nextTooltip,
              icon: Icons.arrow_forward_rounded,
              color: KidColors.green,
              onTap: _next,
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _itemCard() {
    final name = S.sortingItemName(_item.id);
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Semantics(
        image: true,
        label: name,
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_item.emoji, style: const TextStyle(fontSize: 58)),
              const SizedBox(height: 2),
              Text(
                name,
                key: sortingItemKey,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: KidColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _baskets() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = ((constraints.maxWidth - 12) / 2).clamp(120.0, 230.0);
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final basket in _round.baskets)
              _BasketCard(
                basket: basket,
                width: width,
                placed: _placed[basket.id] ?? const <SortingItem>[],
                highlighted:
                    _hintShown && !_solved && basket.id == _item.basketId,
                onTap: () => _choose(basket),
              ),
          ],
        );
      },
    );
  }

  Widget _messagePill() {
    final good = _solved;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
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

/// One big basket the child can tap. The things already sorted into it stay
/// visible, so the round has a small sense of progress.
class _BasketCard extends StatelessWidget {
  const _BasketCard({
    required this.basket,
    required this.width,
    required this.placed,
    required this.highlighted,
    required this.onTap,
  });

  final SortingBasket basket;
  final double width;
  final List<SortingItem> placed;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? KidColors.green : KidColors.orange;
    final name = S.sortingBasketName(basket.id);

    return Semantics(
      button: true,
      label: name,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            key: sortingBasketKey(basket.id),
            duration: const Duration(milliseconds: 180),
            width: width,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: highlighted
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.6),
                width: highlighted ? 3 : 2,
              ),
              boxShadow: KidColors.lift(color, depth: 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(basket.emoji, style: const TextStyle(fontSize: 36)),
                const SizedBox(height: 4),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                if (placed.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final item in placed)
                        Text(item.emoji, style: const TextStyle(fontSize: 22)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
