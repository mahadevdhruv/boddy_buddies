import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/stickers.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/data/worksheet.dart';
import 'package:body_buddies/screens/fruit_game_screen.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';
import 'package:body_buddies/screens/session_screen.dart';
import 'package:body_buddies/screens/teach_guide_screen.dart';
import 'package:body_buddies/screens/world_screen.dart';
import 'package:body_buddies/widgets/milo.dart';

/// Checks the features added after the first version: Gujarati interface text,
/// stickers and islands, printable worksheets and saved settings.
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

  group('Gujarati interface text', () {
    test('every string has a Gujarati version', () {
      const english = Strings(AppLanguage.english);
      const gujarati = Strings(AppLanguage.gujarati);

      expect(gujarati.appTitle, isNot(english.appTitle));
      expect(gujarati.greeting, isNot(english.greeting));
      expect(gujarati.brilliant, isNot(english.brilliant));
      expect(gujarati.tryAgain, isNot(english.tryAgain));
      expect(gujarati.greenAnswer, isNot(english.greenAnswer));
      expect(gujarati.parentTitle, isNot(english.parentTitle));
      expect(gujarati.worldTitle, isNot(english.worldTitle));
      expect(gujarati.worksheets, isNot(english.worksheets));
      expect(gujarati.reminders, isNot(english.reminders));
      expect(gujarati.levelLabel(Level.little), 'નાનું');
    });

    test('subject names are translated', () {
      const gujarati = Strings(AppLanguage.gujarati);
      for (final subject in allSubjects) {
        expect(gujarati.subjectName(subject).trim(), isNotEmpty);
      }
      expect(gujarati.subjectName(allSubjects.first), 'ગણિત');
    });

    test('buddy names are translated', () {
      const gujarati = Strings(AppLanguage.gujarati);
      for (final buddy in BuddyCharacter.values) {
        expect(gujarati.buddyName(buddy).trim(), isNotEmpty);
        expect(gujarati.buddyAnimal(buddy).trim(), isNotEmpty);
      }
    });
  });

  group('stickers and islands', () {
    test('a sticker is earned every five stars', () async {
      expect(Progress.instance.stickerCount, 0);
      await Progress.instance.addStars('maths', 4);
      expect(Progress.instance.stickerCount, 0);
      await Progress.instance.addStars('english', 6);
      expect(Progress.instance.stickerCount, 2);
    });

    test('islands open in star order', () {
      expect(allIslands.first.requiredStars, 0);
      for (var i = 1; i < allIslands.length; i++) {
        expect(
          allIslands[i].requiredStars,
          greaterThan(allIslands[i - 1].requiredStars),
        );
      }
    });

    test('the next locked island is the cheapest one not yet open', () {
      expect(nextLockedIsland(0)!.requiredStars, 10);
      expect(nextLockedIsland(9)!.requiredStars, 10);
      expect(nextLockedIsland(10)!.requiredStars, 20);
      expect(nextLockedIsland(1000), isNull);
    });

    test('every island points at a real subject', () {
      for (final island in allIslands) {
        expect(island.subject, isNotNull, reason: island.subjectId);
      }
    });
  });

  group('settings are saved on the device', () {
    test('language and guide are remembered', () async {
      await Progress.instance.setLanguage(AppLanguage.gujarati);
      expect(Progress.instance.language, AppLanguage.gujarati);
      expect(S.appTitle, contains('મિલો'));

      await Progress.instance.setHomeBuddy(BuddyCharacter.zuri);
      expect(Progress.instance.homeBuddy, BuddyCharacter.zuri);
      expect(Progress.instance.hasChosenBuddy, isTrue);
    });

    test('the reminder time is remembered', () async {
      expect(Progress.instance.remindersOn, isFalse);
      expect(Progress.instance.reminderHour, 18);

      await Progress.instance.setReminder(on: true, hour: 8, minute: 30);
      expect(Progress.instance.remindersOn, isTrue);
      expect(Progress.instance.reminderHour, 8);
      expect(Progress.instance.reminderMinute, 30);

      await Progress.instance.setReminder(on: false);
      expect(Progress.instance.remindersOn, isFalse);
      expect(Progress.instance.reminderHour, 8);
    });
  });

  group('printable worksheets', () {
    test('a PDF is made for every printable subject and level', () async {
      for (final subject in worksheetSubjects) {
        for (final level in Level.values) {
          final bytes = await WorksheetBuilder.build(subject, level);
          expect(
            bytes.length,
            greaterThan(1000),
            reason: '${subject.name} ${level.label} worksheet is empty',
          );
          // Every PDF starts with "%PDF".
          expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        }
      }
    });

    test('worksheets skip body-outline, picture and emoji questions', () {
      for (final subject in worksheetSubjects) {
        for (final level in Level.values) {
          final paper = subject
              .build(level)
              .where(WorksheetBuilder.isPaperFriendly);
          expect(
            paper.length,
            greaterThanOrEqualTo(7),
            reason: '${subject.name} ${level.label} needs paper questions',
          );
        }
      }
    });

    test('picture-only answers are never offered as a worksheet', () {
      final pictures = allSubjects.firstWhere((s) => s.id == 'pictures');
      expect(pictures.paperWorksheets, isFalse);
      expect(worksheetSubjects, isNot(contains(pictures)));
      for (final level in Level.values) {
        for (final question in pictures.build(level)) {
          expect(question.picturesOnly, isTrue);
          expect(WorksheetBuilder.isPaperFriendly(question), isFalse);
        }
      }
    });
  });

  group("Milo's World", () {
    testWidgets('the map and sticker book fit a phone', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: WorldScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.text("Milo's World"), findsOneWidget);

      // Scroll to the bottom so the sticker grid is built and checked.
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Sticker book'), findsOneWidget);
    });

    testWidgets('the map fits a tablet with large text', (tester) async {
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
            child: const WorldScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.text('Collect 10 more stars to unlock'), findsWidgets);
    });

    testWidgets('tapping anywhere on an outfit card wears it', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      // Two subjects at the cap plus the bonus cap reach 100 unlock stars,
      // which is enough for the smart glasses (80).
      await Progress.instance.addStars('maths', 30);
      await Progress.instance.addStars('english', 30);
      await Progress.instance.addBonusStars(40);

      await tester.pumpWidget(const MaterialApp(home: WorldScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      final glasses = find.text('Smart glasses');
      await tester.scrollUntilVisible(
        glasses,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump(const Duration(milliseconds: 400));
      // Bring the card clear of the fixed header before tapping it.
      await tester.drag(find.byType(ListView), const Offset(0, 260));
      await tester.pump(const Duration(milliseconds: 400));
      final card = find
          .ancestor(of: glasses, matching: find.byType(GestureDetector))
          .first;
      await tester.tap(card);
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.miloOutfit, MiloOutfit.glasses);
      expect(find.text(S.outfitWearing), findsWidgets);
    });
  });

  group('TalkBack labels', () {
    testWidgets('each level button and subject tile is one spoken stop', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      // Every level says its name and age range once.
      for (final level in Level.values) {
        expect(
          find.bySemanticsLabel(
            RegExp('${level.label}, Ages ${level.ages.replaceAll(' ', r'\s')}'),
          ),
          findsOneWidget,
        );
      }

      // Each subject tile says its name and its stars once, and can be tapped
      // straight from TalkBack.
      final maths = find.bySemanticsLabel(RegExp('^Maths, 0 stars'));
      expect(maths, findsOneWidget);
      final node = tester.getSemantics(maths);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('answer cards have a spoken label and a tap action', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final subject = allSubjects.firstWhere((s) => s.id == 'maths');
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(subject: subject, level: Level.little),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // The prompt card can be tapped to hear the question again.
      final prompt = find.bySemanticsLabel(RegExp('Tap to hear'));
      expect(prompt, findsWidgets);
      expect(
        tester
            .getSemantics(prompt.first)
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isTrue,
      );
      handle.dispose();
    });
  });

  group('Teach the guide', () {
    const question = Question(
      prompt: 'Which one is the sun?',
      options: [Option('☀️ Sun'), Option('🌙 Moon')],
      answer: 0,
    );

    testWidgets('the child can correct the guide and earn a bonus star', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: TeachGuideScreen(questions: [question])),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Teach Milo'), findsOneWidget);
      expect(find.text('Which one is the sun?'), findsOneWidget);
      expect(find.textContaining('Milo says'), findsWidgets);

      await tester.tap(find.text('☀️ Sun'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.bonusStars, 1);
      expect(Progress.instance.taughtGuide, 1);
      expect(find.textContaining('You taught Milo!'), findsOneWidget);
    });

    testWidgets('the screen follows the guide the child picked', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'home_buddy': 'Lulu'});
      await Progress.instance.load();
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: TeachGuideScreen(questions: [question])),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Teach Lulu'), findsOneWidget);
      expect(find.textContaining('Lulu says'), findsWidgets);
      expect(find.textContaining('Milo'), findsNothing);

      await tester.tap(find.text('☀️ Sun'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('You taught Lulu!'), findsOneWidget);
      expect(find.textContaining('Milo'), findsNothing);
    });

    testWidgets('a wrong answer is gentle, then the answer is shown', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: TeachGuideScreen(questions: [question])),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Milo's own wrong guess is never punished with a red cross.
      await tester.tap(find.text('🌙 Moon'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining("Milo's answer"), findsOneWidget);

      // A second miss shows the answer in green.
      await tester.tap(find.text('🌙 Moon'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.textContaining('the green one is the answer'),
        findsOneWidget,
      );

      await tester.tap(find.text('☀️ Sun'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(Progress.instance.bonusStars, 1);
    });

    testWidgets('five rounds end with a summary and five bonus stars', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(
          home: TeachGuideScreen(
            questions: [question, question, question, question, question],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      for (var round = 0; round < 5; round++) {
        await tester.tap(find.text('☀️ Sun'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byIcon(Icons.arrow_forward_rounded));
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(Progress.instance.bonusStars, 5);
      expect(Progress.instance.taughtGuide, 5);
      expect(find.textContaining('You taught Milo 5 things!'), findsOneWidget);
    });
  });

  group('Catch the fruit', () {
    testWidgets('the game runs and a finished game is saved', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: FruitGameScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Catch the fruit'), findsWidgets);
      await tester.tap(find.text('Start'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('0 caught'), findsOneWidget);

      // The game lasts 20 seconds and each frame moves at most 50 ms.
      for (var i = 0; i < 420; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pump(const Duration(milliseconds: 100));

      expect(Progress.instance.gamesPlayed, 1);
      expect(find.textContaining('You caught 0 fruit'), findsOneWidget);
    });
  });

  group("Milo's outfits", () {
    testWidgets('outfits unlock with stars and can be worn', (tester) async {
      await Progress.instance.addStars('maths', 15);
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: WorldScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.dragUntilVisible(
        find.text('Wear'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.ensureVisible(find.text('Wear'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Wear'), findsOneWidget);

      await tester.tap(find.text('Wear'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.miloOutfit, MiloOutfit.cap);
      expect(find.text('Wearing'), findsOneWidget);
    });
  });

  group('the guide', () {
    testWidgets('every face draws without an error', (tester) async {
      for (final mood in BuddyMood.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(child: Buddy(mood: mood)),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull, reason: mood.name);
      }
    });

    testWidgets('calm animations stop the bounce', (tester) async {
      await Progress.instance.setReduceMotion(true);
      addTearDown(() => Progress.instance.setReduceMotion(false));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Buddy())),
        ),
      );
      // A repeating animation would make this time out.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the bounce runs when calm animations are off', (tester) async {
      await Progress.instance.setReduceMotion(false);
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: Buddy())),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.binding.hasScheduledFrame, isTrue);

      // Stop the repeat so the test can finish cleanly.
      await Progress.instance.setReduceMotion(true);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('grown-ups play stats', () {
    testWidgets('streaks, teaching and games are shown', (tester) async {
      await Progress.instance.recordStreak(4);
      await Progress.instance.addTaughtGuide(3);
      await Progress.instance.recordGame();
      await Progress.instance.addBonusStars(2);

      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.scrollUntilVisible(
        find.text('4 in a row'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Play and rewards'), findsOneWidget);
      expect(find.text('4 in a row'), findsOneWidget);
      expect(find.text('3 taught to Milo'), findsOneWidget);
      expect(find.text('1 game'), findsOneWidget);
      expect(find.text('2 bonus stars'), findsOneWidget);
    });
  });
}
