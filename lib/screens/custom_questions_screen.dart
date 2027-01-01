import 'package:flutter/material.dart';

import '../data/custom_questions.dart';
import '../data/models.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';

/// The grown-up's own questions: a short list with add, edit and delete.
///
/// It lives behind the parent gate, under Grown-ups > Settings. Every question
/// belongs to one subject and level, so a session only meets questions written
/// for the child's level. The list is stored on the phone and travels in a
/// backup.
class CustomQuestionsScreen extends StatefulWidget {
  const CustomQuestionsScreen({super.key});

  @override
  State<CustomQuestionsScreen> createState() => _CustomQuestionsScreenState();
}

class _CustomQuestionsScreenState extends State<CustomQuestionsScreen> {
  List<CustomQuestion> get _questions => CustomQuestions.instance.all;

  Future<void> _openForm([CustomQuestion? question]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _QuestionFormScreen(question: question),
      ),
    );
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _delete(CustomQuestion question) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(S.deleteQuestionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(S.deleteQuestion),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await CustomQuestions.instance.remove(question.id);
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.questionDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final questions = _questions;
    final full = questions.length >= maxCustomQuestions;
    return KidScaffold(
      title: S.yourQuestions,
      mood: SceneMood.day,
      tint: KidColors.orange,
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          ChunkyCard(
            color: KidColors.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.yourQuestionsBody,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                    color: KidColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  S.yourQuestionsCount(questions.length),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                ChunkyButton(
                  label: S.addQuestion,
                  icon: Icons.add_rounded,
                  color: full ? KidColors.inkSoft : KidColors.orange,
                  onTap: full ? () {} : () => _openForm(),
                ),
                if (full) ...[
                  const SizedBox(height: 8),
                  Text(
                    S.questionLimitReached,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: KidColors.alertInk,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (questions.isEmpty)
            ChunkyCard(
              color: KidColors.card,
              child: Text(
                S.noCustomQuestions,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: KidColors.inkSoft,
                ),
              ),
            )
          else
            for (final question in questions) ...[
              _QuestionTile(
                question: question,
                onEdit: () => _openForm(question),
                onDelete: () => _delete(question),
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

/// One saved question in the list.
class _QuestionTile extends StatelessWidget {
  const _QuestionTile({
    required this.question,
    required this.onEdit,
    required this.onDelete,
  });

  final CustomQuestion question;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final subject = _subjectFor(question.subjectId);
    final label = subject == null
        ? question.subjectId
        : '${subject.emoji}  ${S.subjectName(subject)}';
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question.prompt,
            style: TextStyle(
              fontSize: 16,
              height: 1.25,
              fontWeight: FontWeight.w800,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$label · ${S.levelLabel(question.level)}',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: Text(S.editQuestion),
              ),
              OutlinedButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(S.deleteQuestion),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The add / edit form. It returns true when a question was saved.
class _QuestionFormScreen extends StatefulWidget {
  const _QuestionFormScreen({this.question});

  final CustomQuestion? question;

  @override
  State<_QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<_QuestionFormScreen> {
  late final TextEditingController _prompt = TextEditingController(
    text: widget.question?.prompt ?? '',
  );
  late final TextEditingController _hint = TextEditingController(
    text: widget.question?.hint ?? '',
  );
  late final List<TextEditingController> _options = [
    for (final option in widget.question?.options ?? const ['', ''])
      TextEditingController(text: option),
  ];
  late Subject _subject =
      _subjectFor(widget.question?.subjectId ?? '') ?? allSubjects.first;
  late Level _level = widget.question?.level ?? Level.little;
  late int _answer = widget.question?.answer ?? 0;
  List<CustomQuestionIssue> _issues = const [];

  bool get _editing => widget.question != null;

  @override
  void dispose() {
    _prompt.dispose();
    _hint.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  void _addOption() {
    if (_options.length >= 4) return;
    setState(() => _options.add(TextEditingController()));
  }

  void _removeOption(int index) {
    if (_options.length <= 2) return;
    final removed = _options[index];
    setState(() {
      _options.removeAt(index);
      if (_answer >= _options.length) _answer = _options.length - 1;
      if (_answer > index) _answer--;
    });
    // The field still uses the controller for this frame, so it is disposed
    // once the rebuilt form no longer shows it.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  Future<void> _save() async {
    final question = CustomQuestion(
      id: widget.question?.id ?? CustomQuestions.newId(),
      subjectId: _subject.id,
      level: _level,
      prompt: _prompt.text.trim(),
      options: [for (final option in _options) option.text.trim()],
      answer: _answer,
      hint: _hint.text.trim(),
    );
    final issues = question.issues;
    if (issues.isNotEmpty) {
      setState(() => _issues = issues);
      return;
    }
    if (!_editing &&
        CustomQuestions.instance.all.length >= maxCustomQuestions) {
      setState(() => _issues = const [CustomQuestionIssue.tooManyQuestions]);
      return;
    }
    if (_editing) {
      await CustomQuestions.instance.update(question);
    } else {
      await CustomQuestions.instance.add(question);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.questionSaved)));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return KidScaffold(
      title: _editing ? S.editQuestion : S.newQuestion,
      mood: SceneMood.day,
      tint: KidColors.orange,
      maxWidth: 720,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          ChunkyCard(
            color: KidColors.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(S.questionSubjectLabel),
                DropdownButton<Subject>(
                  value: _subject,
                  isExpanded: true,
                  items: [
                    for (final subject in allSubjects)
                      DropdownMenuItem(
                        value: subject,
                        child: Text(
                          '${subject.emoji}  ${S.subjectName(subject)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (subject) {
                    if (subject == null) return;
                    setState(() => _subject = subject);
                  },
                ),
                const SizedBox(height: 12),
                _label(S.questionLevelLabel),
                DropdownButton<Level>(
                  value: _level,
                  isExpanded: true,
                  items: [
                    for (final level in Level.values)
                      DropdownMenuItem(
                        value: level,
                        child: Text(S.levelLabel(level)),
                      ),
                  ],
                  onChanged: (level) {
                    if (level == null) return;
                    setState(() => _level = level);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _prompt,
                  maxLength: maxCustomPromptLength,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: S.questionPromptLabel,
                    helperText: S.questionPromptHelp,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ChunkyCard(
            color: KidColors.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label(S.questionCorrectLabel),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _options.length; i++)
                      ChoiceChip(
                        selected: _answer == i,
                        label: Text(S.questionOptionLabel(i + 1)),
                        onSelected: (_) => setState(() => _answer = i),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _options.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _options[i],
                          maxLength: maxCustomOptionLength,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: S.questionOptionLabel(i + 1),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      if (_options.length > 2)
                        IconButton(
                          onPressed: () => _removeOption(i),
                          tooltip: S.deleteQuestion,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                if (_options.length < 4)
                  OutlinedButton.icon(
                    onPressed: _addOption,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(S.addAnswer),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ChunkyCard(
            color: KidColors.card,
            child: TextField(
              controller: _hint,
              maxLength: maxCustomHintLength,
              maxLines: 2,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: S.questionHintLabel,
                helperText: S.questionHintHelp,
                helperMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (_issues.isNotEmpty) ...[
            const SizedBox(height: 16),
            ChunkyCard(
              color: KidColors.notice,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final issue in _issues)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: KidColors.alertInk,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _issueText(issue),
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: KidColors.alertInk,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(S.saveQuestion),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: KidColors.ink,
      ),
    ),
  );
}

String _issueText(CustomQuestionIssue issue) => switch (issue) {
  CustomQuestionIssue.emptyPrompt => S.questionNeedsPrompt,
  CustomQuestionIssue.longPrompt => S.questionPromptTooLong,
  CustomQuestionIssue.fewOptions => S.questionNeedsTwoOptions,
  CustomQuestionIssue.tooManyOptions => S.questionTooManyOptions,
  CustomQuestionIssue.emptyOption => S.questionOptionEmpty,
  CustomQuestionIssue.longOption => S.questionOptionTooLong,
  CustomQuestionIssue.duplicateOptions => S.questionOptionsSame,
  CustomQuestionIssue.longHint => S.questionHintTooLong,
  CustomQuestionIssue.tooManyQuestions => S.questionLimitReached,
};

Subject? _subjectFor(String id) {
  for (final subject in allSubjects) {
    if (subject.id == id) return subject;
  }
  return null;
}
