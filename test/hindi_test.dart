import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/content_language.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/questions/keep_english.dart';
import 'package:body_buddies/data/questions/translations_hi.dart';
import 'package:body_buddies/data/readings.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/parent_screen.dart';

/// Hindi is the third language: the interface, the questions and the maths
/// helpers are translated, while poems and stories stay in English until a
/// teacher writes Hindi lines by hand.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
  });

  final latin = RegExp('[A-Za-z]');
  final devanagari = RegExp(r'[\u0900-\u097F]');

  /// Maths makes some prompts at runtime with a number inside. Those cannot be
  /// in a lookup table; `content_language.dart` writes the Hindi version.
  final generatedMaths = RegExp(
    r'^(What number comes (after|before)|What comes next\?|'
    r'What is double|What is half of|What is \d+ rounded)',
  );

  /// Names and phonics fragments that are the same in every language.
  const sameInBoth = {'K2', 'b', 'c', 'ch', 'wh', 'becose'};

  group('Hindi content', () {
    test('every fixed question and answer has a Hindi version', () {
      final missing = <String>{};
      for (final subject in allSubjects) {
        // The English subject is about English letters, sounds and spelling.
        if (subject.id == 'english') continue;
        for (final level in Level.values) {
          for (final question in subject.build(level)) {
            final texts = [
              question.prompt,
              for (final option in question.options) option.label,
              if (question.topic != null) question.topic!,
            ];
            for (final text in texts) {
              if (!latin.hasMatch(text)) continue;
              if (generatedMaths.hasMatch(text)) continue;
              if (sameInBoth.contains(text)) continue;
              if (!hiContent.containsKey(text)) {
                missing.add('${subject.id}: $text');
              }
            }
          }
        }
      }
      expect(
        missing,
        isEmpty,
        reason: 'These need an entry in translations_hi.dart: $missing',
      );
    });

    test('no Hindi entry is left blank or as English', () {
      final untranslated = <String>[];
      for (final entry in hiContent.entries) {
        // A letter, a sound pair or a note name is the answer itself, so it is
        // deliberately left in English. See keep_english.dart.
        if (isKeptInEnglish(entry.key)) continue;
        if (entry.value.trim().isEmpty) {
          untranslated.add('${entry.key} is blank');
          continue;
        }
        if (entry.value == entry.key) {
          untranslated.add('${entry.key} was not translated');
          continue;
        }
        if (!devanagari.hasMatch(entry.value) &&
            !sameInBoth.contains(entry.key)) {
          untranslated.add('${entry.key} has no Hindi letters: ${entry.value}');
        }
      }
      expect(untranslated, isEmpty, reason: untranslated.join('\n'));
    });

    test('the chosen language picks the Hindi question text', () {
      const english = 'How many days are in a week?';
      expect(contentTextFor(AppLanguage.english, english), english);
      final hindi = contentTextFor(AppLanguage.hindi, english);
      expect(hindi, isNot(english));
      expect(devanagari.hasMatch(hindi), isTrue);
      // Gujarati and Hindi are different answers, not one shared translation.
      expect(hindi, isNot(contentTextFor(AppLanguage.gujarati, english)));
    });

    test('a missing Hindi translation falls back to English', () {
      expect(
        contentTextFor(AppLanguage.hindi, 'Zzyzx not a real question'),
        'Zzyzx not a real question',
      );
    });

    test('maths prompts with a number are written in Hindi', () async {
      await Progress.instance.setLanguage(AppLanguage.hindi);
      addTearDown(() => Progress.instance.setLanguage(AppLanguage.english));

      for (final text in [
        mathsDouble(4),
        mathsHalf(10),
        mathsAfter(7),
        mathsBefore(7),
        mathsRoundTen(34),
        mathsNext('2, 4, 6, ?'),
        tableLine(2, 3),
        tableQuizPrompt(2, 3),
      ]) {
        expect(devanagari.hasMatch(text), isTrue, reason: text);
      }
      expect(mathsDouble(4), contains('4'));
      expect(tableLine(2, 3), contains('6'));
      expect(contentTextFor(AppLanguage.hindi, 'Table of 7'), '7 का पहाड़ा');
    });

    test('the interface has Hindi words, not just the questions', () async {
      await Progress.instance.setLanguage(AppLanguage.hindi);
      addTearDown(() => Progress.instance.setLanguage(AppLanguage.english));

      expect(S.okay, isNot('Okay'));
      expect(devanagari.hasMatch(S.okay), isTrue);
      expect(devanagari.hasMatch(S.appTitle), isTrue);
      expect(devanagari.hasMatch(S.levelLabel(Level.little)), isTrue);
      expect(devanagari.hasMatch(S.subjectName(allSubjects.first)), isTrue);
    });

    test('poems and stories stay in English until Hindi is written', () {
      for (final reading in allReadings) {
        expect(reading.title(AppLanguage.hindi), reading.titleEn);
        expect(reading.lines(AppLanguage.hindi), reading.linesEn);
        expect(reading.moral(AppLanguage.hindi), reading.moralEn);
      }
    });

    test('the language has its own code, voice and label', () {
      expect(AppLanguage.hindi.code, 'hi');
      expect(AppLanguage.hindi.ttsLocale, 'hi-IN');
      expect(AppLanguage.hindi.label, 'हिन्दी');
    });
  });

  group('language chips', () {
    testWidgets('a grown-up can pick Hindi in Settings', (tester) async {
      // A tall surface keeps every Settings card on screen, so no scrolling
      // finder can fail and dump the whole tree.
      tester.view.physicalSize = const Size(411, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      addTearDown(() => Progress.instance.setLanguage(AppLanguage.english));

      await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Settings'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('English'), findsOneWidget);
      expect(find.text('ગુજરાતી'), findsOneWidget);
      expect(find.text('हिन्दी'), findsOneWidget);

      await tester.tap(find.text('हिन्दी'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(Progress.instance.language, AppLanguage.hindi);
      // The tab itself is now in Hindi.
      expect(
        find.text(Strings(AppLanguage.hindi).languageLabel),
        findsOneWidget,
      );
      expect(
        find.text(Strings(AppLanguage.english).languageLabel),
        findsNothing,
      );
    });
  });
}
