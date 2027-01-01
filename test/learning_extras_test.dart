import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/review.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/data/worksheet.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';
import 'package:body_buddies/screens/table_learn_screen.dart';
import 'package:body_buddies/screens/tables_screen.dart';

/// Checks the four follow-on features:
///   1. times tables remember a finished quiz and its best score,
///   2. Review with Milo is built from weak topics and gives bonus stars only,
///   3. the daily goal counts finished sessions and is saved,
///   4. calm mode quiets sound, buzzes, motion and the voice.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  // ---------------------------------------------------------------------------
  // 1. Times table completion
  // ---------------------------------------------------------------------------

  group('times table completion', () {
    test('a finished table is remembered with its best score', () async {
      expect(Progress.instance.isTableDone(4), isFalse);
      expect(Progress.instance.bestTableStars(4), 0);

      final first = await Progress.instance.recordTableResult(4, 5);
      expect(first, isTrue);
      expect(Progress.instance.isTableDone(4), isTrue);
      expect(Progress.instance.bestTableStars(4), 5);

      // A worse try does not lower the best score, and is not "first" again.
      final again = await Progress.instance.recordTableResult(4, 3);
      expect(again, isFalse);
      expect(Progress.instance.bestTableStars(4), 5);

      final better = await Progress.instance.recordTableResult(4, 7);
      expect(better, isFalse);
      expect(Progress.instance.bestTableStars(4), 7);
    });

    test('the learned count only counts the tables asked about', () async {
      await Progress.instance.recordTableResult(1, 7);
      await Progress.instance.recordTableResult(3, 4);

      expect(Progress.instance.tablesDoneCount([1, 2, 3, 4]), 2);
      expect(Progress.instance.tablesDoneCount([2, 4]), 0);
    });

    test('clearing learning history forgets the table progress', () async {
      await Progress.instance.recordTableResult(6, 6);
      await Progress.instance.resetStats();

      expect(Progress.instance.isTableDone(6), isFalse);
      expect(Progress.instance.bestTableStars(6), 0);
    });

    test('a backup owns the table keys', () {
      expect(Progress.ownsKey('table_done_7'), isTrue);
      expect(Progress.ownsKey('table_best_7'), isTrue);
    });

    test('the printable table booklet is a real PDF', () async {
      final bytes = await WorksheetBuilder.buildTables(Level.little);
      expect(bytes.length, greaterThan(1000));
      // Every PDF starts with "%PDF".
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    testWidgets('a learned table shows a tick, its best and the count', (
      tester,
    ) async {
      await Progress.instance.recordTableResult(3, 6);
      await pumpScreen(tester, const TablesScreen(level: Level.middle));

      expect(find.text(S.tableBest(6)), findsOneWidget);
      expect(find.text(S.tablesLearnedCount(1, 12)), findsOneWidget);
    });

    testWidgets('a finished quiz offers the next table', (tester) async {
      await pumpScreen(
        tester,
        const TableLearnScreen(table: 2, level: Level.middle),
      );

      await tester.tap(find.text(S.tablesQuizMe));
      await pumpFrames(tester);

      // Answer every question correctly, then leave the summary.
      for (var i = 0; i < 7; i++) {
        final prompt = find.textContaining('What is 2 times ').first;
        final question = tester.widget<Text>(prompt).data!;
        final match = RegExp(r'What is 2 times (\d+)\?').firstMatch(question)!;
        final product = 2 * int.parse(match.group(1)!);
        await tester.tap(find.text('$product'));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.byTooltip(S.nextTooltip));
        await tester.pump(const Duration(milliseconds: 400));
      }

      // The summary screen's home button returns to the learn screen.
      await tester.ensureVisible(find.byTooltip(S.home));
      await tester.tap(find.byTooltip(S.home));
      await pumpFrames(tester);

      expect(find.text(S.tableDoneTitle(2)), findsOneWidget);
      expect(find.text(S.tableNext), findsOneWidget);
      expect(Progress.instance.isTableDone(2), isTrue);
      expect(Progress.instance.bestTableStars(2), 7);
    });
  });

  // ---------------------------------------------------------------------------
  // 2. Review with Milo
  // ---------------------------------------------------------------------------

  group('review with Milo', () {
    test('an empty history offers nothing to review', () {
      expect(reviewQuestions(Level.middle), isEmpty);
    });

    test('weak topics come first and a review is always seven', () async {
      final subject = allSubjects.firstWhere((s) => s.id == 'coding');
      final topic = subject.build(Level.middle).first.topicLabel;
      await Progress.instance.recordMiss(subject.id, topic);

      final questions = reviewQuestions(Level.middle);
      expect(questions, hasLength(reviewLength));
      expect(questions.first.topicLabel, topic);

      final prompts = questions.map((q) => q.prompt).toSet();
      expect(prompts, hasLength(reviewLength), reason: 'no repeated question');
    });

    test('review is bonus-only and never a new subject score', () {
      final subject = reviewSubject();
      expect(subject.bonusOnly, isTrue);
      expect(subject.id, 'review');
      expect(subject.scoreId, 'review');
    });

    testWidgets('the home card is hidden when nothing is tricky yet', (
      tester,
    ) async {
      await pumpHome(tester);
      expect(find.text(S.reviewTitle), findsNothing);
    });

    testWidgets('the home card counts the tricky topics', (tester) async {
      await Progress.instance.recordMiss('coding', 'Computers');
      await pumpHome(tester);

      expect(find.text(S.reviewTitle), findsOneWidget);
      expect(find.textContaining(S.reviewBody(1)), findsOneWidget);
    });

    testWidgets('the grown-ups card can start the review', (tester) async {
      await Progress.instance.setLevel(Level.middle);
      await Progress.instance.recordMiss('coding', 'Computers');

      await pumpScreen(tester, const ParentScreen());
      await tester.scrollUntilVisible(
        find.text(S.practiseThese),
        250,
        scrollable: find.byType(Scrollable).last,
      );

      expect(find.text(S.practiseThese), findsOneWidget);
      // The Progress tab now has one more card above this one, so make sure
      // the button is really on screen before tapping it.
      await tester.ensureVisible(find.text(S.practiseThese));
      await tester.pump();
      await tester.tap(find.text(S.practiseThese));
      await pumpFrames(tester);
      expect(find.textContaining('Question 1 of 7'), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // 3. Daily goal
  // ---------------------------------------------------------------------------

  group('daily goal', () {
    test(
      'the goal defaults to three and is kept between one and five',
      () async {
        expect(Progress.instance.dailyGoal, 3);

        await Progress.instance.setDailyGoal(5);
        expect(Progress.instance.dailyGoal, 5);
        await Progress.instance.setDailyGoal(9);
        expect(Progress.instance.dailyGoal, 5);
        await Progress.instance.setDailyGoal(0);
        expect(Progress.instance.dailyGoal, 1);
      },
    );

    test('a finished session counts towards today and the week', () async {
      expect(Progress.instance.todaySessions, 0);
      expect(Progress.instance.goalMet, isFalse);

      await Progress.instance.setDailyGoal(2);
      await Progress.instance.recordSession(
        subjectId: 'maths',
        seconds: 60,
        answered: 7,
      );
      expect(Progress.instance.todaySessions, 1);
      expect(Progress.instance.goalMet, isFalse);

      await Progress.instance.recordSession(
        subjectId: 'english',
        seconds: 60,
        answered: 7,
      );
      expect(Progress.instance.todaySessions, 2);
      expect(Progress.instance.goalMet, isTrue);

      final week = Progress.instance.weekSessions;
      expect(week, hasLength(7));
      expect(week.last, 2);
      expect(week.take(6), everyElement(0));
    });

    test('clearing learning history clears the day counters', () async {
      await Progress.instance.recordSession(
        subjectId: 'maths',
        seconds: 60,
        answered: 7,
      );
      await Progress.instance.resetStats();

      expect(Progress.instance.todaySessions, 0);
      expect(Progress.instance.weekSessions, everyElement(0));
    });

    test('the goal is part of a backup', () {
      expect(Progress.ownsKey('daily_goal'), isTrue);
    });

    testWidgets('the home screen shows today and the seven-day strip', (
      tester,
    ) async {
      await Progress.instance.recordSession(
        subjectId: 'maths',
        seconds: 60,
        answered: 7,
      );
      await pumpHome(tester);

      expect(find.text(S.dailyGoalProgress(1, 3)), findsOneWidget);
      expect(find.text(S.dailyGoalTitle), findsOneWidget);
    });

    testWidgets('the grown-ups stepper changes the goal', (tester) async {
      await pumpSettings(tester);

      expect(find.text(S.dailyGoalValue(3)), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(Progress.instance.dailyGoal, 4);
      expect(find.text(S.dailyGoalValue(4)), findsOneWidget);
    });
  });

  // ---------------------------------------------------------------------------
  // 4. Calm mode
  // ---------------------------------------------------------------------------

  group('calm mode', () {
    test('calm mode quiets sound, buzzes, motion and the voice', () async {
      expect(Progress.instance.calmMode, isFalse);
      expect(Progress.instance.soundsActive, isTrue);
      expect(Progress.instance.hapticsActive, isTrue);
      expect(Progress.instance.motionReduced, isFalse);
      expect(Progress.instance.speechRateFactor, 1.0);

      await Progress.instance.setCalmMode(true);

      expect(Progress.instance.calmMode, isTrue);
      expect(Progress.instance.soundsActive, isFalse);
      expect(Progress.instance.hapticsActive, isFalse);
      expect(Progress.instance.motionReduced, isTrue);
      expect(Progress.instance.speechRateFactor, 0.75);

      // The grown-up's own switches are untouched underneath.
      expect(Progress.instance.soundsOn, isTrue);
      expect(Progress.instance.hapticsOn, isTrue);
      expect(Progress.instance.reduceMotion, isFalse);
    });

    test('turning calm mode off restores the grown-up settings', () async {
      await Progress.instance.setSoundsOn(false);
      await Progress.instance.setHapticsOn(false);
      await Progress.instance.setReduceMotion(true);
      await Progress.instance.setSlowVoice(true);

      await Progress.instance.setCalmMode(true);
      expect(Progress.instance.soundsActive, isFalse);
      expect(Progress.instance.speechRateFactor, 0.75);

      await Progress.instance.setCalmMode(false);
      expect(Progress.instance.soundsActive, isFalse);
      expect(Progress.instance.hapticsActive, isFalse);
      expect(Progress.instance.motionReduced, isTrue);
      expect(Progress.instance.speechRateFactor, 0.8);
    });

    test('calm mode is saved and part of a backup', () async {
      await Progress.instance.setCalmMode(true);
      await Progress.instance.load();

      expect(Progress.instance.calmMode, isTrue);
      expect(Progress.ownsKey('calm_mode'), isTrue);
    });

    testWidgets('the grown-ups Settings tab offers calm mode', (tester) async {
      await pumpSettings(tester);

      expect(find.text(S.calmMode), findsOneWidget);
      expect(find.text(S.calmModeBody), findsOneWidget);

      // Tapping the row turns calm mode on and the extra note appears.
      await tester.tap(find.text(S.calmMode));
      await tester.pump(const Duration(milliseconds: 300));
      expect(Progress.instance.calmMode, isTrue);
      expect(find.text(S.calmModeOn), findsOneWidget);
    });
  });
}

/// A plain phone-sized screen with the TTS channel already mocked.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(411, 891),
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
        child: home,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> pumpHome(WidgetTester tester) =>
    pumpScreen(tester, const HomeScreen());

/// Opens the grown-ups area on the Settings tab.
///
/// The Settings list is long, so the test surface is made tall enough to show
/// every card at once. Scrolling in a widget test with a TabBarView is fussy
/// (the hidden tab keeps its own Scrollable), and a failed scroll finder makes
/// Flutter dump the whole widget tree.
Future<void> pumpSettings(WidgetTester tester) async {
  await pumpScreen(tester, const ParentScreen(), size: const Size(411, 2400));
  await tester.tap(find.text(S.settings).first);
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

/// The buddy animation never settles, so pump a fixed number of frames.
Future<void> pumpFrames(WidgetTester tester, [int frames = 8]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
