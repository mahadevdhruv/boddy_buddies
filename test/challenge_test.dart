import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/stickers.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/session_screen.dart';
import 'package:body_buddies/screens/world_screen.dart';

/// Seven easy questions used to drive a Challenge round without relying on the
/// random mix of real questions.
const Subject testChallenge = Subject(
  id: 'challenge',
  name: 'Test challenge',
  emoji: '🏆',
  color: Color(0xFFF9A825),
  character: BuddyCharacter.milo,
  bonusOnly: true,
  build: _sevenQuestions,
);

List<Question> _sevenQuestions(Level level) => [
  for (var i = 1; i <= 7; i++)
    Question(
      prompt: 'Question $i',
      options: [Option('right $i'), Option('wrong $i')],
      answer: 0,
    ),
];

/// Checks the Challenge round (unlocks at 60 stars), the two new islands and
/// the second sticker book page.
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
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('the Challenge questions', () {
    test('mix seven subjects at the hardest level', () {
      // Every prompt the app knows about, and which levels it belongs to.
      final levelsFor = <String, Set<Level>>{};
      for (final subject in allSubjects) {
        for (final level in Level.values) {
          for (final question in subject.build(level)) {
            levelsFor.putIfAbsent(question.prompt, () => <Level>{}).add(level);
          }
        }
      }

      for (var run = 0; run < 5; run++) {
        final questions = challengeSession(Level.little);
        expect(questions.length, 7);

        // Maths adds a few random sums that are not in a fixed list, so at
        // most one question may be unknown here.
        final known = questions
            .where((q) => levelsFor.containsKey(q.prompt))
            .toList();
        expect(known.length, greaterThanOrEqualTo(6));
        for (final question in known) {
          expect(
            levelsFor[question.prompt],
            contains(Level.big),
            reason: question.prompt,
          );
        }
      }
    });

    test('is not one of the eight home-screen subjects', () {
      expect(allSubjects.any((s) => s.id == challengeSubject.id), isFalse);
      expect(challengeSubject.bonusOnly, isTrue);
      expect(challengeStars, 60);
    });
  });

  group('a Challenge round', () {
    testWidgets('gives bonus stars and never changes a subject score', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const SessionScreen(subject: testChallenge, level: Level.big),
      );

      for (var i = 0; i < 7; i++) {
        expect(find.text('Question ${i + 1} of 7'), findsOneWidget);
        await tester.tap(find.textContaining('right'));
        await tester.pump(const Duration(milliseconds: 250));
        await tester.tap(find.byTooltip(S.nextTooltip));
        await tester.pump(const Duration(milliseconds: 250));
      }

      // Seven right answers plus the streaks of 3 and 6.
      expect(Progress.instance.bonusStars, 9);
      expect(Progress.instance.starsFor(testChallenge.id), 0);
      expect(find.text('⭐ 7 / 7'), findsOneWidget);
      expect(find.text('🏆 ${S.champion}'), findsOneWidget);
      expect(find.text(S.championBody), findsOneWidget);
    });
  });

  group('the home screen Challenge card', () {
    testWidgets('stays locked until 60 stars', (tester) async {
      await pumpScreen(tester, const HomeScreen());
      expect(find.text(S.challenge), findsOneWidget);

      await tester.tap(find.text(S.challenge));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.unlockMore(60)), findsWidgets);
      expect(find.text('Question 1 of 7'), findsNothing);
    });

    testWidgets('opens a mixed session at 60 stars', (tester) async {
      // Each subject adds at most 30 unlock stars, so two full subjects reach
      // the Challenge without any bonus stars.
      await Progress.instance.addStars('maths', 30);
      await Progress.instance.addStars('english', 30);
      await pumpScreen(tester, const HomeScreen());

      expect(find.text(S.challengeBody), findsOneWidget);
      await tester.tap(find.text(S.challenge));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Question 1 of 7'), findsOneWidget);
      expect(find.textContaining('🏆'), findsWidgets);
    });
  });

  group("Milo's World gets deeper", () {
    test('has the new islands after Explorer Isle', () {
      expect(allIslands.map((island) => island.id), [
        'mathsMeadow',
        'storyBay',
        'weatherPeak',
        'puzzleCove',
        'knowledgeGrove',
        'robotRidge',
        'musicShore',
        'explorerIsle',
        'greenGrove',
        'spaceStation',
        'celebrationCove',
        'treasureIsle',
        'timeCliffs',
        'circuitCity',
      ]);
      final space = allIslands.firstWhere((i) => i.id == 'spaceStation');
      final treasure = allIslands.firstWhere((i) => i.id == 'treasureIsle');
      expect(space.requiredStars, 90);
      expect(treasure.requiredStars, 110);
      expect(space.subject, isNotNull);
      expect(treasure.subject, isNotNull);
      expect(S.islandName(space), 'Space Station');
      expect(S.islandName(treasure), 'Treasure Isle');
    });

    test('the four new subjects each have an island', () {
      for (final subjectId in [
        'environment',
        'culture',
        'history',
        'computers',
      ]) {
        final islands = allIslands.where((i) => i.subjectId == subjectId);
        expect(islands, isNotEmpty, reason: subjectId);
      }
      final stars = allIslands.map((i) => i.requiredStars).toList();
      expect(stars, orderedEquals(List.of(stars)..sort()));
      expect(stars.toSet().length, stars.length, reason: 'no repeated gate');
    });

    test('has ten new stickers for a second page and ten for a third', () {
      expect(
        allStickers.length,
        stickersPerPage + stickersOnPageTwo + stickersOnPageThree,
      );
      expect(
        allStickers.skip(stickersPerPage).take(stickersOnPageTwo).length,
        stickersOnPageTwo,
      );
      expect(
        allStickers.skip(stickersPerPage + stickersOnPageTwo).length,
        stickersOnPageThree,
      );
    });

    testWidgets('opens sticker book pages 2 and 3 once each page is full', (
      tester,
    ) async {
      // A tall view builds the whole list, including every sticker page. The
      // ListView is lazy, so the view has to be taller than the islands and
      // outfits above the sticker book.
      const tall = Size(411, 12000);

      await pumpScreen(tester, const WorldScreen(), size: tall);
      expect(find.text(S.pageTwoHint), findsOneWidget);
      expect(find.text(S.stickerBookPage2), findsNothing);
      expect(find.text(S.stickerBookPage3), findsNothing);

      // Page 1 fills at 16 stickers. Each subject adds at most 30 unlock
      // stars, so two strong subjects and one small one reach it.
      await Progress.instance.addStars('maths', 30);
      await Progress.instance.addStars('english', 30);
      await Progress.instance.addStars('science', 20);
      await pumpScreen(tester, const WorldScreen(), size: tall);

      expect(find.text(S.stickerBookPage2), findsOneWidget);
      expect(find.text(S.pageTwoHint), findsNothing);
      expect(find.text(S.stickerBookPage3), findsNothing);
      expect(find.text(S.pageThreeHint), findsOneWidget);
      expect(
        find.text(S.stickersEarned(stickersPerPage, allStickers.length)),
        findsOneWidget,
      );
      expect(
        find.text(
          S.islandName(allIslands.firstWhere((i) => i.id == 'spaceStation')),
        ),
        findsOneWidget,
      );

      // Page 2 fills at 26 stickers, which is 130 unlock stars.
      await Progress.instance.addStars('gk', 30);
      await Progress.instance.addStars('reasoning', 20);
      await pumpScreen(tester, const WorldScreen(), size: tall);

      expect(find.text(S.stickerBookPage3), findsOneWidget);
      expect(find.text(S.pageThreeHint), findsNothing);
      expect(
        find.text(
          S.stickersEarned(
            stickersPerPage + stickersOnPageTwo,
            allStickers.length,
          ),
        ),
        findsOneWidget,
      );
    });
  });
}
