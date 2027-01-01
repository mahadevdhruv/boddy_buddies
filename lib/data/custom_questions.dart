import 'dart:convert';

import 'models.dart';
import 'progress.dart';

/// The most questions a grown-up can keep, so the saved list stays small.
const int maxCustomQuestions = 100;

/// The longest prompt, option and hint a question may have. The limits keep a
/// question readable on a phone and on a printed sheet.
const int maxCustomPromptLength = 120;
const int maxCustomOptionLength = 40;
const int maxCustomHintLength = 80;

/// What is wrong with a question a grown-up is writing.
///
/// The data layer returns an id, never a sentence, so the form can show the
/// message in the app's language.
enum CustomQuestionIssue {
  emptyPrompt,
  longPrompt,
  fewOptions,
  tooManyOptions,
  emptyOption,
  longOption,
  duplicateOptions,
  longHint,
  tooManyQuestions,
}

/// One question a grown-up wrote themselves.
///
/// It is always English text: the app's question translations are written by
/// hand for the built-in content, and a parent's own words are not translated.
/// The question is still read aloud, in English, whatever the app language is.
class CustomQuestion {
  const CustomQuestion({
    required this.id,
    required this.subjectId,
    required this.level,
    required this.prompt,
    required this.options,
    required this.answer,
    this.hint,
  });

  final String id;
  final String subjectId;
  final Level level;
  final String prompt;
  final List<String> options;

  /// Index of the right option in [options].
  final int answer;

  /// An optional nudge shown after the first gentle miss. It is never spoken
  /// before the child has tried, and it must not give the answer away.
  final String? hint;

  /// The same question in the shape the session screen already understands.
  ///
  /// [Question.englishOnly] is set so the translation pipeline never touches
  /// a parent's words.
  Question toQuestion() => Question(
    prompt: prompt,
    options: [for (final option in options) Option(option)],
    answer: answer,
    hint: (hint == null || hint!.trim().isEmpty) ? null : hint!.trim(),
    englishOnly: true,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'subject': subjectId,
    'level': level.name,
    'prompt': prompt,
    'options': options,
    'answer': answer,
    if (hint != null && hint!.trim().isNotEmpty) 'hint': hint!.trim(),
  };

  /// Reads one saved question, or null when it is malformed.
  ///
  /// Anything that would break a session (a missing prompt, fewer than two
  /// options, an answer index outside the list) is rejected here rather than
  /// being repaired into a question the grown-up did not write.
  static CustomQuestion? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final subjectId = value['subject'];
    final prompt = value['prompt'];
    final options = value['options'];
    final answer = value['answer'];
    if (id is! String || id.isEmpty) return null;
    if (subjectId is! String || subjectId.isEmpty) return null;
    if (prompt is! String || prompt.trim().isEmpty) return null;
    if (options is! List || options.length < 2 || options.length > 4) {
      return null;
    }
    if (answer is! int || answer < 0 || answer >= options.length) return null;
    final words = options.whereType<String>().toList();
    if (words.length != options.length) return null;
    if (words.any((word) => word.trim().isEmpty)) return null;
    final hint = value['hint'];

    return CustomQuestion(
      id: id,
      subjectId: subjectId,
      level: Level.fromName(
        value['level'] is String ? value['level'] as String : null,
      ),
      prompt: prompt.trim(),
      options: [for (final word in words) word.trim()],
      answer: answer,
      hint: hint is String && hint.trim().isNotEmpty ? hint.trim() : null,
    );
  }

  /// Every problem with this question, in a stable order. Empty means it is
  /// ready to save.
  List<CustomQuestionIssue> get issues {
    final problems = <CustomQuestionIssue>[];
    final cleanPrompt = prompt.trim();
    if (cleanPrompt.isEmpty) {
      problems.add(CustomQuestionIssue.emptyPrompt);
    } else if (cleanPrompt.length > maxCustomPromptLength) {
      problems.add(CustomQuestionIssue.longPrompt);
    }
    if (options.length < 2) {
      problems.add(CustomQuestionIssue.fewOptions);
    } else if (options.length > 4) {
      problems.add(CustomQuestionIssue.tooManyOptions);
    }
    final seen = <String>{};
    for (final option in options) {
      final clean = option.trim();
      if (clean.isEmpty) {
        problems.add(CustomQuestionIssue.emptyOption);
        continue;
      }
      if (clean.length > maxCustomOptionLength) {
        problems.add(CustomQuestionIssue.longOption);
      }
      if (!seen.add(clean.toLowerCase())) {
        problems.add(CustomQuestionIssue.duplicateOptions);
      }
    }
    if ((hint ?? '').trim().length > maxCustomHintLength) {
      problems.add(CustomQuestionIssue.longHint);
    }
    if (answer < 0 || answer >= options.length) {
      problems.add(CustomQuestionIssue.fewOptions);
    }
    return problems;
  }

  bool get isValid => issues.isEmpty;
}

/// Reads and writes the grown-up's own questions.
///
/// They live as one JSON string under `custom_questions`, so a backup and a
/// restore carry them like any other setting. Nothing leaves the phone.
class CustomQuestions {
  CustomQuestions._();

  static final CustomQuestions instance = CustomQuestions._();

  /// Every saved question, oldest first. A broken saved value returns an empty
  /// list rather than crashing a session.
  List<CustomQuestion> get all => decode(Progress.instance.customQuestionsJson);

  /// The questions written for one subject and level, ready to join a session.
  List<CustomQuestion> forSubject(String subjectId, Level level) => [
    for (final question in all)
      if (question.subjectId == subjectId && question.level == level) question,
  ];

  Future<void> add(CustomQuestion question) async {
    final list = all;
    if (list.length >= maxCustomQuestions) return;
    await save([...list, question]);
  }

  Future<void> update(CustomQuestion question) async {
    await save([
      for (final saved in all)
        if (saved.id == question.id) question else saved,
    ]);
  }

  Future<void> remove(String id) async {
    await save([
      for (final saved in all)
        if (saved.id != id) saved,
    ]);
  }

  Future<void> save(List<CustomQuestion> questions) =>
      Progress.instance.setCustomQuestionsJson(encode(questions));

  /// A stable-enough id for a new question. It only has to be unique on this
  /// phone, because the list never leaves it.
  static String newId() => 'cq_${DateTime.now().microsecondsSinceEpoch}';

  static String encode(List<CustomQuestion> questions) =>
      jsonEncode([for (final question in questions) question.toJson()]);

  /// Reads a saved JSON string. A value that is not a list, or a question that
  /// is malformed, is skipped so one bad entry never hides the rest.
  static List<CustomQuestion> decode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [for (final entry in decoded) ?CustomQuestion.fromJson(entry)];
    } catch (_) {
      return const [];
    }
  }
}
