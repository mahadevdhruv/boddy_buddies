import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/session_questions.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/widgets/body_outline.dart';

/// Checks the content in lib/data/subjects.dart.
/// Run with: flutter test
void main() {
  test('every subject has 20 or more questions', () {
    for (final subject in allSubjects) {
      final questions = <String>{};
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          questions.add(questionKey(question));
        }
      }
      expect(
        questions.length,
        greaterThanOrEqualTo(20),
        reason: '${subject.name} should have 20 or more different questions',
      );
    }
  });

  test('every level has enough questions for a 7 question session', () {
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        final questions = subject.build(level).map(questionKey).toSet();
        expect(
          questions.length,
          greaterThanOrEqualTo(7),
          reason: '${subject.name} needs at least 7 ${level.label} questions',
        );
      }
    }
  });

  test('every question has a valid answer', () {
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          final where =
              '${subject.name} / ${level.label}: "${question.prompt}"';
          expect(question.prompt.trim(), isNotEmpty, reason: where);

          if (question.isBody) {
            expect(
              bodyRegions.containsKey(question.bodyTarget),
              isTrue,
              reason: '$where points at an unknown body part',
            );
            continue;
          }

          expect(
            question.options.length,
            greaterThanOrEqualTo(2),
            reason: where,
          );
          expect(
            question.answer,
            inInclusiveRange(0, question.options.length - 1),
            reason: '$where has an answer index outside its options',
          );
          final labels = question.options.map((option) => option.label).toSet();
          expect(
            labels.length,
            question.options.length,
            reason: '$where has two options with the same label',
          );
          for (final option in question.options) {
            expect(option.label.trim(), isNotEmpty, reason: where);
          }
        }
      }
    }
  });

  test('no question offers more than four answers', () {
    // Little shows only three cards, so the extra wrong choices are dropped.
    // A question with five or more would make that level look different from
    // the others.
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          if (question.isBody) continue;
          expect(
            question.options.length,
            lessThanOrEqualTo(4),
            reason: '${subject.name} / ${level.label}: "${question.prompt}"',
          );
        }
      }
    }
  });

  test('working lines stay free of words, so no translation is needed', () {
    final letters = RegExp(r'[A-Za-z\u0A80-\u0AFF]');
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          final line = question.explanation;
          if (line == null) continue;
          expect(
            letters.hasMatch(line),
            isFalse,
            reason:
                '${subject.name} / ${level.label}: "$line" needs a '
                'translation entry',
          );
        }
      }
    }
  });

  test('every subject uses one of the app buddies', () {
    for (final subject in allSubjects) {
      expect(BuddyCharacter.values, contains(subject.character));
    }
  });

  test('each subject has a guide, and only the picture subject shares one', () {
    // There are more subjects than friends, so Pictures deliberately travels
    // with Tiko, who already leads Reasoning: both are about looking closely
    // and spotting what fits.
    final byGuide = <BuddyCharacter, List<String>>{};
    for (final subject in allSubjects) {
      byGuide.putIfAbsent(subject.character, () => []).add(subject.id);
    }
    final shared = {
      for (final entry in byGuide.entries)
        if (entry.value.length > 1) entry.key: entry.value..sort(),
    };
    expect(shared, {
      BuddyCharacter.tiko: ['pictures', 'reasoning'],
    });
  });

  test('there are fourteen subjects across the curriculum', () {
    final ids = allSubjects.map((subject) => subject.id).toSet();
    expect(ids, {
      'maths',
      'english',
      'gk',
      'reasoning',
      'pictures',
      'science',
      'coding',
      'music',
      'geography',
      'environment',
      'culture',
      'history',
      'computers',
      'country',
    });
  });
}
