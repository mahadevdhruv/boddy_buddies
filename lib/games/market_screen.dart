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

/// One thing on the market stall.
class MarketItem {
  const MarketItem({
    required this.emoji,
    required this.key,
    required this.price,
  });

  final String emoji;

  /// Looked up in `Strings.marketItem`, so the word is translated.
  final String key;
  final int price;
}

/// Milo's Market: pay the exact price with coins and notes.
///
/// There is no timer and no typing. The child taps a coin to add it and taps
/// the coin in the paid pile to take it back. Paying too much is gentle: the
/// coin is not taken, and after two tries the app shows one way to make the
/// price with the coins on the stall.
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, this.items});

  /// Lets a test fix the stall. Real plays always use the built-in list.
  final List<MarketItem>? items;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const int _maxStars = 3;

  late final Level _level = Progress.instance.level;
  late final List<MarketItem> _items = widget.items ?? _stall(_level);
  late final List<int> _coins = _notes(_level);

  bool _started = false;
  bool _done = false;
  int _round = 0;
  int _earned = 0;
  int _misses = 0;
  bool _solved = false;
  String _message = '';
  final List<int> _paid = [];

  MarketItem get _item => _items[_round];
  int get _price => _item.price;
  int get _total => _paid.fold(0, (sum, coin) => sum + coin);

  /// Little uses small coins only, Middle adds a ten-rupee coin and Big also
  /// has notes, so the sums grow with the child.
  static List<int> _notes(Level level) => switch (level) {
    Level.little => const [1, 2, 5],
    Level.middle => const [1, 2, 5, 10],
    Level.big => const [1, 2, 5, 10, 20, 50],
  };

  static List<MarketItem> _stall(Level level) => switch (level) {
    Level.little => const [
      MarketItem(emoji: '🍌', key: 'banana', price: 3),
      MarketItem(emoji: '🥕', key: 'carrot', price: 4),
      MarketItem(emoji: '🍬', key: 'sweet', price: 5),
      MarketItem(emoji: '🥛', key: 'milk', price: 7),
      MarketItem(emoji: '🍎', key: 'apple', price: 9),
    ],
    Level.middle => const [
      MarketItem(emoji: '🍅', key: 'tomato', price: 8),
      MarketItem(emoji: '🥔', key: 'potato', price: 11),
      MarketItem(emoji: '🪁', key: 'kite', price: 13),
      MarketItem(emoji: '🍞', key: 'bread', price: 16),
      MarketItem(emoji: '🥭', key: 'mango', price: 18),
    ],
    Level.big => const [
      MarketItem(emoji: '🪔', key: 'diya', price: 25),
      MarketItem(emoji: '🎨', key: 'colours', price: 37),
      MarketItem(emoji: '⚽', key: 'ball', price: 48),
      MarketItem(emoji: '🏏', key: 'bat', price: 63),
      MarketItem(emoji: '🍬', key: 'sweet', price: 88),
    ],
  };

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _start() {
    setState(() => _started = true);
    _sayPay();
  }

  void _sayPay() {
    Speech.instance.speak(S.marketPayFor(S.marketItem(_item.key), _price));
  }

  void _add(int coin) {
    if (!_started || _done || _solved) return;
    if (_total + coin > _price) {
      _misses++;
      setState(() => _message = S.marketTooMuch);
      Sounds.instance.oops();
      Haptics.tap();
      Speech.instance.speak(_message);
      return;
    }

    setState(() {
      _paid.add(coin);
      _message = '';
    });
    Sounds.instance.pop();
    Haptics.tap();

    if (_total == _price) _pay();
  }

  void _takeBack(int index) {
    if (!_started || _done || _solved) return;
    setState(() {
      _paid.removeAt(index);
      _message = '';
    });
    Sounds.instance.pop();
    Haptics.tap();
  }

  void _pay() {
    setState(() {
      _solved = true;
      _earned = (_earned + 1).clamp(0, _maxStars);
      _message = S.marketThankYou(_price);
    });
    Sounds.instance.cheer();
    Haptics.correct();
    Speech.instance.speak(_message);
  }

  Future<void> _next() async {
    if (_round + 1 >= _items.length) {
      await _finish();
      return;
    }
    setState(() {
      _round++;
      _paid.clear();
      _misses = 0;
      _solved = false;
      _message = '';
    });
    _sayPay();
  }

  Future<void> _finish() async {
    final bonus = await finishGame(stars: _earned, seconds: _items.length * 20);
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
      _paid.clear();
      _misses = 0;
      _solved = false;
      _done = false;
      _message = '';
    });
    _sayPay();
  }

  /// One way to make the price with the coins on the stall, biggest first.
  String _hint() {
    var left = _price;
    final parts = <int>[];
    for (final coin in _coins.reversed) {
      while (left >= coin) {
        parts.add(coin);
        left -= coin;
      }
    }
    return parts.map((coin) => '₹$coin').join(' + ');
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: S.marketTitle,
      hud: [
        GameHudPill(text: S.gameRound(_round + 1, _items.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: !_started
          ? GameStartCard(
              emoji: '🛒',
              title: S.marketTitle,
              body: S.marketBody,
              onStart: _start,
            )
          : _done
          ? GameResultCard(
              emoji: '🛒',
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
                _stallCard(),
                const SizedBox(height: 10),
                _paidPile(),
                if (_message.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _messagePill(),
                ],
                if (_misses >= 2 && !_solved) ...[
                  const SizedBox(height: 8),
                  Text(
                    S.marketHint(_hint()),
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
        _coinsRow(),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _stallCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        children: [
          Text(_item.emoji, style: const TextStyle(fontSize: 54)),
          const SizedBox(height: 4),
          Text(
            S.marketItem(_item.key),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: KidColors.notice,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: KidColors.panelEdge, width: 2),
            ),
            child: Text(
              '₹$_price',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: KidColors.warmInk,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paidPile() {
    return Column(
      children: [
        Text(
          S.marketPaidOf(_total, _price),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: KidColors.ink,
          ),
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < _paid.length; i++)
                _PaidCoin(value: _paid[i], onTap: () => _takeBack(i)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _coinsRow() {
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
              for (final coin in _coins)
                _CoinTile(value: coin, onTap: () => _add(coin)),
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

/// A coin or note the child can tap to add to the pile.
class _CoinTile extends StatelessWidget {
  const _CoinTile({required this.value, required this.onTap});

  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final note = value >= 20;
    final colour = note ? KidColors.teal : KidColors.orange;
    return Semantics(
      button: true,
      label: S.marketCoinLabel(value),
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: Container(
            width: note ? 76 : 66,
            height: note ? 52 : 66,
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(colour),
              borderRadius: BorderRadius.circular(note ? 14 : 40),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 2,
              ),
              boxShadow: KidColors.lift(colour, depth: 4),
            ),
            child: Center(
              child: Text(
                '₹$value',
                style: const TextStyle(
                  fontSize: 20,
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

/// A coin already paid. Tapping it puts the coin back in the child's hand.
class _PaidCoin extends StatelessWidget {
  const _PaidCoin({required this.value, required this.onTap});

  final int value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: S.marketTakeBack(value),
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: KidColors.okSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KidColors.okEdge, width: 2),
            ),
            child: Text(
              '₹$value',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: KidColors.okInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
