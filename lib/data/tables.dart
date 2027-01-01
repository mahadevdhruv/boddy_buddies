import 'dart:math';

import 'package:flutter/material.dart';

import 'content_language.dart';
import 'models.dart';
import 'strings.dart';

/// Times tables, split by age group.
///
/// Every table runs from ×1 to ×10, which is the same ten lines for every
/// table, so a child can learn one line at a time and then answer a quiz on the
/// same table. Times tables is part of Maths: the questions are separate, but
/// stars, misses and play time are saved under `maths` (see
/// [Subject.starSubjectId]) so a child keeps one Maths score.
final Random _rnd = Random();

/// How far every table goes.
const int tableSteps = 10;

/// The tables a child meets at each level.
///
/// Little starts with the easy ones (and 10, which is a happy pattern), Middle
/// covers the whole primary range, and Big goes up to 30 for long
/// multiplication practice.
List<int> tablesFor(Level level) => switch (level) {
  Level.little => const [1, 2, 3, 4, 5, 10],
  Level.middle => List<int>.generate(12, (i) => i + 1),
  Level.big => List<int>.generate(30, (i) => i + 1),
};

/// One line of a table, ready to show and speak.
class TableFact {
  const TableFact(this.table, this.step);

  final int table;
  final int step;

  int get product => table * step;

  /// "2 × 3 = 6" for the screen.
  String get display => '$table × $step = $product';

  /// "2 times 3 equals 6" for the voice, in the chosen language.
  String get lineText => tableLine(table, step);
}

/// The ten lines of one table, in order.
List<TableFact> tableRows(int table) => [
  for (var step = 1; step <= tableSteps; step++) TableFact(table, step),
];

/// A seven-question quiz on one table.
///
/// The steps are shuffled, so replaying a quiz asks them in a new order. The
/// answer is always on a card, and the wrong answers are close (the row above,
/// the row below, or one more/less), so the child has to think.
List<Question> tableQuestions(int table, {int count = 7}) {
  final steps = List<int>.generate(tableSteps, (i) => i + 1)..shuffle(_rnd);
  final chosen = <int>[];
  while (chosen.length < count) {
    chosen.addAll(steps);
  }
  return [for (final step in chosen.take(count)) _tableQuestion(table, step)];
}

/// A quiz that mixes the tables for [level].
List<Question> mixedTableQuestions(Level level, {int count = 7}) {
  // Every table and step is a separate pair, so no question is repeated in one
  // quiz. The pairs are shuffled rather than drawn at random, which also keeps
  // the quiz fair when a level has only a few tables.
  final pairs = <(int, int)>[
    for (final table in tablesFor(level))
      for (var step = 1; step <= tableSteps; step++) (table, step),
  ]..shuffle(_rnd);
  return [
    for (final (table, step) in pairs.take(count)) _tableQuestion(table, step),
  ];
}

Question _tableQuestion(int table, int step) {
  final answer = table * step;
  final wrong = <int>{};

  // Close, believable wrong answers. The row above and the row below catch the
  // child who is one line out; ±1 catches a counting slip.
  final pool = <int>[
    answer - table,
    answer + table,
    answer - 1,
    answer + 1,
    answer - step,
    answer + step,
    answer + 10,
    answer - 10,
  ]..shuffle(_rnd);
  for (final number in pool) {
    if (number > 0 && number != answer) wrong.add(number);
    if (wrong.length == 3) break;
  }
  var extra = 1;
  while (wrong.length < 3) {
    final number = answer + extra;
    if (number != answer) wrong.add(number);
    extra++;
  }

  final values = <int>[answer, ...wrong]..shuffle(_rnd);
  return Question(
    prompt: tableQuizPrompt(table, step),
    options: [for (final value in values) Option('$value')],
    answer: values.indexOf(answer),
    topic: tableTopic(table),
  );
}

/// The mixed quiz for a level, as a subject the session screen can run.
Subject mixedTablesSubject() => Subject(
  id: 'tables_mixed',
  name: S.tablesMixed,
  emoji: '✖️',
  color: const Color(0xFF1E88E5),
  character: BuddyCharacter.lulu,
  build: mixedTableQuestions,
  starSubjectId: 'maths',
);

/// A quiz on one table, as a subject the session screen can run.
///
/// The id is unique per table only so the title can name the table. The score
/// still goes to Maths through [Subject.starSubjectId].
Subject timesTableSubject(int table) => Subject(
  id: 'tables_$table',
  name: S.tableOf(table),
  emoji: '✖️',
  color: const Color(0xFF1E88E5),
  character: BuddyCharacter.lulu,
  build: (_) => tableQuestions(table),
  starSubjectId: 'maths',
);
