import 'dart:math';

import '../models.dart';

/// Small helpers for writing question lists.
///
/// Every question is one line, so a subject file stays easy to read and a
/// grown-up can check the answers quickly. The correct answer is shuffled into
/// place when the app starts, so it is never always the first button.
///
/// The wrong answers are listed by the content author, so they are always
/// close enough to make the child think.

final Random _rnd = Random();

/// A question with word answers.
///
/// ```dart
/// q('What is 2 + 2?', '4', ['3', '5', '6'], topic: 'Adding numbers'),
/// ```
Question q(
  String prompt,
  String answer,
  List<String> others, {
  String? visual,
  String? topic,
  String? explanation,
  String? hint,
}) {
  final options = <Option>[Option(answer)];
  for (final other in others) {
    options.add(Option(other));
  }
  options.shuffle(_rnd);
  return Question(
    prompt: prompt,
    options: options,
    answer: options.indexWhere((option) => option.label == answer),
    visual: visual,
    topic: topic,
    explanation: explanation,
    hint: hint,
  );
}

/// A question with picture answers, written as (emoji, word) pairs.
///
/// ```dart
/// qi('Which shape is round?', ('🔴', 'Circle'), [
///   ('🟥', 'Square'),
///   ('🔺', 'Triangle'),
///   ('⭐', 'Star'),
/// ], topic: 'Shapes'),
/// ```
Question qi(
  String prompt,
  (String, String) answer,
  List<(String, String)> others, {
  String? visual,
  String? topic,
  String? explanation,
  String? hint,
}) {
  Option build((String, String) pair) => Option(pair.$2, emoji: pair.$1);
  final options = <Option>[build(answer)];
  for (final other in others) {
    options.add(build(other));
  }
  options.shuffle(_rnd);
  return Question(
    prompt: prompt,
    options: options,
    answer: options.indexWhere((option) => option.label == answer.$2),
    visual: visual,
    topic: topic,
    explanation: explanation,
    hint: hint,
  );
}

/// A question whose answer cards show only the picture, never the word.
///
/// Used by Picture Play so a child who cannot read yet can answer by looking.
/// The word is still kept for TalkBack and the grown-ups dashboard, and it is
/// translated like any other label; it is just not drawn on the card.
///
/// ```dart
/// qip('Tap the animal', ('🐶', 'Dog'), [
///   ('🍎', 'Apple'),
///   ('🚗', 'Car'),
/// ], topic: 'Pictures'),
/// ```
Question qip(
  String prompt,
  (String, String) answer,
  List<(String, String)> others, {
  String? visual,
  String? topic,
  String? explanation,
  String? hint,
}) {
  Option build((String, String) pair) => Option(pair.$2, emoji: pair.$1);
  final options = <Option>[build(answer)];
  for (final other in others) {
    options.add(build(other));
  }
  options.shuffle(_rnd);
  return Question(
    prompt: prompt,
    options: options,
    answer: options.indexWhere((option) => option.label == answer.$2),
    visual: visual,
    topic: topic,
    explanation: explanation,
    hint: hint,
    picturesOnly: true,
  );
}

/// A "tap the body part" question. The outline is drawn by
/// `lib/widgets/body_outline.dart`, and [bodyTarget] is one of its regions.
Question qb(String prompt, String bodyTarget, {String? hint}) =>
    Question(prompt: prompt, answer: 0, bodyTarget: bodyTarget, hint: hint);
