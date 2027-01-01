import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/games/beat_echo_screen.dart';
import 'package:body_buddies/games/bubble_count_screen.dart';
import 'package:body_buddies/games/flag_match_screen.dart';
import 'package:body_buddies/games/listen_and_find_screen.dart';
import 'package:body_buddies/games/market_screen.dart';
import 'package:body_buddies/games/memory_pairs_screen.dart';
import 'package:body_buddies/games/odd_one_out_screen.dart';
import 'package:body_buddies/games/pattern_parade_screen.dart';
import 'package:body_buddies/games/rhyme_time_screen.dart';
import 'package:body_buddies/games/sorting_baskets_screen.dart';
import 'package:body_buddies/screens/custom_questions_screen.dart';
import 'package:body_buddies/screens/fruit_game_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/maths_hub_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';
import 'package:body_buddies/screens/session_screen.dart';
import 'package:body_buddies/screens/table_learn_screen.dart';
import 'package:body_buddies/screens/tables_screen.dart';
import 'package:body_buddies/screens/teach_guide_screen.dart';
import 'package:body_buddies/screens/world_screen.dart';

/// Checks that the screens fit phones, tablets and large text without
/// overflowing (the yellow and black stripes).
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

  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const HomeScreen(),
        ),
      ),
    );
    // The buddies bounce forever, so pump a little instead of settling.
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('home screen fits a phone', (tester) async {
    await pumpHome(tester, const Size(411, 891));
    expect(tester.takeException(), isNull);
    expect(find.text('Maths'), findsOneWidget);
    expect(find.text('Little'), findsOneWidget);
  });

  testWidgets('home screen fits a tablet with large text', (tester) async {
    await pumpHome(tester, const Size(1024, 1366), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(find.text('General Knowledge'), findsOneWidget);
  });

  // The three level cards are wider than their words, so their content has to
  // be centred. It used to sit against the left edge, about 10 dp off the
  // middle, which made the age tabs look misaligned on a phone.
  for (final size in const [Size(360, 804), Size(411, 891), Size(1024, 1366)]) {
    testWidgets('level cards centre their words at ${size.width} dp', (
      tester,
    ) async {
      await pumpHome(tester, size);
      expect(tester.takeException(), isNull);

      // The picker is 32 dp narrower than the screen, and below 430 dp each
      // card stacks the emoji above the words; above it the emoji sits beside
      // them, so the pair is centred as one group.
      final stacked = size.width - 32 < 430;

      for (final level in Level.values) {
        final emoji = find.text(level.emoji);
        final name = find.text(level.label);
        final ages = find.text('Ages ${level.ages}');
        expect(emoji, findsOneWidget);
        expect(name, findsOneWidget);
        expect(ages, findsOneWidget);

        final card = find
            .ancestor(of: name, matching: find.byType(AnimatedContainer))
            .first;
        final cardMiddle = tester.getCenter(card).dx;

        if (stacked) {
          for (final finder in [emoji, name, ages]) {
            expect(
              tester.getCenter(finder).dx,
              closeTo(cardMiddle, 1.5),
              reason:
                  '${level.label} should sit in the middle of its card at '
                  '${size.width} dp',
            );
          }
        } else {
          final left = tester.getTopLeft(emoji).dx;
          final right = tester.getTopRight(ages).dx;
          expect(
            (left + right) / 2,
            closeTo(cardMiddle, 1.5),
            reason:
                '${level.label} and its emoji should be centred as a group at '
                '${size.width} dp',
          );
        }
      }
    });
  }

  testWidgets('home screen fits a small phone with large text', (tester) async {
    await pumpHome(tester, const Size(320, 568), textScale: 1.2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the home cards scroll with the subjects', (tester) async {
    await pumpHome(tester, const Size(411, 891));
    expect(tester.takeException(), isNull);

    // The whole page is one list, so the Challenge and goal cards are no
    // longer frozen above a separately scrolling subject grid.
    final list = find.byType(ListView);
    expect(list, findsOneWidget);

    final before = tester.getTopLeft(find.text('Challenge')).dy;
    await tester.drag(list, const Offset(0, -220));
    await tester.pump(const Duration(milliseconds: 200));
    final after = tester.getTopLeft(find.text('Challenge')).dy;
    expect(
      after,
      lessThan(before),
      reason: 'the Challenge card should move up with the page',
    );

    // The last subject tile can be reached by scrolling the same page.
    await tester.dragUntilVisible(
      find.text('Poems & Stories'),
      list,
      const Offset(0, -260),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Poems & Stories'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('parent dashboard fits a phone', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text('Grown-ups'), findsOneWidget);
    expect(find.text("Today's play time"), findsOneWidget);
    expect(find.text('Daily time limit'), findsOneWidget);

    // Scroll through the whole dashboard so every card is built and checked.
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('parent dashboard fits a tablet with large text', (tester) async {
    tester.view.physicalSize = const Size(1024, 1366);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(1024, 1366),
            textScaler: TextScaler.linear(1.3),
          ),
          child: const ParentScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    // The dashboard is long, so scroll to the practice section before
    // checking that it was built.
    await tester.dragUntilVisible(
      find.text('Needs practice'),
      find.byType(ListView),
      const Offset(0, -300),
    );
    expect(find.text('Needs practice'), findsOneWidget);
  });

  testWidgets('settings tab fits a small phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.3),
          ),
          child: const ParentScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    // The Settings tab is the second of the two tabs.
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 8; i++) {
      // Drag from near the top of the list: its centre can sit under the tab
      // bar on a short screen, which makes the test framework warn.
      await tester.dragFrom(
        tester.getTopLeft(find.byType(ListView)) + const Offset(24, 48),
        const Offset(0, -300),
      );
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }
  });

  group("the grown-up's own questions", () {
    /// Saves one question first, so the list has a card to lay out.
    Future<void> seedQuestion() async {
      SharedPreferences.setMockInitialValues({
        'home_buddy': 'Milo',
        'custom_questions': jsonEncode([
          {
            'id': 'cq_1',
            'subject': 'english',
            'level': 'middle',
            'prompt': 'Which word is a naming word?',
            'options': ['run', 'table', 'quickly', 'blue'],
            'answer': 1,
            'hint': 'A thing you can touch.',
          },
        ]),
      });
      await Progress.instance.load();
    }

    Future<void> pumpQuestions(
      WidgetTester tester,
      Size size, {
      double textScale = 1.0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: const CustomQuestionsScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('the list and form fit a small phone with large text', (
      tester,
    ) async {
      await seedQuestion();
      await pumpQuestions(tester, const Size(320, 568), textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text('Which word is a naming word?'), findsOneWidget);
      expect(find.text('1 saved'), findsOneWidget);

      await tester.ensureVisible(find.text('Edit question'));
      await tester.pump();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Edit question'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);

      // Walk the whole form: the answer fields, the hint and Save must all
      // fit on the shortest screen with the biggest text. The drag starts in
      // the list's left padding, because a drag that starts on a text field
      // scrolls the field instead of the page.
      for (
        var i = 0;
        i < 8 && find.text('Save question').evaluate().isEmpty;
        i++
      ) {
        await tester.dragFrom(
          tester.getTopLeft(find.byType(ListView).first) + const Offset(8, 20),
          const Offset(0, -240),
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Save question'), findsOneWidget);
    });

    testWidgets('the list and form fit a tablet with large text', (
      tester,
    ) async {
      await seedQuestion();
      await pumpQuestions(tester, const Size(1024, 1366), textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text('Which word is a naming word?'), findsOneWidget);

      await tester.ensureVisible(find.text('Edit question'));
      await tester.pump();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Edit question'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.text('Right answer'), findsOneWidget);
      for (
        var i = 0;
        i < 8 && find.text('Save question').evaluate().isEmpty;
        i++
      ) {
        await tester.dragFrom(
          tester.getTopLeft(find.byType(ListView).first) + const Offset(8, 20),
          const Offset(0, -240),
        );
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Save question'), findsOneWidget);
    });
  });

  /// A question with a topic and a line of working, so the extra parts that
  /// Middle and Big show can be checked without depending on random content.
  const styleQuestion = Question(
    prompt: '3 + 4 = ?',
    options: [Option('5'), Option('7'), Option('9'), Option('11')],
    answer: 1,
    topic: 'Adding numbers',
    explanation: '3 + 4 = 7',
  );

  /// How many of [styleQuestion]'s answer cards are on screen.
  int shownAnswerCards(WidgetTester tester) {
    const labels = {'5', '7', '9', '11'};
    var count = 0;
    for (final text in tester.widgetList<Text>(find.byType(Text))) {
      if (labels.contains(text.data)) count++;
    }
    return count;
  }

  Future<void> pumpSession(
    WidgetTester tester,
    Size size, {
    double textScale = 1.0,
    Level level = Level.little,
    List<Question>? questions,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final subject = allSubjects.firstWhere((s) => s.id == 'coding');
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: SessionScreen(
            subject: subject,
            level: level,
            questions: questions,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('session screen fits a phone', (tester) async {
    await pumpSession(tester, const Size(411, 891), level: Level.middle);
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Question 1 of 7'), findsOneWidget);
  });

  testWidgets('session screen fits a tablet with large text', (tester) async {
    await pumpSession(
      tester,
      const Size(1024, 1366),
      textScale: 1.3,
      level: Level.middle,
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Question 1 of 7'), findsOneWidget);
  });

  testWidgets('session screen fits a small phone with large text', (
    tester,
  ) async {
    await pumpSession(tester, const Size(320, 568), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Little counts in lights and shows three answer cards', (
    tester,
  ) async {
    await pumpSession(
      tester,
      const Size(320, 568),
      textScale: 1.3,
      questions: const [styleQuestion],
    );

    expect(tester.takeException(), isNull);
    // No "Question 1 of 1" to read: the lights do the counting.
    expect(find.textContaining('Question'), findsNothing);
    // Three cards, and the correct answer is one of them.
    expect(shownAnswerCards(tester), 3);
    expect(find.text('7'), findsOneWidget);
    // Little does not see the working line.
    expect(find.text('3 + 4 = 7'), findsNothing);
  });

  testWidgets('Middle shows four cards and the question number', (
    tester,
  ) async {
    await pumpSession(
      tester,
      const Size(320, 568),
      textScale: 1.3,
      level: Level.middle,
      questions: const [styleQuestion],
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Question 1 of 1'), findsOneWidget);
    expect(shownAnswerCards(tester), 4);
    // The topic and the working line stay for Big.
    expect(find.text('Adding numbers'), findsNothing);
    expect(find.text('3 + 4 = 7'), findsNothing);
  });

  testWidgets('Big adds the topic and shows the working after two misses', (
    tester,
  ) async {
    await pumpSession(
      tester,
      const Size(411, 891),
      textScale: 1.3,
      level: Level.big,
      questions: const [styleQuestion],
    );

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Question 1 of 1'), findsOneWidget);
    expect(find.text('Adding numbers'), findsOneWidget);
    expect(shownAnswerCards(tester), 4);
    // The answer is never given away before a fair try.
    expect(find.text('3 + 4 = 7'), findsNothing);

    // Two gentle misses reveal the correct card and the working.
    await tester.tap(find.text('5'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('3 + 4 = 7'), findsNothing);

    await tester.tap(find.text('5'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);
    expect(find.text('3 + 4 = 7'), findsOneWidget);
  });

  testWidgets('the lesson fits every level on the smallest phone', (
    tester,
  ) async {
    for (final level in Level.values) {
      await pumpSession(
        tester,
        const Size(320, 568),
        textScale: 1.3,
        level: level,
        questions: const [styleQuestion],
      );
      expect(tester.takeException(), isNull, reason: '${level.name} lesson');
      expect(find.text('3 + 4 = ?'), findsOneWidget, reason: level.name);
    }
  });

  const teachQuestion = Question(
    prompt: 'Which one is the sun?',
    options: [Option('☀️ Sun'), Option('🌙 Moon')],
    answer: 0,
  );

  Future<void> pumpTeach(
    WidgetTester tester,
    Size size, {
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const TeachGuideScreen(questions: [teachQuestion]),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Teach Milo fits a phone', (tester) async {
    await pumpTeach(tester, const Size(411, 891));
    expect(tester.takeException(), isNull);
    expect(find.text('Teach Milo'), findsOneWidget);
  });

  testWidgets('Teach Milo fits a small phone with large text', (tester) async {
    await pumpTeach(tester, const Size(320, 568), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Teach Milo fits a tablet with large text', (tester) async {
    await pumpTeach(tester, const Size(1024, 1366), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpFruitGame(
    WidgetTester tester,
    Size size, {
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const FruitGameScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the fruit game fits a small phone with large text', (
    tester,
  ) async {
    await pumpFruitGame(tester, const Size(320, 568), textScale: 1.3);
    expect(tester.takeException(), isNull);

    // Start the game so the three HUD counters are built and checked.
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the fruit game fits a tablet with large text', (tester) async {
    await pumpFruitGame(tester, const Size(1024, 1366), textScale: 1.3);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets("Milo's World fits a small phone with large text", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            textScaler: TextScaler.linear(1.3),
          ),
          child: const WorldScreen(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.takeException(), isNull);

    // Scroll through the islands, outfits and stickers on the small screen.
    for (var i = 0; i < 10; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -320));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }
  });

  // -------------------------------------------------------------------------
  // Play Park, the mini games and the Challenge summary
  // -------------------------------------------------------------------------

  Future<void> pumpSized(
    WidgetTester tester,
    Widget screen,
    Size size, {
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: screen,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> startGame(WidgetTester tester) async {
    final start = find.text('Start');
    if (start.evaluate().isEmpty) return;
    await tester.tap(start);
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('the Play Park fits a phone', (tester) async {
    await pumpSized(tester, const GamesHubScreen(), const Size(411, 891));
    expect(tester.takeException(), isNull);
    expect(find.text('Play Park'), findsOneWidget);
  });

  testWidgets('the Play Park fits a small phone with large text', (
    tester,
  ) async {
    await pumpSized(
      tester,
      const GamesHubScreen(),
      const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Play Park fits a tablet with large text', (tester) async {
    await pumpSized(
      tester,
      const GamesHubScreen(),
      const Size(1024, 1366),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });

  final games = <String, Widget Function()>{
    'Memory Pairs': MemoryPairsScreen.new,
    'Pattern Parade': PatternParadeScreen.new,
    'Odd One Out': OddOneOutScreen.new,
    'Listen & Find': ListenAndFindScreen.new,
    'Bubble Count': BubbleCountScreen.new,
    'Beat Echo': BeatEchoScreen.new,
    'Milo\'s Market': MarketScreen.new,
    'Flag Match': FlagMatchScreen.new,
    'Sorting Baskets': SortingBasketsScreen.new,
    'Rhyme Time': RhymeTimeScreen.new,
  };

  for (final game in games.entries) {
    testWidgets('${game.key} fits a small phone with large text', (
      tester,
    ) async {
      await pumpSized(
        tester,
        game.value(),
        const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull, reason: game.key);

      await startGame(tester);
      expect(tester.takeException(), isNull, reason: game.key);
    });

    testWidgets('${game.key} fits a tablet with large text', (tester) async {
      await pumpSized(
        tester,
        game.value(),
        const Size(1024, 1366),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull, reason: game.key);

      await startGame(tester);
      expect(tester.takeException(), isNull, reason: game.key);
    });
  }

  List<Question> sevenQuestions(Level level) => [
    for (var i = 1; i <= 7; i++)
      Question(
        prompt: 'Question $i',
        options: const [Option('right'), Option('wrong')],
        answer: 0,
      ),
  ];

  final challengeSubject = Subject(
    id: 'challenge',
    name: 'Challenge',
    emoji: '🏆',
    color: const Color(0xFFF9A825),
    character: BuddyCharacter.milo,
    bonusOnly: true,
    build: sevenQuestions,
  );

  testWidgets('the Challenge summary fits a small phone with large text', (
    tester,
  ) async {
    await pumpSized(
      tester,
      SessionScreen(subject: challengeSubject, level: Level.big),
      const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 7; i++) {
      final right = find.text('right');
      await tester.ensureVisible(right);
      await tester.tap(right);
      await tester.pump(const Duration(milliseconds: 200));

      final next = find.byTooltip('Next question');
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    }

    expect(find.textContaining('Champion'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // -------------------------------------------------------------------------
  // The Maths hub and the times tables
  // -------------------------------------------------------------------------

  testWidgets('the Maths hub fits a small phone with large text', (
    tester,
  ) async {
    await pumpSized(
      tester,
      const MathsHubScreen(level: Level.middle),
      const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Practice sums'), findsOneWidget);
    expect(find.text('Times tables'), findsOneWidget);
  });

  testWidgets('the times-table grid fits a small phone with large text', (
    tester,
  ) async {
    // Big has the longest grid (30 tables), so it is the hardest fit.
    await pumpSized(
      tester,
      const TablesScreen(level: Level.big),
      const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView), const Offset(0, -280));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a times table fits a small phone with large text', (
    tester,
  ) async {
    await pumpSized(
      tester,
      const TableLearnScreen(table: 12, level: Level.middle),
      const Size(320, 568),
      textScale: 1.3,
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('12 times table'), findsOneWidget);
    expect(find.text('Quiz me'), findsOneWidget);
  });
}
