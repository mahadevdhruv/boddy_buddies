import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/readings.dart';
import 'package:body_buddies/data/story_quiz.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/screens/reader_screen.dart';
import 'package:body_buddies/screens/session_screen.dart';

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

  group('story questions content', () {
    test('every story asks three questions and no poem asks any', () {
      expect(storiesWithQuiz().length, 30);
      for (final reading in allReadings) {
        if (reading.kind == ReadingKind.story) {
          expect(
            reading.questions,
            hasLength(3),
            reason: '${reading.id} should have three questions',
          );
        } else {
          expect(
            reading.questions,
            isEmpty,
            reason: '${reading.id} is a poem and should have no questions',
          );
        }
      }
    });

    test('a question has three different answers and one right one', () {
      final latin = RegExp('[A-Za-z]');
      for (final reading in storiesWithQuiz()) {
        for (final question in reading.questions) {
          expect(question.prompt.trim(), isNotEmpty, reason: reading.id);
          expect(
            latin.hasMatch(question.prompt),
            isTrue,
            reason: '${reading.id}: ${question.prompt}',
          );
          expect(question.options, hasLength(3), reason: reading.id);
          expect(
            question.options.toSet().length,
            question.options.length,
            reason: '${reading.id} repeats an answer',
          );
          expect(
            question.answer,
            inInclusiveRange(0, question.options.length - 1),
            reason: '${reading.id}: ${question.prompt}',
          );
          for (final option in question.options) {
            expect(option.trim(), isNotEmpty, reason: reading.id);
          }
        }
      }
    });

    test('every story title keeps the Gujarati name the writer chose', () {
      for (final reading in storiesWithQuiz()) {
        expect(
          guContent[reading.titleEn],
          reading.titleGu,
          reason: '${reading.id} should not be machine translated',
        );
      }
    });

    test('the questions become ordinary questions for a session', () {
      final reading = storiesFor(Level.little).first;
      final questions = storyQuizQuestions(reading);

      expect(questions, hasLength(3));
      for (var i = 0; i < questions.length; i++) {
        final source = reading.questions[i];
        expect(questions[i].prompt, source.prompt);
        expect(
          questions[i].options.map((o) => o.label).toList(),
          source.options,
        );
        expect(questions[i].answer, source.answer);
        // The topic names the story on the grown-ups dashboard.
        expect(questions[i].topic, reading.titleEn);
      }
    });

    test('the quiz is a bonus-only round with Milo as the guide', () {
      final subject = storySubject(storiesFor(Level.little).first);

      expect(subject.id, storyQuizId);
      expect(subject.bonusOnly, isTrue);
      expect(subject.character, BuddyCharacter.milo);
      expect(subject.name, S.storyQuizSubjectName);
      // It borrows no subject's score.
      expect(subject.scoreId, storyQuizId);
    });

    test('the teacher list has a line for every question', () {
      final lines = storyQuestionLines();

      expect(lines, hasLength(90));
      for (final reading in storiesWithQuiz()) {
        expect(
          lines.where((line) => line.startsWith('${reading.titleEn} |')),
          hasLength(3),
          reason: reading.id,
        );
      }
    });
  });

  group('story quiz screens', () {
    testWidgets('a story that is not read yet offers no questions', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        ReaderScreen(readings: storiesFor(Level.little), index: 0),
      );

      expect(find.text(S.storyQuiz), findsNothing);
      expect(find.text(S.storyQuizButton), findsNothing);
    });

    testWidgets('a read story offers the three questions', (tester) async {
      final stories = storiesFor(Level.little);
      await Progress.instance.markRead(stories.first.id);

      await pumpScreen(tester, ReaderScreen(readings: stories, index: 0));

      expect(find.text(S.storyQuiz), findsOneWidget);
      expect(find.text(S.storyQuizBody), findsOneWidget);
      expect(find.text(S.storyQuizButton), findsOneWidget);
    });

    testWidgets('a poem never offers questions, even after it is read', (
      tester,
    ) async {
      final poems = poemsFor(Level.little);
      await Progress.instance.markRead(poems.first.id);

      await pumpScreen(tester, ReaderScreen(readings: poems, index: 0));

      expect(find.text(S.storyQuiz), findsNothing);
    });

    testWidgets('the questions open as a three-question round', (tester) async {
      final stories = storiesFor(Level.little);
      final reading = stories.first;
      await Progress.instance.markRead(reading.id);

      await pumpScreen(tester, ReaderScreen(readings: stories, index: 0));

      await tester.ensureVisible(find.text(S.storyQuizButton));
      await tester.tap(find.text(S.storyQuizButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      // The round is titled as the story questions and asks the first prompt.
      expect(find.text('📖  ${S.storyQuizSubjectName}'), findsOneWidget);
      expect(find.text(reading.questions.first.prompt), findsOneWidget);
    });

    testWidgets('three right answers give bonus stars only', (tester) async {
      final reading = storiesFor(Level.little).first;
      final before = Progress.instance.bonusStars;
      final mathsBefore = Progress.instance.starsFor('maths');

      await pumpScreen(
        tester,
        SessionScreen(
          subject: storySubject(reading),
          level: reading.level,
          questions: storyQuizQuestions(reading),
        ),
      );

      for (var i = 0; i < reading.questions.length; i++) {
        final answer =
            reading.questions[i].options[reading.questions[i].answer];
        await tester.ensureVisible(find.text(answer));
        await tester.tap(find.text(answer));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.byTooltip(S.nextTooltip));
        await tester.pump(const Duration(milliseconds: 300));
      }

      expect(tester.takeException(), isNull);
      // The round ends with the bonus-only note instead of a subject score.
      expect(find.text(S.bonusOnlyNote), findsOneWidget);
      expect(Progress.instance.bonusStars, greaterThan(before));
      expect(Progress.instance.starsFor(storyQuizId), 0);
      expect(Progress.instance.starsFor('maths'), mathsBefore);
    });
  });
}

/// A phone-sized screen with the text-to-speech channel already mocked.
Future<void> pumpScreen(WidgetTester tester, Widget home) async {
  const size = Size(411, 891);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: size),
        child: home,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}
