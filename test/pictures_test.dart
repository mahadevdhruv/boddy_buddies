import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/hints.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/questions/pictures.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/session_screen.dart';

/// Picture Play is the subject a child can answer before they can read: the
/// answer cards show a picture only. These tests guard that promise.
void main() {
  final subject = allSubjects.firstWhere((s) => s.id == 'pictures');

  group('the picture subject', () {
    test('sits on the home grid and offers 40 questions per level', () {
      expect(subject.name, 'Pictures');
      expect(subject.emoji, isNotEmpty);
      for (final level in Level.values) {
        final list = subject.build(level);
        expect(list.length, 40, reason: '${level.label} needs 40 pictures');
        expect(list, everyElement(isA<Question>()));
      }
    });

    test('never offers a paper worksheet', () {
      expect(subject.paperWorksheets, isFalse);
      expect(worksheetSubjects, isNot(contains(subject)));
    });

    test('every question and answer is a picture', () {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          final where = '${level.label}: "${question.prompt}"';
          expect(question.picturesOnly, isTrue, reason: where);
          expect(question.isBody, isFalse, reason: where);
          for (final option in question.options) {
            expect(option.emoji, isNotNull, reason: where);
            expect(option.emoji!.trim(), isNotEmpty, reason: where);
            expect(option.label.trim(), isNotEmpty, reason: where);
          }
          final pictures = question.options.map((o) => o.emoji).toSet();
          expect(
            pictures.length,
            question.options.length,
            reason: '$where has two answers with the same picture',
          );
        }
      }
    });

    test('a pattern answer really belongs in the pattern', () {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          final visual = question.visual;
          if (visual == null) continue;
          final answer = question.options[question.answer].emoji!;
          expect(
            visual.contains(answer),
            isTrue,
            reason:
                '${level.label}: "${question.prompt}" shows "$visual" '
                'but the answer $answer is not in it',
          );
        }
      }
    });

    test('the hint points at the pictures, never at a letter', () {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          final hint = hintFor(question);
          expect(hint, S.hintLookAtPictures);
          expect(hint, isNot(contains('starts with')));
        }
      }
    });
  });

  group('the lesson screen', () {
    Future<void> pumpQuestion(WidgetTester tester, Question question) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            subject: subject,
            level: Level.little,
            questions: [question],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('draws the picture but not the word on an answer card', (
      tester,
    ) async {
      final question = picturesLittle.firstWhere(
        (q) => q.prompt == 'Tap the animal',
      );
      final handle = tester.ensureSemantics();
      await pumpQuestion(tester, question);

      // The picture is drawn.
      final answerEmoji = question.options[question.answer].emoji!;
      expect(find.text(answerEmoji), findsWidgets);

      // The answer's word is kept for TalkBack but never drawn.
      final answerWord = question.options[question.answer].label;
      expect(find.text(answerWord), findsNothing);
      expect(find.bySemanticsLabel(answerWord), findsOneWidget);

      handle.dispose();
    });

    testWidgets('a normal question still shows its word', (tester) async {
      final question = Question(
        prompt: 'What comes next?',
        options: const [
          Option('Dog', emoji: '🐶'),
          Option('Cat', emoji: '🐱'),
        ],
        answer: 0,
        visual: '🐶 🐱 🐶 🐱',
      );
      await pumpQuestion(tester, question);
      expect(find.text('Dog'), findsOneWidget);
      expect(find.text('Cat'), findsOneWidget);
    });
  });
}
