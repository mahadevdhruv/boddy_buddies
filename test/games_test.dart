import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/games/beat_echo_screen.dart';
import 'package:body_buddies/games/bubble_count_screen.dart';
import 'package:body_buddies/games/memory_pairs_screen.dart';
import 'package:body_buddies/games/pattern_parade_screen.dart';
import 'package:body_buddies/games/quiz_game_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/widgets/chunky.dart';

/// Checks the Play Park and the six mini games: gentle retries, the bonus star
/// cap, and the star locks in the hub.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();

    // Text to speech is not available in tests, so pretend it worked.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(411, 891),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Finds the big tappable picture or pad with this TalkBack label. The
  /// Semantics widget exists even when the semantics tree is switched off, so
  /// no extra setup is needed.
  Finder byLabel(String label) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );

  /// Taps picture answers until the round is solved, which works without
  /// knowing which picture is the right one.
  Future<bool> solveRound(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      final tiles = find.byType(Pressable);
      if (i >= tiles.evaluate().length) break;
      await tester.tap(tiles.at(i));
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text(S.nextTooltip).evaluate().isNotEmpty) return true;
    }
    return false;
  }

  Future<void> tapNext(WidgetTester tester) async {
    final next = find.text(S.nextTooltip);
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('the shared quiz game', () {
    QuizGameScreen oneRound() => const QuizGameScreen(
      title: 'Test game',
      intro: 'Tap the fruit.',
      emoji: '🍎',
      rounds: [
        QuizRound(
          prompt: Text('Pick one'),
          spoken: 'Pick one',
          choices: [
            QuizChoice(emoji: '🍎', label: 'apple', correct: false),
            QuizChoice(emoji: '🍌', label: 'banana', correct: true),
            QuizChoice(emoji: '🍇', label: 'grapes', correct: false),
          ],
        ),
      ],
    );

    testWidgets('shows a start card and then the picture answers', (
      tester,
    ) async {
      await pumpScreen(tester, oneRound());

      expect(find.text('Test game'), findsWidgets);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Round 1 of 1'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Start'), findsNothing);
      expect(find.byType(Pressable), findsNWidgets(3));
      expect(find.text('Round 1 of 1'), findsOneWidget);
      expect(find.text('⭐ 0 / 3'), findsOneWidget);
    });

    testWidgets('a wrong tap is gentle and never shows a red cross', (
      tester,
    ) async {
      await pumpScreen(tester, oneRound());
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('apple'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(S.tryAgain), findsOneWidget);
      expect(find.text('❌'), findsNothing);
      expect(find.text('⭐ 0 / 3'), findsOneWidget);

      // A second miss shows which picture is right.
      await tester.tap(find.text('grapes'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text(S.greenAnswer), findsOneWidget);

      await tester.tap(find.text('banana'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text(S.brilliant), findsOneWidget);
      expect(find.text('⭐ 1 / 3'), findsOneWidget);
      expect(find.text('❌'), findsNothing);
    });

    testWidgets('the last round ends with a result card and three stars', (
      tester,
    ) async {
      await pumpScreen(tester, oneRound());
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(await solveRound(tester), isTrue);
      await tapNext(tester);

      expect(find.text(S.gameFinished), findsOneWidget);
      expect(find.text(S.gameBonus(1)), findsOneWidget);
      expect(Progress.instance.bonusStars, 1);
      expect(Progress.instance.gamesPlayed, 1);
    });
  });

  group('Pattern Parade', () {
    testWidgets('three solved rounds give three bonus stars and one play', (
      tester,
    ) async {
      await pumpScreen(tester, const PatternParadeScreen());
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      for (var round = 0; round < 3; round++) {
        expect(find.text('Round ${round + 1} of 3'), findsOneWidget);
        expect(await solveRound(tester), isTrue);
        await tapNext(tester);
      }

      expect(find.text(S.gameFinished), findsOneWidget);
      expect(find.text(S.gameBonus(3)), findsOneWidget);
      expect(Progress.instance.bonusStars, 3);
      expect(Progress.instance.gamesPlayed, 1);
    });

    testWidgets('a game can be played again', (tester) async {
      await pumpScreen(tester, const PatternParadeScreen());
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      for (var round = 0; round < 3; round++) {
        await solveRound(tester);
        await tapNext(tester);
      }
      expect(Progress.instance.bonusStars, 3);

      await tester.tap(find.text(S.replayTooltip));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.gameFinished), findsNothing);
      expect(find.text('Round 1 of 3'), findsOneWidget);
      expect(find.text('⭐ 0 / 3'), findsOneWidget);
    });
  });

  group('Memory Pairs', () {
    testWidgets('matching every pair finishes the board with three stars', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const MemoryPairsScreen(faces: ['🐶', '🐰', '🐼']),
      );
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('0 of 3 pairs'), findsOneWidget);

      // Card 1 matches card 4, card 2 matches card 5, and so on.
      for (var i = 0; i < 3; i++) {
        await tester.tap(byLabel('Card ${i + 1}'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(byLabel('Card ${i + 4}'));
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(find.text(S.gameBoardDone), findsOneWidget);
      expect(find.text(S.gameBonus(3)), findsOneWidget);
      expect(Progress.instance.bonusStars, 3);
      expect(Progress.instance.gamesPlayed, 1);
    });

    testWidgets('two cards that do not match stay face up and are gentle', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const MemoryPairsScreen(faces: ['🐶', '🐰', '🐼']),
      );
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(byLabel('Card 1'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.tap(byLabel('Card 2'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(S.gameNoMatch), findsOneWidget);
      expect(find.text('❌'), findsNothing);
      // Both faces are still showing while the child looks at them.
      expect(find.text('🐶'), findsOneWidget);
      expect(find.text('🐰'), findsOneWidget);
    });
  });

  group('Bubble Count', () {
    testWidgets('popping every bubble and counting them earns a star', (
      tester,
    ) async {
      await pumpScreen(tester, const BubbleCountScreen());
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 300));

      // Little's first round has three bubbles.
      expect(find.text(S.bubblePopAll), findsOneWidget);
      for (var i = 1; i <= 3; i++) {
        await tester.tap(byLabel('Bubble $i'));
        await tester.pump(const Duration(milliseconds: 200));
      }

      expect(find.text(S.bubbleHowMany), findsOneWidget);
      await tester.tap(find.text('3'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.bubblesPopped(3)), findsOneWidget);
      expect(find.text('⭐ 1 / 3'), findsOneWidget);
      expect(find.text('❌'), findsNothing);
    });
  });

  group('Beat Echo', () {
    testWidgets('watching the beat and tapping it back earns a star', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const BeatEchoScreen(
          sequences: [
            [0, 1],
            [1, 2],
            [2, 3],
          ],
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text(S.beatEchoWatch), findsOneWidget);

      // Let the two-pad beat finish flashing.
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pump();
      expect(find.text(S.beatEchoYourTurn), findsOneWidget);

      await tester.tap(byLabel('Pad 1'));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(byLabel('Pad 2'));
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text(S.brilliant), findsOneWidget);
      expect(find.text('⭐ 1 / 3'), findsOneWidget);
    });

    testWidgets('a wrong tap plays the beat again without a red cross', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const BeatEchoScreen(
          sequences: [
            [0, 1],
            [1, 2],
            [2, 3],
          ],
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 2000));
      await tester.pump();

      // Pad 3 is not the first pad of the beat.
      await tester.tap(byLabel('Pad 3'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text(S.beatEchoWrong), findsOneWidget);
      expect(find.text('❌'), findsNothing);
      expect(find.text('⭐ 0 / 3'), findsOneWidget);
    });
  });

  group('Play Park', () {
    testWidgets('shows every game and locks the later ones behind stars', (
      tester,
    ) async {
      // The star locks are the point here, so start from the full app.
      await Progress.instance.setOwnsFull(true);
      await pumpScreen(tester, const GamesHubScreen());

      expect(find.text(S.playPark), findsWidgets);
      expect(find.text(S.fruitGameTitle), findsOneWidget);
      expect(find.text(S.memoryPairs), findsOneWidget);
      expect(find.text(S.patternParade), findsOneWidget);
      expect(find.text(S.oddOneOut), findsOneWidget);
      expect(find.text(S.beatEcho), findsOneWidget);

      // Later games show how many stars they need.
      expect(find.text('⭐ 15'), findsOneWidget);
      expect(find.text('⭐ 45'), findsOneWidget);

      await tester.tap(find.text(S.oddOneOut));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      // Still in the park, with a gentle hint.
      expect(find.text(S.playPark), findsWidgets);
      expect(find.text(S.unlockMore(15)), findsOneWidget);
      expect(find.text(S.gameStart), findsNothing);
    });

    testWidgets('an unlocked game opens when it is tapped', (tester) async {
      await Progress.instance.setOwnsFull(true);
      // 40 bonus stars is the cap, so a little subject work unlocks Beat Echo
      // at 45 without letting bonus stars carry the whole park.
      await Progress.instance.addBonusStars(40);
      await Progress.instance.addStars('maths', 5);
      await pumpScreen(tester, const GamesHubScreen());

      await tester.tap(find.text(S.beatEcho));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(S.beatEcho), findsWidgets);
      expect(find.text(S.gameStart), findsOneWidget);
    });

    testWidgets('the home screen opens the park', (tester) async {
      await pumpScreen(tester, const HomeScreen());
      await tester.pump(const Duration(milliseconds: 300));

      final button = find.text(S.playPark);
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(S.memoryPairs), findsOneWidget);
      expect(find.text(S.fruitGameTitle), findsOneWidget);
    });
  });
}
