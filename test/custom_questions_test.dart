import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/custom_questions.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/session_questions.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/custom_questions_screen.dart';

/// Checks the questions a grown-up writes themselves: the saved shape, the
/// gentle validation, the two-per-session rule and the list screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
  });

  CustomQuestion question({
    String id = 'cq_1',
    String subjectId = 'maths',
    Level level = Level.little,
    String prompt = 'What comes after 4?',
    List<String> options = const ['3', '5', '6'],
    int answer = 1,
    String? hint = 'Count on one more.',
  }) => CustomQuestion(
    id: id,
    subjectId: subjectId,
    level: level,
    prompt: prompt,
    options: options,
    answer: answer,
    hint: hint,
  );

  group('saved shape', () {
    test('a question survives a round trip', () {
      final saved = question();
      final decoded = CustomQuestions.decode(CustomQuestions.encode([saved]));

      expect(decoded, hasLength(1));
      expect(decoded.single.prompt, saved.prompt);
      expect(decoded.single.options, saved.options);
      expect(decoded.single.answer, saved.answer);
      expect(decoded.single.subjectId, saved.subjectId);
      expect(decoded.single.level, saved.level);
      expect(decoded.single.hint, saved.hint);
    });

    test('a broken entry is skipped without hiding the good ones', () {
      final raw = jsonEncode([
        question().toJson(),
        {'id': 'bad'},
        7,
      ]);
      final decoded = CustomQuestions.decode(raw);

      expect(decoded, hasLength(1));
      expect(decoded.single.id, 'cq_1');
    });

    test('junk text reads as no questions instead of crashing', () {
      expect(CustomQuestions.decode('not json'), isEmpty);
      expect(CustomQuestions.decode(''), isEmpty);
      expect(CustomQuestions.decode(null), isEmpty);
      expect(CustomQuestions.decode('{"a":1}'), isEmpty);
    });

    test('an answer outside the options is rejected', () {
      final raw =
          '[{"id":"x","subject":"maths","level":"little","prompt":"Q?",'
          '"options":["a","b"],"answer":5}]';
      expect(CustomQuestions.decode(raw), isEmpty);
    });

    test('a saved question is always read in English', () {
      final q = question().toQuestion();
      expect(q.englishOnly, isTrue);
      expect(q.options.map((option) => option.label), ['3', '5', '6']);
      expect(q.answer, 1);
    });
  });

  group('validation', () {
    test('a complete question has no problems', () {
      expect(question().issues, isEmpty);
      expect(question().isValid, isTrue);
    });

    test('an empty prompt is named', () {
      expect(
        question(prompt: '   ').issues,
        contains(CustomQuestionIssue.emptyPrompt),
      );
    });

    test('a very long prompt is named', () {
      expect(
        question(prompt: 'a' * (maxCustomPromptLength + 1)).issues,
        contains(CustomQuestionIssue.longPrompt),
      );
    });

    test('two answers are the minimum', () {
      expect(
        question(options: const ['5']).issues,
        contains(CustomQuestionIssue.fewOptions),
      );
    });

    test('a blank answer is named', () {
      expect(
        question(options: const ['5', ' ']).issues,
        contains(CustomQuestionIssue.emptyOption),
      );
    });

    test('the same answer twice is named', () {
      expect(
        question(options: const ['5', '5']).issues,
        contains(CustomQuestionIssue.duplicateOptions),
      );
    });

    test('a long hint is named', () {
      expect(
        question(hint: 'h' * (maxCustomHintLength + 1)).issues,
        contains(CustomQuestionIssue.longHint),
      );
    });

    test('a long answer is named', () {
      expect(
        question(options: ['5', 'a' * (maxCustomOptionLength + 1)]).issues,
        contains(CustomQuestionIssue.longOption),
      );
    });
  });

  group('the saved list', () {
    test('add, update and remove keep the list in order', () async {
      await CustomQuestions.instance.add(question(id: 'cq_1'));
      await CustomQuestions.instance.add(
        question(id: 'cq_2', prompt: 'What comes after 9?'),
      );
      expect(CustomQuestions.instance.all, hasLength(2));

      await CustomQuestions.instance.update(
        question(id: 'cq_1', prompt: 'What comes after 5?'),
      );
      expect(CustomQuestions.instance.all.first.prompt, 'What comes after 5?');
      expect(CustomQuestions.instance.all.last.id, 'cq_2');

      await CustomQuestions.instance.remove('cq_1');
      expect(CustomQuestions.instance.all.single.id, 'cq_2');
    });

    test('questions are filtered by subject and level', () async {
      await CustomQuestions.instance.add(question(id: 'maths_little'));
      await CustomQuestions.instance.add(
        question(id: 'maths_big', level: Level.big),
      );
      await CustomQuestions.instance.add(
        question(id: 'english_little', subjectId: 'english'),
      );

      final maths = CustomQuestions.instance.forSubject('maths', Level.little);
      expect(maths.map((q) => q.id), ['maths_little']);
    });

    test('the key belongs to the app and travels in a backup', () async {
      await CustomQuestions.instance.add(question());
      expect(Progress.ownsKey('custom_questions'), isTrue);
      expect(Progress.instance.snapshot()['custom_questions'], isA<String>());
    });

    test('no more than the cap is kept', () async {
      for (var i = 0; i < maxCustomQuestions + 3; i++) {
        await CustomQuestions.instance.add(
          question(id: 'cq_$i', prompt: 'Question $i?'),
        );
      }
      expect(CustomQuestions.instance.all, hasLength(maxCustomQuestions));
    });
  });

  group('sessions', () {
    test('at most two of the grown-up questions join one pool', () async {
      await CustomQuestions.instance.add(
        question(id: 'cq_1', prompt: 'Mine 1?'),
      );
      await CustomQuestions.instance.add(
        question(id: 'cq_2', prompt: 'Mine 2?'),
      );
      await CustomQuestions.instance.add(
        question(id: 'cq_3', prompt: 'Mine 3?'),
      );

      final maths = allSubjects.firstWhere((subject) => subject.id == 'maths');
      final pool = questionPool(maths, Level.little);
      final mine = pool.where((q) => q.prompt.startsWith('Mine')).length;

      expect(mine, maxCustomPerSession);
    });

    test('a session is still seven questions', () async {
      await CustomQuestions.instance.add(question());
      final maths = allSubjects.firstWhere((subject) => subject.id == 'maths');

      expect(
        sessionQuestions(maths, Level.little),
        hasLength(questionsPerSession),
      );
    });

    test('custom questions stay out of other subjects and levels', () async {
      await CustomQuestions.instance.add(question());
      final english = allSubjects.firstWhere(
        (subject) => subject.id == 'english',
      );
      final pool = questionPool(english, Level.little);
      expect(pool.where((q) => q.prompt == 'What comes after 4?'), isEmpty);
    });
  });

  group('the list screen', () {
    testWidgets('starts empty and saves a new question', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: CustomQuestionsScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('No questions yet. Add one to get started.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Add a question'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(4));
      await tester.enterText(fields.at(0), 'What comes after 4?');
      await tester.enterText(fields.at(1), '3');
      await tester.enterText(fields.at(2), '5');

      await tester.ensureVisible(find.text('Save question'));
      await tester.pump();
      await tester.tap(find.text('Save question'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(CustomQuestions.instance.all, hasLength(1));
      expect(CustomQuestions.instance.all.single.prompt, 'What comes after 4?');
      expect(find.text('What comes after 4?'), findsAtLeastNWidgets(1));
      expect(find.text('1 saved'), findsOneWidget);
    });

    testWidgets('the form adds an extra answer, not another question', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: CustomQuestionsScreen()));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('Add a question'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Two answers start the form, and the extra-answer button says what it
      // does, so a grown-up never thinks it starts a second question.
      expect(find.text('Add an answer'), findsOneWidget);
      expect(find.text('Add a question'), findsNothing);

      await tester.ensureVisible(find.text('Add an answer'));
      await tester.pump();
      await tester.tap(find.text('Add an answer'));
      await tester.pump();

      expect(find.text('Answer 3'), findsWidgets);
      expect(find.byType(TextField), findsNWidgets(5));
    });
  });
}
