import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/tables.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'session_screen.dart';

/// One times table, one line at a time.
///
/// The ten lines are shown together so a child can see the pattern, and each
/// line is spoken when tapped. "Quiz me" then asks seven questions on this same
/// table, so learning and testing stay together.
class TableLearnScreen extends StatefulWidget {
  const TableLearnScreen({super.key, required this.table, required this.level});

  final int table;
  final Level level;

  @override
  State<TableLearnScreen> createState() => _TableLearnScreenState();
}

class _TableLearnScreenState extends State<TableLearnScreen> {
  late final List<TableFact> _rows = tableRows(widget.table);

  /// The line being spoken, so it can glow while the child listens.
  int? _active;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _introduce());
  }

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  Future<void> _introduce() async {
    await Speech.instance.configure();
    await Speech.instance.speakAs(
      BuddyCharacter.lulu,
      S.tableLearnSpeech(widget.table),
    );
  }

  Future<void> _speakRow(TableFact fact) async {
    setState(() => _active = fact.step);
    await Speech.instance.speakLines(
      [fact.lineText],
      as: BuddyCharacter.lulu,
      onDone: () {
        if (mounted) setState(() => _active = null);
      },
    );
  }

  /// Friendly stop when today's play time is used up.
  Future<bool> _timeIsUp() async {
    if (!Progress.instance.timeIsUp) return false;
    await Speech.instance.speak(S.timeUpSpeech);
    if (!mounted) return true;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(S.timeUpBanner)));
    return true;
  }

  Future<void> _quiz() async {
    if (await _timeIsUp()) return;
    await Speech.instance.stop();
    if (!mounted) return;
    var stars = 0;
    var finished = false;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          subject: timesTableSubject(widget.table),
          level: widget.level,
          onFinished: (value) {
            stars = value;
            finished = true;
          },
        ),
      ),
    );
    if (!mounted || !finished) return;
    await Progress.instance.recordTableResult(widget.table, stars);
    if (!mounted) return;
    setState(() {});
    await _offerNext();
  }

  /// After a finished quiz, offer the next table so a child can keep going
  /// without walking back to the grid. The last table points back instead.
  Future<void> _offerNext() async {
    final tables = tablesFor(widget.level);
    final index = tables.indexOf(widget.table);
    final next = index >= 0 && index + 1 < tables.length
        ? tables[index + 1]
        : null;
    await Speech.instance.speakAs(BuddyCharacter.lulu, S.tableDoneSpeech);
    if (!mounted) return;
    final goNext = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.tableDoneTitle(widget.table)),
        content: Text(next == null ? S.tablesAllDone : S.tableDoneBody(next)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(next == null ? S.okay : S.tableBackToAll),
          ),
          if (next != null)
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(S.tableNext),
            ),
        ],
      ),
    );
    if (goNext != true || next == null || !mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TableLearnScreen(table: next, level: widget.level),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = KidColors.subjectColor('maths');
    return KidScaffold(
      title: '✖️  ${S.tableOf(widget.table)}',
      mood: SceneMood.meadow,
      tint: accent,
      maxWidth: 700,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Column(
              children: [
                Text(
                  S.tablesLearnBody,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: KidColors.inkSoft,
                  ),
                ),
                if (Progress.instance.isTableDone(widget.table)) ...[
                  const SizedBox(height: 6),
                  _LearnedBadge(
                    best: Progress.instance.bestTableStars(widget.table),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              itemCount: _rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final fact = _rows[index];
                return _FactRow(
                  fact: fact,
                  active: _active == fact.step,
                  color: accent,
                  onTap: () => _speakRow(fact),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: ChunkyButton(
              label: S.tablesQuizMe,
              icon: Icons.quiz_rounded,
              color: accent,
              expand: true,
              onTap: _quiz,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small "Learned • Best 6/7" badge under the learn screen's title.
class _LearnedBadge extends StatelessWidget {
  const _LearnedBadge({required this.best});

  final int best;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: KidColors.okSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KidColors.okEdge, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('✅', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '${S.tableLearned}  •  ${S.tableBest(best)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: KidColors.okInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One line of the table: "2 × 3 = 6", tapped to hear it.
class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.fact,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final TableFact fact;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: fact.lineText,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: ChunkyCard(
            color: active ? KidColors.notice : KidColors.card,
            borderColor: active ? color : null,
            padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
            depth: 4,
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      fact.display,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: KidColors.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  active
                      ? Icons.volume_up_rounded
                      : Icons.play_circle_outline_rounded,
                  color: active ? KidColors.warmInk : color,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
