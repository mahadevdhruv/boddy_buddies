import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/questions/coding.dart';
import 'package:body_buddies/data/questions/computers.dart';
import 'package:body_buddies/data/questions/culture.dart';
import 'package:body_buddies/data/questions/english.dart';
import 'package:body_buddies/data/questions/environment.dart';
import 'package:body_buddies/data/questions/geography.dart';
import 'package:body_buddies/data/questions/gk.dart';
import 'package:body_buddies/data/questions/history.dart';
import 'package:body_buddies/data/questions/maths.dart';
import 'package:body_buddies/data/questions/music.dart';
import 'package:body_buddies/data/questions/pictures.dart';
import 'package:body_buddies/data/questions/reasoning.dart';
import 'package:body_buddies/data/questions/science.dart';
import 'package:body_buddies/data/questions/seasonal.dart';
import 'package:body_buddies/data/seasons.dart';
import 'package:body_buddies/data/story_quiz.dart';

/// Developer tool, not a normal test: writes every English question prompt,
/// answer label and topic to `build/content_en.json` so the translation helper
/// (`tool/translate_gu.dart`) knows what to translate.
///
/// ```sh
/// $env:DUMP_CONTENT = '1'   # PowerShell
/// flutter test test/content_dump_test.dart
/// ```
///
/// It is skipped during a normal `flutter test` run because it writes a file.
void main() {
  final enabled = Platform.environment['DUMP_CONTENT'] == '1';

  test(
    'dump content',
    () {
      final all = <String, List<dynamic>>{
        'maths': [mathsLittle, mathsMiddle, mathsBig],
        'english': [englishLittle, englishMiddle, englishBig],
        'gk': [gkLittle, gkMiddle, gkBig],
        'reasoning': [reasoningLittle, reasoningMiddle, reasoningBig],
        'pictures': [picturesLittle, picturesMiddle, picturesBig],
        'science': [scienceLittle, scienceMiddle, scienceBig],
        'coding': [codingLittle, codingMiddle, codingBig],
        'music': [musicLittle, musicMiddle, musicBig],
        'geography': [geographyLittle, geographyMiddle, geographyBig],
        'environment': [environmentLittle, environmentMiddle, environmentBig],
        'culture': [cultureLittle, cultureMiddle, cultureBig],
        'history': [historyLittle, historyMiddle, historyBig],
        'computers': [computersLittle, computersMiddle, computersBig],
        'seasonal': [for (final s in Season.values) seasonalQuestions(s)],
        'story': [
          for (final reading in storiesWithQuiz()) storyQuizQuestions(reading),
        ],
      };
      final prompts = <String>{};
      final labels = <String>{};
      final topics = <String>{};
      final latin = RegExp('[A-Za-z]');

      // Numbers and emoji need no translation, so only the words are dumped.
      // Prompts with a number in the sentence are written in both languages in
      // lib/data/content_language.dart, so they are left out too.
      final generatedMaths = RegExp(
        r'^(What number comes (after|before)|What comes next\?|'
        r'What is double|What is half of|What is \d+ rounded)',
      );
      void addPrompt(String text) {
        if (!latin.hasMatch(text) || generatedMaths.hasMatch(text)) return;
        prompts.add(text);
      }

      for (final entry in all.entries) {
        for (final list in entry.value) {
          for (final q in list as List) {
            addPrompt(q.prompt as String);
            if (q.topic != null) topics.add(q.topic as String);
            for (final o in q.options as List) {
              labels.add(o.label as String);
            }
          }
        }
      }
      // Maths makes five random questions for every session. Sampling a few
      // hundred sessions catches every prompt those builders can write.
      for (var i = 0; i < 300; i++) {
        for (final level in Level.values) {
          for (final q in mathsSession(level)) {
            addPrompt(q.prompt);
            if (q.topic != null) topics.add(q.topic!);
            for (final o in q.options) {
              labels.add(o.label);
            }
          }
        }
      }
      const gameLabels = [
        'Red',
        'Blue',
        'Yellow',
        'Green',
        'Purple',
        'Orange',
        'apple',
        'banana',
        'grapes',
        'strawberry',
        'dog',
        'cat',
        'rabbit',
        'cow',
        'car',
        'bus',
        'bike',
        'train',
        'eye',
        'ear',
        'nose',
        'mouth',
        'ball',
        'teddy',
        'kite',
        'balloon',
        'rain',
        'sun',
        'snow',
        'rainbow',
        'red circle',
        'blue circle',
        'yellow circle',
        'green circle',
        'letter A',
        'letter B',
        'letters AB',
        'number 1',
        'guitar',
        'drum',
        'trumpet',
        'piano',
        'shirt',
        'trousers',
        'socks',
        'shoes',
        'carrot',
        'broccoli',
        'corn',
        'fish',
        'octopus',
        'crab',
        'lion',
        'aeroplane',
        'butterfly',
        'bird',
        'elephant',
        'scooter',
        'ship',
        'frying pan',
        'fork',
        'spoon',
        'bed',
        'Earth',
        'Moon',
        'star',
        'planet',
        'dolphin',
        'whale',
        'shark',
        'giraffe',
        'number 2',
        'number 4',
        'number 6',
        'number 3',
        'tree',
        'hat',
        'milk',
        'umbrella',
        'bicycle',
        'rocket',
        'penguin',
        'volcano',
        'castle',
        'scissors',
        'sandwich',
        'telescope',
        'microscope',
        'helicopter',
        'caterpillar',
        'compass',
        'lizard',
        'saxophone',
        'thermometer',
        'anchor',
        'mushroom',
        'waterfall',
      ];
      labels.addAll(gameLabels);
      final out = {
        'prompts': prompts.where(latin.hasMatch).toList()..sort(),
        'labels': labels.where(latin.hasMatch).toList()..sort(),
        'topics': topics.toList()..sort(),
      };
      File('build/content_en.json')
          .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(out));
      // The story titles are written by hand in both languages. Save the pairs
      // so `tool/build_translations.dart` can use the writer's Gujarati title
      // instead of a machine translation of the English one.
      final titles = <String, String>{
        for (final reading in storiesWithQuiz())
          reading.titleEn: reading.titleGu,
      };
      File(
        'build/story_titles_gu.json',
      ).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(titles));
      // ignore: avoid_print
      print(
        'PROMPTS ${out['prompts']!.length} LABELS ${out['labels']!.length}',
      );
    },
    skip: enabled ? false : 'Set DUMP_CONTENT=1 to write build/content_en.json',
  );
}
