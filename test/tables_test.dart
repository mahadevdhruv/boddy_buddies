import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/content_language.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/tables.dart';
import 'package:body_buddies/screens/maths_hub_screen.dart';
import 'package:body_buddies/screens/session_screen.dart';
import 'package:body_buddies/screens/table_learn_screen.dart';
import 'package:body_buddies/screens/tables_screen.dart';

/// Checks the times tables: the level plans, every product, the quiz options,
/// the Gujarati lines, and the journey from Maths to a table and its quiz.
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

  group('times table plans', () {
    test('each level gets the right tables', () {
      expect(tablesFor(Level.little), [1, 2, 3, 4, 5, 10]);
      expect(tablesFor(Level.middle), List.generate(12, (i) => i + 1));
      expect(tablesFor(Level.big), List.generate(30, (i) => i + 1));
    });

    test('every table has ten correct lines', () {
      for (final level in Level.values) {
        for (final table in tablesFor(level)) {
          final rows = tableRows(table);
          expect(rows.length, 10);
          for (var i = 0; i < rows.length; i++) {
            expect(rows[i].step, i + 1);
            expect(rows[i].product, table * (i + 1));
            expect(rows[i].display, '$table × ${i + 1} = ${table * (i + 1)}');
          }
        }
      }
    });
  });

  group('table quizzes', () {
    test('a table quiz has seven fair questions', () {
      for (final table in [1, 2, 7, 10, 19, 30]) {
        final questions = tableQuestions(table);
        expect(questions.length, 7);
        final steps = <int>{};
        for (final question in questions) {
          expect(question.prompt, startsWith('What is $table times '));
          expect(question.topic, 'Table of $table');

          final labels = question.options
              .map((option) => option.label)
              .toList();
          expect(labels.length, 4);
          expect(labels.toSet().length, 4, reason: 'options are unique');

          final answer = question.options[question.answer].label;
          final step = int.parse(
            RegExp(r'What is \d+ times (\d+)\?')
                .firstMatch(question.prompt)!
                .group(1)!,
          );
          expect(int.parse(answer), table * step);
          expect(steps.add(step), isTrue, reason: 'no repeated step in a quiz');
        }
      }
    });

    test('a mixed quiz uses only the level tables and never repeats', () {
      for (final level in Level.values) {
        final allowed = tablesFor(level).toSet();
        final questions = mixedTableQuestions(level);
        expect(questions.length, 7);
        final seen = <String>{};
        for (final question in questions) {
          final match = RegExp(r'What is (\d+) times (\d+)\?')
              .firstMatch(question.prompt)!;
          final table = int.parse(match.group(1)!);
          final step = int.parse(match.group(2)!);
          expect(allowed, contains(table));
          expect(seen.add('$table x $step'), isTrue);
        }
      }
    });

    test('the quiz subjects save their score under Maths', () {
      expect(timesTableSubject(7).scoreId, 'maths');
      expect(mixedTablesSubject().scoreId, 'maths');
      expect(S.subjectName(timesTableSubject(7)), '7 times table');
    });
  });

  group('Gujarati', () {
    test('table lines, prompts and topics are Gujarati', () async {
      await Progress.instance.setLanguage(AppLanguage.gujarati);
      addTearDown(() => Progress.instance.setLanguage(AppLanguage.english));

      expect(tableLine(3, 4), '3 ગુણ્યા 4 બરાબર 12');
      expect(tableQuizPrompt(3, 4), '3 ગુણ્યા 4 કેટલા થાય?');
      expect(contentTextFor(AppLanguage.gujarati, 'Table of 7'), '7 નો પાડો');
      expect(contentTextFor(AppLanguage.gujarati, 'Table of 30'), '30 નો પાડો');

      final question = tableQuestions(6).first;
      expect(question.prompt, startsWith('6 ગુણ્યા '));
      expect(question.topicText, '6 નો પાડો');
    });
  });

  group('screens', () {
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

    Future<void> pumpFrames(WidgetTester tester, [int frames = 8]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('Maths opens the hub, then a table, then its quiz', (
      tester,
    ) async {
      await pumpScreen(tester, const MathsHubScreen(level: Level.middle));
      expect(find.text(S.practiceSums), findsOneWidget);
      expect(find.text(S.timesTables), findsOneWidget);

      await tester.tap(find.text(S.timesTables));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(S.tablesPrompt), findsOneWidget);

      // The Middle level has a card for table 3.
      await tester.tap(find.text('3'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('3 × 1 = 3'), findsOneWidget);
      expect(find.textContaining(S.tableOf(3)), findsOneWidget);

      await tester.tap(find.text(S.tablesQuizMe));
      await pumpFrames(tester);
      expect(find.textContaining('Question 1 of 7'), findsOneWidget);
    });

    testWidgets('a table quiz adds to the Maths score, not a new subject', (
      tester,
    ) async {
      final questions = tableQuestions(2);
      await pumpScreen(
        tester,
        SessionScreen(
          subject: timesTableSubject(2),
          level: Level.middle,
          questions: questions,
        ),
      );

      for (final question in questions) {
        final answer = question.optionText(question.options[question.answer]);
        await tester.tap(find.text(answer));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.byTooltip(S.nextTooltip));
        await tester.pump(const Duration(milliseconds: 400));
      }

      expect(Progress.instance.starsFor('maths'), 7);
      expect(Progress.instance.starsFor('tables_2'), 0);
      expect(find.textContaining(S.totalStarsFor('Maths', 7)), findsOneWidget);
    });

    testWidgets('a mixed quiz waits when play time is used up', (tester) async {
      await Progress.instance.setDailyLimitMinutes(15);
      await Progress.instance.addPlaySeconds(15 * 60);

      await pumpScreen(tester, const TablesScreen(level: Level.little));
      await tester.tap(find.text(S.tablesMixed));
      await pumpFrames(tester);

      expect(find.text(S.timeUpBanner), findsOneWidget);
      expect(find.textContaining('Question 1 of 7'), findsNothing);
    });

    testWidgets('the tables screens fit a small phone with large text', (
      tester,
    ) async {
      const small = Size(320, 568);

      await pumpScreen(
        tester,
        const MathsHubScreen(level: Level.little),
        size: small,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await pumpScreen(
        tester,
        const TablesScreen(level: Level.little),
        size: small,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await pumpScreen(
        tester,
        const TableLearnScreen(table: 12, level: Level.middle),
        size: small,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('12 × 1 = 12'), findsOneWidget);
    });
  });
}
