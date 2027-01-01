import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/content_language.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/questions/keep_english.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/subjects.dart';

/// Checks that choosing Gujarati changes the questions and answers, not just
/// the buttons, and that the English subject keeps its own words.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
  });

  final latin = RegExp('[A-Za-z]');
  final gujarati = RegExp(r'[\u0A80-\u0AFF]');

  /// Maths makes some prompts at runtime with a number inside. Those cannot be
  /// in a lookup table; `content_language.dart` writes both versions instead.
  final generatedMaths = RegExp(
    r'^(What number comes (after|before)|What comes next\?|'
    r'What is double|What is half of|What is \d+ rounded)',
  );

  /// Names that are written the same in Gujarati and English.
  const sameInBoth = {'K2'};

  test('every fixed question and answer has a Gujarati version', () {
    final missing = <String>{};
    for (final subject in allSubjects) {
      // The English subject is about English letters, sounds and spelling, so
      // it deliberately stays in English (see Question.englishOnly).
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
            if (!guContent.containsKey(text)) {
              missing.add('${subject.id}: $text');
            }
          }
        }
      }
    }
    expect(
      missing,
      isEmpty,
      reason: 'These need an entry in translations_gu.dart: $missing',
    );
  });

  test('no Gujarati entry is left blank or as English', () {
    for (final entry in guContent.entries) {
      // A letter, a sound pair or a note name is the answer itself, so it is
      // deliberately left in English. See keep_english.dart.
      if (isKeptInEnglish(entry.key)) continue;
      expect(entry.value.trim(), isNotEmpty, reason: entry.key);
      expect(
        entry.value,
        isNot(entry.key),
        reason: '${entry.key} was not translated',
      );
      expect(
        gujarati.hasMatch(entry.value),
        isTrue,
        reason: '${entry.key} has no Gujarati letters: ${entry.value}',
      );
    }
  });

  test('the chosen language picks the question text', () {
    expect(
      contentTextFor(AppLanguage.english, 'How many days are in a week?'),
      'How many days are in a week?',
    );
    final translated = contentTextFor(
      AppLanguage.gujarati,
      'How many days are in a week?',
    );
    expect(translated, isNot('How many days are in a week?'));
    expect(gujarati.hasMatch(translated), isTrue);
  });

  test('a missing translation falls back to English', () {
    expect(
      contentTextFor(AppLanguage.gujarati, 'Zzyzx not a real question'),
      'Zzyzx not a real question',
    );
  });

  test('the English subject keeps English words in Gujarati mode', () async {
    await Progress.instance.setLanguage(AppLanguage.gujarati);
    final english = allSubjects.firstWhere(
      (subject) => subject.id == 'english',
    );
    final questions = english.build(Level.middle);

    expect(questions, isNotEmpty);
    for (final question in questions) {
      expect(question.englishOnly, isTrue, reason: question.prompt);
      expect(question.promptText, question.prompt);
      for (final option in question.options) {
        expect(question.optionText(option), option.label);
      }
    }
  });

  test('other subjects show Gujarati questions and answers', () async {
    await Progress.instance.setLanguage(AppLanguage.gujarati);
    final gk = allSubjects.firstWhere((subject) => subject.id == 'gk');
    final questions = gk.build(Level.little);

    final shown = questions.firstWhere(
      (question) => latin.hasMatch(question.prompt),
    );
    expect(shown.promptText, isNot(shown.prompt));
    expect(gujarati.hasMatch(shown.promptText), isTrue);

    final withOptions = questions.firstWhere(
      (question) =>
          question.options.any((option) => latin.hasMatch(option.label)),
    );
    final option = withOptions.options.firstWhere(
      (option) => latin.hasMatch(option.label),
    );
    expect(withOptions.optionText(option), isNot(option.label));
    expect(gujarati.hasMatch(withOptions.optionText(option)), isTrue);
  });

  test('maths prompts with a number are written in both languages', () async {
    expect(mathsDouble(4), 'What is double 4?');
    expect(mathsHalf(10), 'What is half of 10?');
    expect(mathsAfter(7), 'What number comes after 7?');
    expect(mathsBefore(7), 'What number comes before 7?');
    expect(mathsRoundTen(34), 'What is 34 rounded to the nearest ten?');
    expect(mathsNext('2, 4, 6, ?'), 'What comes next? 2, 4, 6, ?');

    await Progress.instance.setLanguage(AppLanguage.gujarati);
    for (final text in [
      mathsDouble(4),
      mathsHalf(10),
      mathsAfter(7),
      mathsBefore(7),
      mathsRoundTen(34),
      mathsNext('2, 4, 6, ?'),
    ]) {
      expect(gujarati.hasMatch(text), isTrue, reason: text);
    }
  });
}
