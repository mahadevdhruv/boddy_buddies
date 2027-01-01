import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/questions/seasonal.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/questions/translations_hi.dart';
import 'package:body_buddies/data/seasons.dart';
import 'package:body_buddies/data/story_quiz.dart';
import 'package:body_buddies/data/subjects.dart';

/// The checks a teacher does by hand, written as tests so they run on every
/// build: one right answer, no repeated question, a translation for every word
/// and arithmetic that actually adds up.
void main() {
  final latin = RegExp('[A-Za-z]');

  /// Maths builds some prompts at runtime with a number inside. Those cannot be
  /// in a lookup table; `content_language.dart` writes both versions instead.
  final generatedMaths = RegExp(
    r'^(What number comes (after|before)|What comes next\?|'
    r'What is double|What is half of|What is \d+ rounded)',
  );

  /// Names that are written the same in every language.
  const sameInBoth = {'K2'};

  List<Question> questionsOf(String subjectId) {
    final subject = allSubjects.firstWhere((s) => s.id == subjectId);
    return [for (final level in Level.values) ...subject.build(level)];
  }

  group('question counts', () {
    test('every subject keeps its 40 questions per level', () {
      for (final subject in allSubjects) {
        for (final level in Level.values) {
          final count = subject.build(level).length;
          if (subject.id == 'country') {
            // The newest subject is being grown one level at a time.
            expect(
              count,
              20,
              reason: '${subject.name} ${level.label} should have 20',
            );
          } else if (subject.id == 'maths') {
            // Maths adds five random questions to every session.
            expect(
              count,
              greaterThanOrEqualTo(40),
              reason: '${subject.name} ${level.label} should have 40 or more',
            );
          } else {
            expect(
              count,
              40,
              reason: '${subject.name} ${level.label} should have 40',
            );
          }
        }
      }
    });
  });

  group('one right answer', () {
    test('every question has exactly one correct option', () {
      for (final subject in allSubjects) {
        for (final level in Level.values) {
          for (final question in subject.build(level)) {
            if (question.isBody) continue;
            final where =
                '${subject.name} / ${level.label}: "${question.prompt}"';
            final correct = question.options
                .where(
                  (option) =>
                      option.label == question.options[question.answer].label,
                )
                .length;
            expect(correct, 1, reason: where);
            expect(
              question.options[question.answer].label.trim(),
              isNotEmpty,
              reason: where,
            );
          }
        }
      }
    });

    test('no two questions in a level are the same question', () {
      final repeats = <String>[];
      for (final subject in allSubjects) {
        for (final level in Level.values) {
          final seen = <String, int>{};
          for (final question in subject.build(level)) {
            // The same words can describe two different questions: the arrow
            // pictures share one prompt, and a shuffled answer order must not
            // make two of them look identical. The picture and the right answer
            // are part of what makes a question unique, so both go in the key.
            final options = [
              for (final option in question.options) option.label,
            ]..sort();
            final key = [
              question.prompt,
              question.visual ?? '',
              question.isBody ? 'body:${question.bodyTarget}' : '',
              question.isBody ? '' : question.options[question.answer].label,
              ...options,
            ].join('|');
            seen[key] = (seen[key] ?? 0) + 1;
          }
          for (final entry in seen.entries) {
            if (entry.value > 1) {
              repeats.add('${subject.id}/${level.name}: ${entry.key}');
            }
          }
        }
      }
      expect(repeats, isEmpty, reason: repeats.join('\n'));
    });
  });

  group('arithmetic', () {
    /// Reads the first number out of an answer label such as "20 cm".
    int? numberIn(String label) {
      final match = RegExp(r'^-?\d+').firstMatch(label.trim());
      return match == null ? null : int.tryParse(match.group(0)!);
    }

    /// The answer the question is asking for, or null when the prompt is not a
    /// sum this test understands.
    int? expected(String prompt) {
      var match = RegExp(r'^([\d\s+×÷-]+) = \?$').firstMatch(prompt);
      if (match != null) {
        final parts = match.group(1)!.trim();
        // A chain such as "2 + 2 + 2" is added left to right.
        final tokens = parts.split(RegExp(r'\s+'));
        var total = int.parse(tokens.first);
        for (var i = 1; i + 1 < tokens.length; i += 2) {
          final value = int.parse(tokens[i + 1]);
          switch (tokens[i]) {
            case '+':
              total += value;
            case '-':
              total -= value;
            case '×':
              total *= value;
            case '÷':
              if (value == 0) return null;
              total = total ~/ value;
            default:
              return null;
          }
        }
        return total;
      }

      match = RegExp(r'^What is double (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) * 2;

      match = RegExp(r'^What is half of (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) ~/ 2;

      match = RegExp(r'^What is one quarter of (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) ~/ 4;

      match = RegExp(r'^What is one third of (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) ~/ 3;

      match = RegExp(r'^What is three quarters of (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) * 3 ~/ 4;

      match = RegExp(r'^What is (\d+) rounded to the nearest ten\?$')
          .firstMatch(prompt);
      if (match != null) {
        final n = int.parse(match.group(1)!);
        return ((n + 5) ~/ 10) * 10;
      }

      match = RegExp(r'^What is (\d+) more than (\d+)\?$').firstMatch(prompt);
      if (match != null) {
        return int.parse(match.group(2)!) + int.parse(match.group(1)!);
      }

      match = RegExp(r'^What is (\d+) less than (\d+)\?$').firstMatch(prompt);
      if (match != null) {
        return int.parse(match.group(2)!) - int.parse(match.group(1)!);
      }

      match = RegExp(r'^What number comes after (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) + 1;

      match = RegExp(r'^What number comes before (\d+)\?$').firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) - 1;

      match = RegExp(r'^What comes next\? (\d+), (\d+), (\d+), \?$')
          .firstMatch(prompt);
      if (match != null) {
        final a = int.parse(match.group(1)!);
        final b = int.parse(match.group(2)!);
        final c = int.parse(match.group(3)!);
        return c + (b - a);
      }

      match = RegExp(
        r'^A square has sides of (\d+) cm\. What is its perimeter\?$',
      ).firstMatch(prompt);
      if (match != null) return int.parse(match.group(1)!) * 4;

      match = RegExp(
        r'^A rectangle is (\d+) cm by (\d+) cm\. What is its perimeter\?$',
      ).firstMatch(prompt);
      if (match != null) {
        return 2 * (int.parse(match.group(1)!) + int.parse(match.group(2)!));
      }

      match = RegExp(
        r'^A rectangle is (\d+) cm by (\d+) cm\. What is its area\?$',
      ).firstMatch(prompt);
      if (match != null) {
        return int.parse(match.group(1)!) * int.parse(match.group(2)!);
      }

      return null;
    }

    test('every sum in the Maths subject is right', () {
      // Sampling many sessions catches the random questions too.
      final questions = <Question>[
        for (var i = 0; i < 200; i++) ...questionsOf('maths'),
      ];
      final wrong = <String>[];
      var checked = 0;
      for (final question in questions) {
        if (question.isBody || question.options.isEmpty) continue;
        final want = expected(question.prompt);
        if (want == null) continue;
        checked++;
        final got = numberIn(question.options[question.answer].label);
        if (got != want) {
          wrong.add(
            '"${question.prompt}" says ${question.options[question.answer].label}, expected $want',
          );
        }
      }
      expect(checked, greaterThan(200), reason: 'too few sums were checked');
      expect(wrong, isEmpty, reason: wrong.toSet().join('\n'));
    });
  });

  group('translations', () {
    void check(Map<String, String> table, String name) {
      final missing = <String>{};
      for (final question in [
        ...questionsOf('maths'),
        ...questionsOf('gk'),
        ...questionsOf('country'),
        ...questionsOf('science'),
        ...questionsOf('geography'),
        ...questionsOf('culture'),
        ...questionsOf('history'),
        ...questionsOf('computers'),
        for (final season in Season.values) ...seasonalQuestions(season),
        for (final reading in storiesWithQuiz()) ...storyQuizQuestions(reading),
      ]) {
        final texts = [
          question.prompt,
          for (final option in question.options) option.label,
          if (question.topic != null) question.topic!,
          if (question.explanation != null) question.explanation!,
        ];
        for (final text in texts) {
          if (!latin.hasMatch(text)) continue;
          if (generatedMaths.hasMatch(text)) continue;
          if (sameInBoth.contains(text)) continue;
          if (!table.containsKey(text)) missing.add(text);
        }
      }
      expect(missing, isEmpty, reason: 'Missing from $name: $missing');
    }

    test('every question, answer and working line has a Gujarati version', () {
      check(guContent, 'translations_gu.dart');
    });

    test('every question, answer and working line has a Hindi version', () {
      check(hiContent, 'translations_hi.dart');
    });
  });
}
