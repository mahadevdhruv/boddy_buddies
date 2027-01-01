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
import 'table_learn_screen.dart';

/// Every times table for the child's level, plus one mixed quiz.
///
/// A child picks one table, learns its ten lines, then takes a short quiz on
/// just that table. The tables themselves live in `lib/data/tables.dart`.
class TablesScreen extends StatefulWidget {
  const TablesScreen({super.key, required this.level});

  final Level level;

  @override
  State<TablesScreen> createState() => _TablesScreenState();
}

class _TablesScreenState extends State<TablesScreen> {
  late final List<int> _tables = tablesFor(widget.level);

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

  Future<void> _openTable(int table) async {
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TableLearnScreen(table: table, level: widget.level),
      ),
    );
    // A finished quiz marks the table learned, so the grid is redrawn.
    if (mounted) setState(() {});
  }

  Future<void> _startMixed() async {
    if (await _timeIsUp()) return;
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            SessionScreen(subject: mixedTablesSubject(), level: widget.level),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final accent = KidColors.subjectColor('maths');
    final done = Progress.instance.tablesDoneCount(_tables);
    return KidScaffold(
      title: '✖️  ${S.timesTables}',
      mood: SceneMood.meadow,
      tint: accent,
      maxWidth: 760,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          PopIn(child: _header(accent, done)),
          const SizedBox(height: 18),
          KidSectionTitle(text: S.tablesPrompt, emoji: '✖️', color: accent),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 150,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.98,
            ),
            itemCount: _tables.length,
            itemBuilder: (context, index) {
              final table = _tables[index];
              return PopIn(
                delay: (index * 0.015).clamp(0.0, 0.3),
                child: _TableCard(
                  table: table,
                  color: accent,
                  done: Progress.instance.isTableDone(table),
                  best: Progress.instance.bestTableStars(table),
                  onTap: () => _openTable(table),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _header(Color accent, int done) {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        children: [
          Row(
            children: [
              EmojiBadge(emoji: '✖️', size: 64, emojiSize: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.timesTables,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: KidColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.timesTablesBody,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: KidColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      done == 0
                          ? S.tableCount(_tables.length)
                          : S.tablesLearnedCount(done, _tables.length),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: done == _tables.length
                            ? KidColors.okInk
                            : KidColors.warmInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            S.tablesMixedBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            label: S.tablesMixed,
            icon: Icons.shuffle_rounded,
            color: accent,
            onTap: _startMixed,
          ),
        ],
      ),
    );
  }
}

/// One table in the grid: a big number, with the range it covers.
///
/// Once its quiz is finished the card shows a tick and the best score, so a
/// child can see at a glance which tables are done.
class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.table,
    required this.color,
    required this.done,
    required this.best,
    required this.onTap,
  });

  final int table;
  final Color color;
  final bool done;
  final int best;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = KidColors.readableOn(color);
    return Semantics(
      button: true,
      label: done
          ? '${S.tableOf(table)}. ${S.tableLearned}. ${S.tableBest(best)}'
          : S.tableOf(table),
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2,
              ),
              boxShadow: KidColors.lift(color, depth: 5),
            ),
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$table',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 38,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        done ? S.tableBest(best) : S.tableRange,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ink.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
                if (done)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: KidColors.okSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: KidColors.okEdge, width: 2),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: KidColors.okInk,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
