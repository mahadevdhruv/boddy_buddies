import 'dart:math';

import 'package:flutter/material.dart';

import 'models.dart';
import 'progress.dart';
import 'strings.dart';
import 'subjects.dart';

/// Review with Milo: a short session built from the topics the child keeps
/// getting wrong.
///
/// The dashboard already remembers every wrong tap (see
/// `Progress.weakTopics`). This turns that list into practice: the trickiest
/// topics come first, then the rest of the session is filled with questions
/// from the same age group so there are always seven.
///
/// Review gives bonus stars only. It is practice, not a new subject, so it
/// never changes a subject's score.
final Random _rnd = Random();

/// How many questions a review session asks.
const int reviewLength = 7;

/// The practice round, as a subject the session screen can run.
Subject reviewSubject() => Subject(
  id: 'review',
  name: S.reviewSubjectName,
  emoji: '🔁',
  color: const Color(0xFF00897B),
  character: BuddyCharacter.milo,
  build: reviewQuestions,
  bonusOnly: true,
);

/// Seven questions for [level], weakest topics first.
///
/// Returns an empty list when nothing has gone wrong yet, so the caller can
/// hide the card instead of offering an empty round.
List<Question> reviewQuestions(Level level) {
  final weak = Progress.instance.weakTopics(max: 5);
  if (weak.isEmpty) return const [];

  final chosen = <Question>[];
  final usedPrompts = <String>{};

  // 1. The weak topics themselves, in the order the dashboard ranked them.
  for (final topic in weak) {
    final subject = _subjectFor(topic.subjectId);
    if (subject == null) continue;
    for (final question in subject.build(level)) {
      if (question.topicLabel != topic.topic) continue;
      if (!usedPrompts.add(question.prompt)) continue;
      chosen.add(question);
      break;
    }
    if (chosen.length >= reviewLength) break;
  }

  // 2. Fill the rest with questions from every subject at this level, so the
  //    round is always seven and never feels empty. The fillers are shuffled
  //    but stay after the weak topics.
  if (chosen.length < reviewLength) {
    final pool = <Question>[
      for (final subject in allSubjects)
        for (final question in subject.build(level)) question,
    ]..shuffle(_rnd);
    for (final question in pool) {
      if (chosen.length >= reviewLength) break;
      if (!usedPrompts.add(question.prompt)) continue;
      chosen.add(question);
    }
  }

  return chosen.take(reviewLength).toList();
}

Subject? _subjectFor(String id) {
  for (final subject in allSubjects) {
    if (subject.id == id) return subject;
  }
  return null;
}
