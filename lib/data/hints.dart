import 'content_language.dart';
import 'models.dart';
import 'strings.dart';

/// A gentle nudge for [question], in the language the child is reading.
///
/// Hints are built from the question the child is already looking at, so no
/// extra translation is needed:
///
/// * a body question points at the outline;
/// * a number answer is compared with the other numbers on the cards
///   ("The answer is bigger than 5");
/// * a word answer gives its first letter ("The answer starts with B").
///
/// A question can still carry its own [Question.hint] when the automatic one
/// would be confusing; that line is translated through the same table as the
/// question. A hint is only ever shown after a first gentle miss, so it never
/// spoils a fair first try.
String hintFor(Question question) {
  final written = question.hint;
  if (written != null && written.trim().isNotEmpty) {
    return question.englishOnly ? written : contentText(written);
  }

  // A picture-only answer has no useful first letter: the child is looking at
  // the pictures, not reading the words. Point back at the pictures instead.
  if (question.picturesOnly) return S.hintLookAtPictures;

  if (question.isBody) return S.hintBody;

  final answer = question.optionText(question.options[question.answer]).trim();
  if (answer.isEmpty) return S.hintListen;

  // Numbers: point at the nearest card that is clearly on the other side.
  final numbers = <int>[];
  for (final option in question.options) {
    final value = int.tryParse(question.optionText(option).trim());
    if (value != null && !numbers.contains(value)) numbers.add(value);
  }
  final target = int.tryParse(answer);
  if (target != null && numbers.length >= 2) {
    int? lower;
    int? higher;
    for (final number in numbers) {
      if (number < target && (lower == null || number > lower)) {
        lower = number;
      }
      if (number > target && (higher == null || number < higher)) {
        higher = number;
      }
    }
    if (lower != null) return S.hintBiggerThan(lower);
    if (higher != null) return S.hintSmallerThan(higher);
  }

  // A one or two letter answer would be given away by its first letter.
  if (answer.runes.length < 3) return S.hintListen;

  final first = String.fromCharCode(answer.runes.first);
  return S.hintStartsWith(first);
}
