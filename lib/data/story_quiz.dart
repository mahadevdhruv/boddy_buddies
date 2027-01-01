import 'package:flutter/material.dart';

import 'models.dart';
import 'readings.dart';
import 'strings.dart';

/// Story questions: three short comprehension questions about one story,
/// asked after the child has read it.
///
/// The quiz is practice, not a subject, so it gives bonus stars only. Its stars
/// and misses are saved under [storyQuizId] so the grown-ups dashboard can show
/// them, but they never change a subject's score.
const String storyQuizId = 'story';

/// The practice round, as a subject the session screen can run.
///
/// The session is given the questions directly (see [storyQuizQuestions]), so
/// [build] only keeps the [Subject] shape complete for a caller that asks for
/// the round without a fixed list.
Subject storySubject(Reading reading) => Subject(
  id: storyQuizId,
  name: S.storyQuizSubjectName,
  emoji: '📖',
  color: const Color(0xFF8E24AA),
  character: BuddyCharacter.milo,
  build: (_) => storyQuizQuestions(reading),
  bonusOnly: true,
);

/// The story's questions as ordinary [Question]s, ready for a session.
///
/// The prompt and answer labels are written in English in the content files and
/// translated through `translations_gu.dart`, exactly like every other
/// question. The story title is the topic, so the grown-ups dashboard can say
/// which story needs another read.
List<Question> storyQuizQuestions(Reading reading) => [
  for (final question in reading.questions)
    Question(
      prompt: question.prompt,
      options: [for (final label in question.options) Option(label)],
      answer: question.answer,
      topic: reading.titleEn,
    ),
];

/// True when the reading has questions to ask.
bool hasStoryQuiz(Reading reading) => reading.questions.isNotEmpty;

/// Every story that has questions, in library order.
List<Reading> storiesWithQuiz() => [
  for (final reading in allReadings)
    if (reading.kind == ReadingKind.story && reading.questions.isNotEmpty)
      reading,
];

/// One line per story question, for the teacher's English check.
///
/// The printable worksheets stay in English, and so does this list: a teacher
/// reads the wording and the answer before the translations are trusted.
List<String> storyQuestionLines() => [
  for (final reading in storiesWithQuiz())
    for (final question in reading.questions)
      '${reading.titleEn} | ${question.prompt} | '
          '${question.options.join(' / ')} | '
          'Answer: ${question.options[question.answer]}',
];
