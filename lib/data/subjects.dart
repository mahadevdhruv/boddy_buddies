import 'package:flutter/material.dart';

import 'models.dart';
import 'questions/coding.dart';
import 'questions/computers.dart';
import 'questions/country.dart';
import 'questions/culture.dart';
import 'questions/english.dart';
import 'questions/environment.dart';
import 'questions/geography.dart';
import 'questions/gk.dart';
import 'questions/history.dart';
import 'questions/maths.dart';
import 'questions/music.dart';
import 'questions/pictures.dart';
import 'questions/reasoning.dart';
import 'questions/science.dart';

export 'models.dart' show Option, Question, Subject;

/// The fourteen subjects and the questions for each level.
///
/// The question lists themselves live in `lib/data/questions/`, one file per
/// subject, so a grown-up can check the content without scrolling through the
/// app code. Maths also adds a few random questions every session, which is
/// why it calls [mathsSession] instead of returning a fixed list.
final allSubjects = <Subject>[
  Subject(
    id: 'maths',
    name: 'Maths',
    emoji: '🔢',
    color: const Color(0xFF1E88E5),
    character: BuddyCharacter.lulu,
    build: mathsSession,
  ),
  Subject(
    id: 'english',
    name: 'English',
    emoji: '🔤',
    color: const Color(0xFFF57C00),
    character: BuddyCharacter.bao,
    build: (level) => switch (level) {
      Level.little => englishLittle,
      Level.middle => englishMiddle,
      Level.big => englishBig,
    },
  ),
  Subject(
    id: 'gk',
    name: 'General Knowledge',
    emoji: '🌍',
    color: const Color(0xFF43A047),
    character: BuddyCharacter.ollie,
    build: (level) => switch (level) {
      Level.little => gkLittle,
      Level.middle => gkMiddle,
      Level.big => gkBig,
    },
  ),
  Subject(
    id: 'reasoning',
    name: 'Reasoning',
    emoji: '🧩',
    color: const Color(0xFF8E24AA),
    character: BuddyCharacter.tiko,
    build: (level) => switch (level) {
      Level.little => reasoningLittle,
      Level.middle => reasoningMiddle,
      Level.big => reasoningBig,
    },
  ),
  Subject(
    id: 'pictures',
    name: 'Pictures',
    emoji: '🖼️',
    color: const Color(0xFF8E24AA),
    character: BuddyCharacter.tiko,
    build: (level) => switch (level) {
      Level.little => picturesLittle,
      Level.middle => picturesMiddle,
      Level.big => picturesBig,
    },
    paperWorksheets: false,
  ),
  Subject(
    id: 'science',
    name: 'Science & Body',
    emoji: '🔬',
    color: const Color(0xFF00897B),
    character: BuddyCharacter.pip,
    build: (level) => switch (level) {
      Level.little => scienceLittle,
      Level.middle => scienceMiddle,
      Level.big => scienceBig,
    },
  ),
  Subject(
    id: 'coding',
    name: 'Coding',
    emoji: '🤖',
    color: const Color(0xFF5E35B1),
    character: BuddyCharacter.rosie,
    build: (level) => switch (level) {
      Level.little => codingLittle,
      Level.middle => codingMiddle,
      Level.big => codingBig,
    },
  ),
  Subject(
    id: 'music',
    name: 'Music',
    emoji: '🎵',
    color: const Color(0xFFD81B60),
    character: BuddyCharacter.kiki,
    build: (level) => switch (level) {
      Level.little => musicLittle,
      Level.middle => musicMiddle,
      Level.big => musicBig,
    },
  ),
  Subject(
    id: 'geography',
    name: 'Geography',
    emoji: '🗺️',
    color: const Color(0xFF00695C),
    character: BuddyCharacter.zuri,
    build: (level) => switch (level) {
      Level.little => geographyLittle,
      Level.middle => geographyMiddle,
      Level.big => geographyBig,
    },
  ),
  Subject(
    id: 'environment',
    name: 'Environment',
    emoji: '🌱',
    color: const Color(0xFF6A8E2F),
    character: BuddyCharacter.fern,
    build: (level) => switch (level) {
      Level.little => environmentLittle,
      Level.middle => environmentMiddle,
      Level.big => environmentBig,
    },
  ),
  Subject(
    id: 'culture',
    name: 'Culture',
    emoji: '🎭',
    color: const Color(0xFFB0452B),
    character: BuddyCharacter.nila,
    build: (level) => switch (level) {
      Level.little => cultureLittle,
      Level.middle => cultureMiddle,
      Level.big => cultureBig,
    },
  ),
  Subject(
    id: 'history',
    name: 'History',
    emoji: '🏺',
    color: const Color(0xFF6D4C41),
    character: BuddyCharacter.coco,
    build: (level) => switch (level) {
      Level.little => historyLittle,
      Level.middle => historyMiddle,
      Level.big => historyBig,
    },
  ),
  Subject(
    id: 'computers',
    name: 'Computers',
    emoji: '💻',
    color: const Color(0xFF37474F),
    character: BuddyCharacter.pixel,
    build: (level) => switch (level) {
      Level.little => computersLittle,
      Level.middle => computersMiddle,
      Level.big => computersBig,
    },
  ),
  Subject(
    id: 'country',
    name: 'Know your country',
    emoji: '🌏',
    color: const Color(0xFFAD1457),
    character: BuddyCharacter.milo,
    build: (level) => switch (level) {
      Level.little => countryLittle,
      Level.middle => countryMiddle,
      Level.big => countryBig,
    },
  ),
];

/// The subjects that can be printed as a paper worksheet.
///
/// Picture Play answers are pictures, and the PDF's fonts cannot draw emoji, so
/// that subject is left out of the grown-ups worksheet picker.
final worksheetSubjects = [
  for (final subject in allSubjects)
    if (subject.paperWorksheets) subject,
];

/// Stars needed across the whole app before the Challenge round opens.
const int challengeStars = 60;

/// The Challenge round is not one of the fourteen subjects and does not appear
/// on the home grid: it mixes one question from seven different subjects at the
/// hardest level, so a child who has collected a lot of stars has something
/// new to aim at. Its stars are saved as bonus stars ([Subject.bonusOnly]).
final Subject challengeSubject = Subject(
  id: 'challenge',
  name: 'Challenge',
  emoji: '🏆',
  color: const Color(0xFFF9A825),
  character: BuddyCharacter.milo,
  build: challengeSession,
  bonusOnly: true,
);

/// One question from seven different subjects, always from the hardest level.
/// Seven (not twelve) keeps a Challenge the same length as a normal session.
List<Question> challengeSession(Level level) {
  final pool = List.of(allSubjects)..shuffle();
  return [
    for (final subject in pool.take(7))
      (List.of(subject.build(Level.big))..shuffle()).first,
  ];
}
