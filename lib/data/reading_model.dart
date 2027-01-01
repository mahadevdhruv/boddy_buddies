import 'models.dart';

/// The two kinds of reading in the library.
enum ReadingKind { poem, story }

/// One comprehension question about a story.
///
/// A story is read for pleasure first, so its questions are asked only after
/// the child has finished it, and only for stories. The words are written in
/// English here and translated through `translations_gu.dart`, like every other
/// question in the app. Poems have none: a rhyme is felt, not tested.
class ReadingQuestion {
  const ReadingQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
  });

  final String prompt;
  final List<String> options;

  /// Index of the right answer in [options].
  final int answer;
}

/// A short builder for one story question, so the content files stay readable.
ReadingQuestion ask(String prompt, List<String> options, int answer) =>
    ReadingQuestion(prompt: prompt, options: options, answer: answer);

/// One poem or story for one age group.
///
/// The words are written by hand in both languages, not translated by a
/// machine. A rhyme and a rhythm do not survive translation, so a poem keeps
/// its own Gujarati version instead of a word-for-word copy.
///
/// [lines] is split by line (a poem) or by short sentence (a story), because
/// the reader speaks and highlights one line at a time. Keeping the two lists
/// the same length means every line has a matching line in the other language.
class Reading {
  const Reading({
    required this.id,
    required this.kind,
    required this.level,
    required this.emoji,
    required this.titleEn,
    required this.titleGu,
    required this.linesEn,
    required this.linesGu,
    required this.moralEn,
    required this.moralGu,
    this.questions = const [],
  });

  /// A stable id saved on the phone, so "already read" survives updates.
  final String id;
  final ReadingKind kind;
  final Level level;
  final String emoji;

  final String titleEn;
  final String titleGu;
  final List<String> linesEn;
  final List<String> linesGu;

  /// The one-line lesson shown under the words and spoken at the end.
  final String moralEn;
  final String moralGu;

  /// Three questions about the story, asked after it has been read.
  ///
  /// Empty for poems and for any story that has not been given questions yet.
  final List<ReadingQuestion> questions;

  /// The title in the chosen language.
  ///
  /// Hindi has no hand-written version yet: a machine translation of a rhyme
  /// would lose its music, so Hindi readers get the English words until a
  /// teacher writes Hindi lines. Gujarati is written by hand in the content
  /// files.
  String title(AppLanguage language) =>
      language == AppLanguage.gujarati ? titleGu : titleEn;

  List<String> lines(AppLanguage language) =>
      language == AppLanguage.gujarati ? linesGu : linesEn;

  String moral(AppLanguage language) =>
      language == AppLanguage.gujarati ? moralGu : moralEn;

  /// The number of lines, used for "line 2 of 6" and for progress.
  int get lineCount => linesEn.length;
}

/// A short builder that keeps the content files easy to read.
Reading poem(
  String id,
  Level level,
  String emoji,
  String titleEn,
  String titleGu,
  List<String> linesEn,
  List<String> linesGu,
  String moralEn,
  String moralGu,
) => Reading(
  id: id,
  kind: ReadingKind.poem,
  level: level,
  emoji: emoji,
  titleEn: titleEn,
  titleGu: titleGu,
  linesEn: linesEn,
  linesGu: linesGu,
  moralEn: moralEn,
  moralGu: moralGu,
);

/// The story builder, the same shape as [poem] but with a different kind.
///
/// [questions] are the three comprehension questions asked after the story.
Reading story(
  String id,
  Level level,
  String emoji,
  String titleEn,
  String titleGu,
  List<String> linesEn,
  List<String> linesGu,
  String moralEn,
  String moralGu, {
  List<ReadingQuestion> questions = const [],
}) => Reading(
  id: id,
  kind: ReadingKind.story,
  level: level,
  emoji: emoji,
  titleEn: titleEn,
  titleGu: titleGu,
  linesEn: linesEn,
  linesGu: linesGu,
  moralEn: moralEn,
  moralGu: moralGu,
  questions: questions,
);
