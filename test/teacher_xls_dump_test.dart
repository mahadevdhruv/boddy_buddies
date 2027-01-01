import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/content_language.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/questions/maths.dart';
import 'package:body_buddies/data/questions/seasonal.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/questions/translations_hi.dart';
import 'package:body_buddies/data/seasons.dart';
import 'package:body_buddies/data/story_quiz.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/data/tables.dart';

/// Developer tool, not a normal test: writes every question in the app to
/// `build/teacher_questions.json`, ready to be turned into one Excel workbook
/// for a teacher to check.
///
/// ```sh
/// $env:TEACHER_XLS = '1'   # PowerShell
/// flutter test test/teacher_xls_dump_test.dart
/// powershell -ExecutionPolicy Bypass -File tool/teacher_xls.ps1
/// ```
///
/// It is skipped during a normal `flutter test` run because it writes a file.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final enabled = Platform.environment['TEACHER_XLS'] == '1';

  test(
    'dump every question for teacher review',
    () async {
      SharedPreferences.setMockInitialValues({});
      await Progress.instance.load();

      final latin = RegExp('[A-Za-z]');
      bool needsTranslation(String text) => latin.hasMatch(text);

      // The words the app intentionally leaves in English because they are
      // names or letter fragments (see README, "Translating new content").
      // They read the same in every language, so they are not a gap.
      const sameInEveryLanguage = {'K2', 'b', 'becose', 'c', 'ch', 'wh'};

      String translate(
        String text,
        Map<String, String> table,
        String field,
        List<String> missing,
      ) {
        // Numbers, sums and emoji read the same in every language.
        if (!needsTranslation(text)) return text;
        if (sameInEveryLanguage.contains(text)) return text;
        final value = table[text];
        if (value == null || value.isEmpty) {
          missing.add(field);
          return 'MISSING';
        }
        return value;
      }

      String optionLabel(Option option) => option.emoji == null
          ? option.label
          : '${option.emoji} ${option.label}';

      String typeOf(Question q) {
        if (q.isBody) return 'Tap the body part';
        if (q.englishOnly) return 'English only';
        if (q.picturesOnly) return 'Picture only';
        if (q.options.any((o) => o.emoji != null)) return 'Picture choice';
        return 'Multiple choice';
      }

      String cap(String text) =>
          text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';

      final questionHeaders = <String>[
        'No.',
        'Subject / bank',
        'Level',
        'Q# in bank',
        'Question type',
        'Topic (EN)',
        'Topic (GU)',
        'Topic (HI)',
        'Prompt (EN)',
        'Prompt (GU)',
        'Prompt (HI)',
        'Picture / visual',
        'Options (EN, ★ = correct)',
        'Options (GU)',
        'Options (HI)',
        'Correct answer (EN)',
        'Correct answer (GU)',
        'Correct answer (HI)',
        'Working / explanation (EN)',
        'Working / explanation (GU)',
        'Working / explanation (HI)',
        'Hand-written hint (EN)',
        'Hand-written hint (GU)',
        'Hand-written hint (HI)',
        'Translation note',
        'Teacher check',
        'Teacher comments',
      ];

      final questionRows = <List<String>>[];
      var number = 0;

      List<String> questionRow(
        String bank,
        String level,
        String bankNumber,
        Question q, {
        String? topicEn,
        String? topicGu,
        String? topicHi,
        String? extraNote,
      }) {
        final missing = <String>[];
        final englishOnly = q.englishOnly;

        final promptEn = q.prompt;
        final promptGu = englishOnly
            ? '—'
            : translate(promptEn, guContent, 'prompt (GU)', missing);
        final promptHi = englishOnly
            ? '—'
            : translate(promptEn, hiContent, 'prompt (HI)', missing);

        final topic = topicEn ?? q.topicLabel;
        final topicGuText = englishOnly
            ? '—'
            : (topicGu ?? translate(topic, guContent, 'topic (GU)', missing));
        final topicHiText = englishOnly
            ? '—'
            : (topicHi ?? translate(topic, hiContent, 'topic (HI)', missing));

        final optionEn = <String>[];
        final optionGu = <String>[];
        final optionHi = <String>[];
        for (var i = 0; i < q.options.length; i++) {
          final option = q.options[i];
          final mark = i == q.answer ? '★ ' : '';
          optionEn.add('$mark${optionLabel(option)}');
          if (englishOnly) {
            optionGu.add('—');
            optionHi.add('—');
          } else {
            final gu = translate(
              option.label,
              guContent,
              'option ${i + 1} (GU)',
              missing,
            );
            final hi = translate(
              option.label,
              hiContent,
              'option ${i + 1} (HI)',
              missing,
            );
            optionGu.add(
              '$mark${option.emoji == null ? gu : '${option.emoji} $gu'}',
            );
            optionHi.add(
              '$mark${option.emoji == null ? hi : '${option.emoji} $hi'}',
            );
          }
        }

        String answerEn = '';
        String answerGu = '';
        String answerHi = '';
        if (q.isBody) {
          answerEn = cap(q.bodyTarget!);
          // The body target is a tap region, not a text label, so there is
          // nothing to translate. The prompt itself is translated above.
          answerGu = '—';
          answerHi = '—';
        } else if (q.options.isNotEmpty) {
          final answer = q.options[q.answer];
          answerEn = optionLabel(answer);
          answerGu = englishOnly
              ? '—'
              : translate(answer.label, guContent, 'answer (GU)', missing);
          answerHi = englishOnly
              ? '—'
              : translate(answer.label, hiContent, 'answer (HI)', missing);
        }

        final explanation = q.explanation;
        final explanationEn = explanation ?? '';
        final explanationGu = explanation == null
            ? ''
            : englishOnly
            ? '—'
            : translate(explanation, guContent, 'explanation (GU)', missing);
        final explanationHi = explanation == null
            ? ''
            : englishOnly
            ? '—'
            : translate(explanation, hiContent, 'explanation (HI)', missing);

        final hint = q.hint;
        final hintEn = hint ?? '';
        final hintGu = hint == null
            ? ''
            : englishOnly
            ? '—'
            : translate(hint, guContent, 'hint (GU)', missing);
        final hintHi = hint == null
            ? ''
            : englishOnly
            ? '—'
            : translate(hint, hiContent, 'hint (HI)', missing);

        final note = <String>[];
        if (englishOnly) {
          note.add('English only by design');
        } else if (missing.isNotEmpty) {
          note.add('Needs translation: ${missing.join(', ')}');
        }
        if (q.isBody) {
          note.add('Body target is a tap region, not a text label');
        }
        if (q.picturesOnly) {
          note.add(
            'The child sees the pictures only; the words are for TalkBack, '
            'hints and marking',
          );
        }
        if (extraNote != null && extraNote.isNotEmpty) note.add(extraNote);

        number++;
        return [
          '$number',
          bank,
          level,
          bankNumber,
          typeOf(q),
          topic,
          topicGuText,
          topicHiText,
          promptEn,
          promptGu,
          promptHi,
          q.isBody ? 'Body outline: ${cap(q.bodyTarget!)}' : (q.visual ?? ''),
          optionEn.join('\n'),
          englishOnly ? '—' : optionGu.join('\n'),
          englishOnly ? '—' : optionHi.join('\n'),
          answerEn,
          answerGu,
          answerHi,
          explanationEn,
          explanationGu,
          explanationHi,
          hintEn,
          hintGu,
          hintHi,
          note.join(' '),
          '',
          '',
        ];
      }

      // The fixed subject banks, in the same order as the home screen.
      for (final subject in allSubjects) {
        for (final level in Level.values) {
          final list = subject.id == 'maths'
              ? switch (level) {
                  Level.little => mathsLittle,
                  Level.middle => mathsMiddle,
                  Level.big => mathsBig,
                }
              : subject.build(level);
          for (var i = 0; i < list.length; i++) {
            questionRows.add(
              questionRow(subject.name, level.label, '${i + 1}', list[i]),
            );
          }
        }
      }

      final fixedCount = questionRows.length;

      // The seasonal quiz: seven questions for each of the five seasons.
      for (final season in Season.values) {
        final list = seasonalQuestions(season);
        for (var i = 0; i < list.length; i++) {
          questionRows.add(
            questionRow(
              'Seasonal: ${cap(season.name)}',
              'All',
              '${i + 1}',
              list[i],
            ),
          );
        }
      }

      final seasonalCount = questionRows.length - fixedCount;

      // Three comprehension questions after each story.
      for (final reading in storiesWithQuiz()) {
        final list = storyQuizQuestions(reading);
        for (var i = 0; i < list.length; i++) {
          questionRows.add(
            questionRow(
              'Story questions',
              reading.level.label,
              '${i + 1}',
              list[i],
              topicEn: reading.titleEn,
              topicGu: reading.titleGu.isEmpty ? 'MISSING' : reading.titleGu,
              // Hindi readers get the English title until a teacher writes one.
              topicHi: reading.titleEn,
              extraNote: reading.titleGu.isEmpty
                  ? 'Gujarati story title missing'
                  : null,
            ),
          );
        }
      }

      final storyCount = questionRows.length - fixedCount - seasonalCount;

      // Maths also builds random questions. Record one clear example of each
      // pattern in all three languages, so a teacher can check the wording.
      String topicText(String english, Map<String, String> table) {
        if (!needsTranslation(english)) return english;
        return table[english] ?? 'MISSING';
      }

      Future<List<String>> variants(String Function() text) async {
        final out = <String>[];
        for (final language in AppLanguage.values) {
          await Progress.instance.setLanguage(language);
          out.add(text());
        }
        return out;
      }

      final patternRows = <List<String>>[];
      var patternNumber = 0;

      Future<void> addPattern({
        required String name,
        required String levels,
        required String topic,
        required String Function() prompt,
        required List<String> options,
        required String answer,
        String? explanation,
        String? visual,
      }) async {
        final promptText = await variants(prompt);
        final explanationText = explanation == null
            ? const ['', '', '']
            : await variants(() => explanation);
        final notes = <String>[];
        if (needsTranslation(topic) &&
            (!guContent.containsKey(topic) || !hiContent.containsKey(topic))) {
          notes.add('Topic translation missing');
        }
        if (needsTranslation(promptText[0]) &&
            promptText[1] == promptText[0] &&
            promptText[2] == promptText[0]) {
          notes.add('Prompt translation missing (the app shows English)');
        }
        patternNumber++;
        patternRows.add([
          '$patternNumber',
          name,
          levels,
          topic,
          topicText(topic, guContent),
          topicText(topic, hiContent),
          promptText[0],
          promptText[1],
          promptText[2],
          visual ?? '',
          options.join('\n'),
          answer,
          explanationText[0],
          explanationText[1],
          explanationText[2],
          notes.join(' '),
          '',
          '',
        ]);
      }

      await addPattern(
        name: 'Counting pictures',
        levels: 'Little',
        topic: 'Counting',
        prompt: () => contentText('How many are there?'),
        options: const ['★ 3', '1', '2', '4'],
        answer: '3',
        visual: '🍎 🍎 🍎',
      );
      await addPattern(
        name: 'Adding small numbers (answer 5 or less)',
        levels: 'Little',
        topic: 'Adding numbers',
        prompt: () => '3 + 2 = ?',
        options: const ['★ 5', '4', '6', '7'],
        answer: '5',
        explanation: '3 + 2 = 5',
      );
      await addPattern(
        name: 'Which number is bigger?',
        levels: 'Little',
        topic: 'Which number is bigger',
        prompt: () => contentText('Which number is bigger?'),
        options: const ['3', '★ 7'],
        answer: '7',
      );
      await addPattern(
        name: 'Number after',
        levels: 'Little',
        topic: 'Number order',
        prompt: () => mathsAfter(7),
        options: const ['6', '★ 8', '7', '9'],
        answer: '8',
        explanation: '7 + 1 = 8',
      );
      await addPattern(
        name: 'Number before',
        levels: 'Little',
        topic: 'Number order',
        prompt: () => mathsBefore(7),
        options: const ['5', '★ 6', '7', '8'],
        answer: '6',
        explanation: '7 - 1 = 6',
      );
      await addPattern(
        name: 'Adding up to 20',
        levels: 'Middle',
        topic: 'Adding numbers',
        prompt: () => '8 + 7 = ?',
        options: const ['14', '★ 15', '16', '17'],
        answer: '15',
        explanation: '8 + 7 = 15',
      );
      await addPattern(
        name: 'Taking away within 20',
        levels: 'Middle',
        topic: 'Taking away',
        prompt: () => '15 - 4 = ?',
        options: const ['10', '★ 11', '12', '13'],
        answer: '11',
        explanation: '15 - 4 = 11',
      );
      await addPattern(
        name: 'Skip counting in twos, fives or tens',
        levels: 'Middle',
        topic: 'Skip counting',
        prompt: () => mathsNext('2, 4, 6, ?'),
        options: const ['7', '★ 8', '9', '10'],
        answer: '8',
        explanation: '2, 4, 6, 8',
      );
      await addPattern(
        name: 'Doubling',
        levels: 'Middle',
        topic: 'Doubling',
        prompt: () => mathsDouble(6),
        options: const ['10', '11', '★ 12', '13'],
        answer: '12',
        explanation: '6 + 6 = 12',
      );
      await addPattern(
        name: 'Halves of even numbers',
        levels: 'Middle',
        topic: 'Halves',
        prompt: () => mathsHalf(10),
        options: const ['4', '★ 5', '6', '10'],
        answer: '5',
        explanation: '10 ÷ 2 = 5',
      );
      await addPattern(
        name: 'Times tables up to 10 × 10',
        levels: 'Big',
        topic: 'Times tables',
        prompt: () => '3 × 4 = ?',
        options: const ['7', '9', '★ 12', '16'],
        answer: '12',
        explanation: '3 × 4 = 12',
      );
      await addPattern(
        name: 'Division that divides exactly',
        levels: 'Big',
        topic: 'Division',
        prompt: () => '12 ÷ 3 = ?',
        options: const ['3', '★ 4', '5', '6'],
        answer: '4',
        explanation: '12 ÷ 3 = 4',
      );
      await addPattern(
        name: 'Adding two-digit numbers',
        levels: 'Big',
        topic: 'Adding numbers',
        prompt: () => '23 + 14 = ?',
        options: const ['36', '★ 37', '38', '47'],
        answer: '37',
        explanation: '23 + 14 = 37',
      );
      await addPattern(
        name: 'Taking away two-digit numbers',
        levels: 'Big',
        topic: 'Taking away',
        prompt: () => '52 - 17 = ?',
        options: const ['34', '★ 35', '36', '45'],
        answer: '35',
        explanation: '52 - 17 = 35',
      );
      await addPattern(
        name: 'Rounding to the nearest ten',
        levels: 'Big',
        topic: 'Rounding',
        prompt: () => mathsRoundTen(27),
        options: const ['20', '25', '★ 30', '40'],
        answer: '30',
        explanation: '3 × 10 = 30',
      );

      // Times tables: one row per table, with all ten lines in each language.
      final tableRows = <List<String>>[];
      final tables = <int>{
        for (final level in Level.values) ...tablesFor(level),
      }.toList()..sort();
      var tableNumber = 0;
      for (final table in tables) {
        final levels = [
          for (final level in Level.values)
            if (tablesFor(level).contains(table)) level.label,
        ].join(', ');
        final lines = <String>[];
        final prompts = <String>[];
        for (final language in AppLanguage.values) {
          await Progress.instance.setLanguage(language);
          lines.add(
            [
              for (var step = 1; step <= tableSteps; step++)
                tableLine(table, step),
            ].join('\n'),
          );
          prompts.add(tableQuizPrompt(table, 3));
        }
        tableNumber++;
        tableRows.add([
          '$tableNumber',
          '$table',
          levels,
          lines[0],
          lines[1],
          lines[2],
          prompts[0],
          prompts[1],
          prompts[2],
          '${table * 3}',
          '',
          '',
        ]);
      }

      // Put the language back so a later test run is not affected.
      await Progress.instance.setLanguage(AppLanguage.english);

      final fixedTotal = fixedCount;
      final questionTotal = questionRows.length;
      bool cellHasMissing(String cell) =>
          RegExp(r'(^|\n)MISSING($|\n)').hasMatch(cell);
      final missingCount = questionRows
          .where(
            (row) => [
              6,
              7,
              9,
              10,
              13,
              14,
              16,
              17,
            ].any((index) => cellHasMissing(row[index])),
          )
          .length;
      final readMeRows = <List<String>>[
        [
          "Milo's Learning Club — teacher question review",
          'One workbook with every question in the app, for a teacher to check.',
        ],
        ['File', 'teacher_questions_for_review.xls'],
        ['Generated', DateTime.now().toIso8601String().split('.').first],
        [
          'What is inside',
          'Every fixed question for the ${allSubjects.length} subjects at '
              'Little, Middle and Big, the seasonal quiz, the story questions, '
              'the maths question patterns and the times tables.',
        ],
        [
          'How to use',
          'Read each row. Tick ✓ in Teacher check when the question, answer, '
              'options, topic and translations are correct. Write corrections '
              'in Teacher comments.',
        ],
        [
          'Translations',
          'English is the source. Gujarati and Hindi are machine made and must '
              'be checked by a teacher. MISSING means no translation is stored '
              'yet, so the app shows the English words.',
        ],
        ['Rows needing a translation', '$missingCount'],
        [
          'Finding the gaps',
          'Press Ctrl+F (Find) and search for MISSING to jump to each gap. '
              'The cells are also shown in red. Add the missing words to the '
              'translation tables, then ask the teacher to check them.',
        ],
        [
          'English only',
          'English subject questions stay in English in every language by '
              'design. Their GU and HI cells show —.',
        ],
        [
          'Pictures subject',
          'Pictures is for children who cannot read yet. The answer cards show '
              'a picture only, never a word, and the same rule applies to a '
              'Picture only row in any subject. The words in the GU and HI '
              'cells still matter: they are spoken by the phone, read by '
              'TalkBack and used by the marking. Check that each picture '
              'matches its word.',
        ],
        [
          'Hints',
          'A blank hand-written hint means the app builds a gentle hint from '
              'the answer. No teacher check is needed for that cell.',
        ],
        [
          'Correct answers',
          'The app shuffles the answer cards when it starts, so the correct '
              'answer is not always first. The ★ marks the correct option here.',
        ],
        [
          'Maths patterns',
          'Maths also builds five random questions every session. The Maths '
              'patterns sheet shows one example of each pattern in all three '
              'languages.',
        ],
        [
          'Times tables',
          'The Times tables sheet lists every table the app teaches, with all '
              'ten lines in English, Gujarati and Hindi.',
        ],
        [
          'Story titles',
          'Hindi readers get the English story title until a teacher writes a '
              'Hindi one. Gujarati titles are hand-written.',
        ],
        ['Fixed subject questions', '$fixedTotal'],
        ['Seasonal questions', '$seasonalCount'],
        ['Story questions', '$storyCount'],
        ['All questions on the Questions sheet', '$questionTotal'],
        ['Maths patterns', '${patternRows.length}'],
        ['Times tables', '${tableRows.length}'],
        [
          'Levels',
          'Little = ages 3 to 5, Middle = ages 6 to 7, Big = ages 8 to 9.',
        ],
      ];

      // A short count per subject, so a teacher can see the coverage at once.
      for (final subject in allSubjects) {
        final counts = <String>[];
        for (final level in Level.values) {
          final list = subject.id == 'maths'
              ? switch (level) {
                  Level.little => mathsLittle,
                  Level.middle => mathsMiddle,
                  Level.big => mathsBig,
                }
              : subject.build(level);
          counts.add('${list.length}');
        }
        readMeRows.add([
          'Count: ${subject.name} (Little / Middle / Big)',
          counts.join(' / '),
        ]);
      }

      final workbook = {
        'generatedAt': DateTime.now().toIso8601String(),
        'sheets': [
          {
            'name': 'Read me',
            'headers': const ['Item', 'Detail'],
            'rows': readMeRows,
            'widths': const [48, 110],
          },
          {
            'name': 'Questions',
            'headers': questionHeaders,
            'rows': questionRows,
            'widths': const [
              6,
              18,
              9,
              7,
              18,
              22,
              22,
              22,
              50,
              50,
              50,
              18,
              42,
              42,
              42,
              18,
              18,
              18,
              30,
              30,
              30,
              30,
              30,
              30,
              30,
              12,
              32,
            ],
          },
          {
            'name': 'Maths patterns',
            'headers': const [
              'No.',
              'Pattern',
              'Levels',
              'Topic (EN)',
              'Topic (GU)',
              'Topic (HI)',
              'Example prompt (EN)',
              'Example prompt (GU)',
              'Example prompt (HI)',
              'Picture / visual',
              'Example options (★ = correct)',
              'Example answer',
              'Example working (EN)',
              'Example working (GU)',
              'Example working (HI)',
              'Translation note',
              'Teacher check',
              'Teacher comments',
            ],
            'rows': patternRows,
            'widths': const [
              6,
              30,
              16,
              22,
              22,
              22,
              42,
              42,
              42,
              18,
              28,
              12,
              28,
              28,
              28,
              30,
              12,
              32,
            ],
          },
          {
            'name': 'Times tables',
            'headers': const [
              'No.',
              'Table',
              'Levels',
              'Lines (EN)',
              'Lines (GU)',
              'Lines (HI)',
              'Quiz prompt example (EN)',
              'Quiz prompt example (GU)',
              'Quiz prompt example (HI)',
              'Example answer',
              'Teacher check',
              'Teacher comments',
            ],
            'rows': tableRows,
            'widths': const [6, 8, 18, 48, 48, 48, 32, 32, 32, 14, 12, 32],
          },
        ],
      };

      Directory('build').createSync(recursive: true);
      File(
        'build/teacher_questions.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(workbook));
      // ignore: avoid_print
      print(
        'QUESTIONS $questionTotal (fixed $fixedTotal, seasonal '
        '$seasonalCount, story $storyCount) PATTERNS ${patternRows.length} '
        'TABLES ${tableRows.length}',
      );
    },
    skip: enabled
        ? false
        : 'Set TEACHER_XLS=1 to write build/teacher_questions.json',
  );
}
