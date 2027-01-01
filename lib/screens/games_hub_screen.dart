import 'package:flutter/material.dart';

import '../data/progress.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../games/beat_echo_screen.dart';
import '../games/bubble_count_screen.dart';
import '../games/flag_match_screen.dart';
import '../games/game_card.dart';
import '../games/listen_and_find_screen.dart';
import '../games/market_screen.dart';
import '../games/memory_pairs_screen.dart';
import '../games/odd_one_out_screen.dart';
import '../games/pattern_parade_screen.dart';
import '../games/rhyme_time_screen.dart';
import '../games/sorting_baskets_screen.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'fruit_game_screen.dart';

/// The Play Park: one place for every game, so new games can be added without
/// crowding the home screen.
///
/// The first three games are always open. Later games unlock with stars, which
/// keeps the star rewards meaningful without ever asking for money.
class GamesHubScreen extends StatefulWidget {
  const GamesHubScreen({super.key});

  @override
  State<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends State<GamesHubScreen> {
  late final List<_Game> _games = [
    _Game(
      id: 'fruit',
      emoji: '🍎',
      title: S.fruitGameTitle,
      color: KidColors.red,
      requiredStars: 0,
      build: () => const FruitGameScreen(),
    ),
    _Game(
      id: 'memory',
      emoji: '🃏',
      title: S.memoryPairs,
      color: KidColors.blue,
      requiredStars: 0,
      build: () => const MemoryPairsScreen(),
    ),
    _Game(
      id: 'pattern',
      emoji: '🔁',
      title: S.patternParade,
      color: KidColors.purple,
      requiredStars: 0,
      build: () => const PatternParadeScreen(),
    ),
    _Game(
      id: 'odd',
      emoji: '🧩',
      title: S.oddOneOut,
      color: KidColors.teal,
      requiredStars: 15,
      build: () => const OddOneOutScreen(),
    ),
    _Game(
      id: 'listen',
      emoji: '👂',
      title: S.listenAndFind,
      color: KidColors.orange,
      requiredStars: 25,
      build: () => const ListenAndFindScreen(),
    ),
    _Game(
      id: 'bubble',
      emoji: '🫧',
      title: S.bubbleCount,
      color: KidColors.blue,
      requiredStars: 35,
      build: () => const BubbleCountScreen(),
    ),
    _Game(
      id: 'beat',
      emoji: '🥁',
      title: S.beatEcho,
      color: KidColors.green,
      requiredStars: 45,
      build: () => const BeatEchoScreen(),
    ),
    _Game(
      id: 'market',
      emoji: '🛒',
      title: S.marketTitle,
      color: KidColors.orangeDeep,
      requiredStars: 55,
      build: () => const MarketScreen(),
    ),
    _Game(
      id: 'flag',
      emoji: '🚩',
      title: S.flagMatchTitle,
      color: KidColors.red,
      requiredStars: 65,
      build: () => const FlagMatchScreen(),
    ),
    _Game(
      id: 'sorting',
      emoji: '🧺',
      title: S.sortingTitle,
      color: KidColors.teal,
      requiredStars: 75,
      build: () => const SortingBasketsScreen(),
    ),
    _Game(
      id: 'rhyme',
      emoji: '🎵',
      title: S.rhymeTimeTitle,
      color: KidColors.purple,
      requiredStars: 85,
      build: () => const RhymeTimeScreen(),
    ),
  ];

  int get _total => Progress.instance.totalStars(allSubjects.map((s) => s.id));

  Future<void> _open(_Game game) async {
    // A game outside the free tier asks for a grown-up. A price is never shown
    // to a child and the star gate still applies after the unlock.
    if (!Progress.instance.isGameUnlocked(game.id)) {
      await Speech.instance.speak(S.askAGrownUp);
      if (!mounted) return;
      _snack(S.askAGrownUp);
      return;
    }
    if (_total < game.requiredStars) {
      final needed = game.requiredStars - _total;
      await Speech.instance.speak(S.unlockMore(needed));
      if (!mounted) return;
      _snack(S.unlockMore(needed));
      return;
    }
    if (Progress.instance.timeIsUp) {
      await Speech.instance.speak(S.timeUpBanner);
      if (!mounted) return;
      _snack(S.timeUpBanner);
      return;
    }

    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => game.build()));
    if (!mounted) return;
    setState(() {});
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return KidScaffold(
      title: S.playPark,
      mood: SceneMood.meadow,
      maxWidth: 900,
      child: Column(
        children: [
          _header(),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 150,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.86,
              ),
              itemCount: _games.length,
              itemBuilder: (context, index) {
                final game = _games[index];
                final purchaseLocked = !Progress.instance.isGameUnlocked(
                  game.id,
                );
                final starLocked = _total < game.requiredStars;
                return GameCard(
                  emoji: game.emoji,
                  title: game.title,
                  color: game.color,
                  lockedLabel: purchaseLocked
                      ? S.lockedLabel
                      : starLocked
                      ? S.gameLocked(game.requiredStars)
                      : null,
                  lockedStars: starLocked && !purchaseLocked
                      ? game.requiredStars
                      : null,
                  lockedBadge: purchaseLocked ? S.lockedLabel : null,
                  onTap: () => _open(game),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: ChunkyCard(
        color: KidColors.card,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Row(
          children: [
            const Text('🎪', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.playParkBody,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: KidColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _pill('⭐ $_total'),
                      _pill(S.gamesPlayedCount(Progress.instance.gamesPlayed)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: KidColors.notice,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KidColors.panelEdge, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: KidColors.warmInk,
        ),
      ),
    );
  }
}

/// One entry in the Play Park.
class _Game {
  const _Game({
    required this.id,
    required this.emoji,
    required this.title,
    required this.color,
    required this.requiredStars,
    required this.build,
  });

  /// The id used by [Progress.isGameUnlocked], so the free tier lives in one
  /// place and never in a screen.
  final String id;
  final String emoji;
  final String title;
  final Color color;
  final int requiredStars;
  final Widget Function() build;
}
