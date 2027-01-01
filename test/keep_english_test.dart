import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/content_language.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/questions/keep_english.dart';
import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/questions/translations_hi.dart';
import 'package:body_buddies/data/subjects.dart';

/// Guards the answers that must never be translated.
///
/// A machine pass once turned the music note "Do" into "કરો" (the verb "do
/// it") and "करना" (to do), the phonics pair "ch" into "चौधरी" (a surname) and
/// the letter "I" into "मैं" (the pronoun), so a child was asked to pick a
/// music note and shown the word KARO.
void main() {
  test('a letter, a sound pair and a note name stay in English', () {
    for (final token in keepInEnglish) {
      for (final language in [AppLanguage.gujarati, AppLanguage.hindi]) {
        expect(
          contentTextFor(language, token),
          token,
          reason: '$token must not be translated into ${language.name}',
        );
      }
    }
  });

  test('the translation tables agree with the protected answers', () {
    for (final token in keepInEnglish) {
      expect(
        guContent[token],
        anyOf(isNull, token),
        reason: 'the Gujarati table would show a word for "$token"',
      );
      expect(
        hiContent[token],
        anyOf(isNull, token),
        reason: 'the Hindi table would show a word for "$token"',
      );
    }
  });

  test('ordinary short words are still translated', () {
    expect(contentTextFor(AppLanguage.gujarati, 'Hen'), 'મરઘી');
    expect(contentTextFor(AppLanguage.hindi, 'Hen'), 'मुर्गी');
    expect(contentTextFor(AppLanguage.gujarati, 'Even'), 'સમ');
    expect(contentTextFor(AppLanguage.hindi, 'Even'), 'सम');
    expect(contentTextFor(AppLanguage.gujarati, 'Maps'), 'નકશા');
    expect(contentTextFor(AppLanguage.hindi, 'Maps'), 'नक्शे');
  });

  test('the music questions read as music, not as a written memo', () {
    const prompt = 'Which is a music note name?';
    expect(contentTextFor(AppLanguage.gujarati, prompt), contains('સૂર'));
    expect(
      contentTextFor(AppLanguage.gujarati, prompt),
      isNot(contains('નોંધ')),
    );
    expect(contentTextFor(AppLanguage.hindi, prompt), contains('सुर'));
    expect(
      contentTextFor(AppLanguage.hindi, prompt),
      isNot(contains('नोट का नाम')),
    );

    const after = 'Which note comes after do?';
    expect(contentTextFor(AppLanguage.gujarati, after), contains('Do'));
    expect(contentTextFor(AppLanguage.hindi, after), contains('Do'));
  });

  test('no answer card shows a blue square labelled Rectangle', () {
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        for (final question in subject.build(level)) {
          for (final option in question.options) {
            if (option.emoji == '🟦') {
              expect(
                option.label,
                'Blue square',
                reason:
                    '${subject.name} / ${level.label}: a blue square is '
                    'not a rectangle',
              );
            }
          }
        }
      }
    }
  });
}
