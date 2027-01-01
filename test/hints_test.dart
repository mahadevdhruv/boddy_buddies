import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/hints.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/session_screen.dart';

/// Checks the gentle nudge shown after a first miss.
///
/// A hint never gives the answer away: it points at the body outline, compares
/// the number with another card, or names the first letter.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  Question wordQuestion({
    required String answer,
    List<String> others = const ['Banana', 'Cherry'],
    String? hint,
  }) => Question(
    prompt: 'Which fruit is red?',
    options: [Option(answer), for (final other in others) Option(other)],
    answer: 0,
    hint: hint,
  );

  group('hintFor', () {
    test('uses a hand-written hint when the question has one', () {
      final question = wordQuestion(
        answer: 'Apple',
        hint: 'Think of a fruit that keeps the doctor away.',
      );
      expect(hintFor(question), 'Think of a fruit that keeps the doctor away.');
    });

    test('points at the body picture for a body question', () {
      final question = Question(
        prompt: 'Show me your nose!',
        answer: 0,
        bodyTarget: 'nose',
      );
      expect(hintFor(question), contains('body picture'));
    });

    test('a number answer compares with the nearest lower card', () {
      final question = Question(
        prompt: 'What is 3 + 4?',
        options: const [Option('7'), Option('5'), Option('9'), Option('2')],
        answer: 0,
      );
      expect(hintFor(question), contains('bigger than 5'));
    });

    test('a number answer compares with the nearest higher card', () {
      final question = Question(
        prompt: 'What is 1 + 1?',
        options: const [Option('2'), Option('5'), Option('9')],
        answer: 0,
      );
      expect(hintFor(question), contains('smaller than 5'));
    });

    test('a word answer gives its first letter', () {
      final question = wordQuestion(answer: 'Apple');
      expect(hintFor(question), contains('"A"'));
    });

    test('a very short answer is not given away by its letter', () {
      final question = wordQuestion(answer: 'Ox', others: const ['Ant', 'Bee']);
      expect(hintFor(question), contains('Listen to the question'));
    });

    test('every hint is spoken in the chosen language', () async {
      await Progress.instance.setLanguage(AppLanguage.gujarati);
      final question = wordQuestion(answer: 'Apple');
      // The answer label is Gujarati, so its first letter is Gujarati too.
      final hint = hintFor(question);
      expect(hint, isNot(contains('The answer starts with')));
      expect(RegExp(r'[\u0A80-\u0AFF]').hasMatch(hint), isTrue);
      await Progress.instance.setLanguage(AppLanguage.english);
    });
  });

  group('the lesson screen', () {
    Future<void> pumpLesson(
      WidgetTester tester,
      List<Question> questions,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: SessionScreen(
            subject: allSubjects.first,
            level: Level.middle,
            questions: questions,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('no hint is offered before the first try', (tester) async {
      await pumpLesson(tester, [wordQuestion(answer: 'Apple')]);

      expect(find.text('Hint'), findsNothing);
    });

    testWidgets('a hint appears after a gentle miss and is read aloud', (
      tester,
    ) async {
      await pumpLesson(tester, [wordQuestion(answer: 'Apple')]);

      await tester.tap(find.text('Banana'));
      await tester.pump(const Duration(milliseconds: 300));

      // Still a fair retry: no answer is revealed after one miss.
      expect(find.text('Hmm, try again!'), findsOneWidget);
      expect(find.text('Hint'), findsOneWidget);

      await tester.tap(find.text('Hint'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('The answer starts with "A"'), findsOneWidget);
    });

    testWidgets('the hint clears when the next question starts', (
      tester,
    ) async {
      final question = wordQuestion(answer: 'Apple');
      await pumpLesson(tester, [
        question,
        wordQuestion(answer: 'Cherry', others: const ['Apple', 'Banana']),
      ]);

      await tester.tap(find.text('Banana'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Hint'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('The answer starts with "A"'), findsOneWidget);

      await tester.tap(find.text('Apple'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byTooltip('Next question'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.textContaining('The answer starts with'), findsNothing);
      expect(find.text('Hint'), findsNothing);
    });
  });
}
