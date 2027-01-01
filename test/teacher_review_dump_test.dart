import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/questions/computers.dart';
import 'package:body_buddies/data/questions/culture.dart';
import 'package:body_buddies/data/questions/environment.dart';
import 'package:body_buddies/data/questions/history.dart';
import 'package:body_buddies/data/questions/seasonal.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/seasons.dart';
import 'package:body_buddies/data/story_quiz.dart';

/// Developer tool, not a normal test: writes the new-subject questions, with
/// their Gujarati text, to `docs/teacher_review_new_subjects.csv` so a teacher
/// can tick each one.
///
/// ```sh
/// $env:TEACHER_CSV = '1'   # PowerShell
/// flutter test test/teacher_review_dump_test.dart
/// ```
///
/// It is skipped during a normal `flutter test` run because it writes a file.
void main() {
  final enabled = Platform.environment['TEACHER_CSV'] == '1';

  test('dump teacher review csv', () {
    final subjects = <String, List<List<Question>>>{
      'Environment': [environmentLittle, environmentMiddle, environmentBig],
      'Culture': [cultureLittle, cultureMiddle, cultureBig],
      'History': [historyLittle, historyMiddle, historyBig],
      'Computers': [computersLittle, computersMiddle, computersBig],
    };

    String gu(String text) => guContent[text] ?? '';

    String row(List<String> cells) =>
        cells.map((cell) => '"${cell.replaceAll('"', '""')}"').join(',');

    final out = StringBuffer();
    out.writeln(
      row([
        'subject',
        'level',
        'number',
        'prompt_en',
        'prompt_gu',
        'answer_en',
        'answer_gu',
        'topic_en',
        'topic_gu',
        'review_note',
      ]),
    );

    void add(
      String subject,
      String level,
      int number,
      Question q,
      String note,
    ) {
      final answer = q.isBody || q.options.isEmpty
          ? ''
          : q.options[q.answer].label;
      out.writeln(
        row([
          subject,
          level,
          '$number',
          q.prompt,
          gu(q.prompt),
          answer,
          gu(answer),
          q.topicLabel,
          gu(q.topicLabel),
          note,
        ]),
      );
    }

    const notes = <String, String>{
      'Environment':
          'Check the science fact and that the example is familiar '
          'to children in India.',
      'Culture':
          'Check the festival, food or custom is described accurately '
          'and respectfully across regions.',
      'History': 'Check the date, name and wording against a school textbook.',
      'Computers':
          'Check the term is current, child-friendly and not tied to '
          'one brand.',
    };

    for (final entry in subjects.entries) {
      for (var i = 0; i < entry.value.length; i++) {
        final level = Level.values[i];
        final list = entry.value[i];
        for (var n = 0; n < list.length; n++) {
          add(entry.key, level.name, n + 1, list[n], notes[entry.key]!);
        }
      }
    }

    for (final season in Season.values) {
      final list = seasonalQuestions(season);
      for (var n = 0; n < list.length; n++) {
        add(
          'Seasonal (${season.name})',
          'all',
          n + 1,
          list[n],
          'Check the season, weather and festival fit the local calendar.',
        );
      }
    }

    for (final reading in storiesWithQuiz()) {
      final list = storyQuizQuestions(reading);
      for (var n = 0; n < list.length; n++) {
        add(
          'Story questions',
          reading.level.name,
          n + 1,
          list[n],
          'Check the question can be answered from the story and that the '
              'right answer is right.',
        );
      }
    }

    File('docs/teacher_review_new_subjects.csv')
        .writeAsStringSync(out.toString());
    // ignore: avoid_print
    print('ROWS ${out.toString().split('\n').length - 1}');
  }, skip: enabled ? false : 'Set TEACHER_CSV=1 to write the review csv');
}
