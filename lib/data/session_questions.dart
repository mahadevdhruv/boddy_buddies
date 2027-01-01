import 'custom_questions.dart';
import 'models.dart';

/// How many questions one learning session asks. This is a learning rule, not
/// a preference: it never changes when a grown-up adds their own questions.
const int questionsPerSession = 7;

/// How many of the grown-up's own questions may join one session.
///
/// The rest stay the app's checked content, so a session still teaches the
/// subject even when a parent has written only one or two questions.
const int maxCustomPerSession = 2;

/// What makes one question different from another.
///
/// Picture Play asks one short prompt ("Tap the same picture") many times and
/// changes the pictures instead, so counting prompts alone would call forty
/// different questions a handful. The pictures, the right answer and the other
/// cards are part of the question, so the key is the prompt plus everything a
/// child actually sees. Two identical questions still collapse to one.
String questionKey(Question question) {
  final options = [for (final option in question.options) option.label]..sort();
  return [
    question.prompt,
    question.visual ?? '',
    question.bodyTarget ?? '',
    question.isBody || question.options.isEmpty
        ? ''
        : question.options[question.answer].label,
    ...options,
  ].join('|');
}

/// Everything a session, Teach Milo or a worksheet may draw from for one
/// subject and level: the app's questions plus at most two of the grown-up's
/// own, shuffled together.
///
/// A question is never repeated, because some subjects build the same one in
/// more than one place. A *prompt* may repeat when the pictures differ, which
/// is exactly how Picture Play works. The list is longer than a session, so the
/// caller can take what it needs (seven for a session, ten for a sheet).
List<Question> questionPool(Subject subject, Level level) {
  final custom = [
    for (final question in CustomQuestions.instance.forSubject(
      subject.id,
      level,
    ))
      question.toQuestion(),
  ]..shuffle();

  // List.of makes a growable copy, because some subject lists are const.
  final builtIn = List.of(subject.build(level))..shuffle();

  final seen = <String>{};
  final pool = <Question>[];

  final kept = custom.take(maxCustomPerSession).toList();
  for (final question in kept) {
    if (seen.add(questionKey(question))) pool.add(question);
  }

  // The grown-up's own wording wins over a built-in with the same prompt, so a
  // parent never meets their question and a lookalike in one session.
  final customPrompts = {for (final question in kept) question.prompt};
  for (final question in builtIn) {
    if (customPrompts.contains(question.prompt)) continue;
    if (seen.add(questionKey(question))) pool.add(question);
  }
  return pool;
}

/// One session's questions: exactly [questionsPerSession] where the subject
/// has enough content, with at most [maxCustomPerSession] from the grown-up.
List<Question> sessionQuestions(Subject subject, Level level) =>
    questionPool(subject, level).take(questionsPerSession).toList();
