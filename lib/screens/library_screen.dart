import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/readings.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'reader_screen.dart';

/// The poems-and-stories library: ten poems and ten stories for each age
/// group, in English and Gujarati.
///
/// A child picks Poems or Stories, picks an age group, then taps a title to
/// open the reader. A tick shows which ones have already been finished, so
/// there is always a next one to look forward to.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late Level _level = Progress.instance.level;
  ReadingKind _kind = ReadingKind.poem;
  bool _greeted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _greeted) return;
      _greeted = true;
      Speech.instance.speak(S.libraryPrompt);
    });
  }

  /// The ten poems or stories for the chosen age group.
  List<Reading> get _items => readingsFor(_level, _kind);

  /// The story picked for this week at the chosen age group.
  Reading get _weekly => weeklyStory(_level);

  Future<void> _pickLevel(Level level) async {
    if (level == _level) return;
    setState(() => _level = level);
    await Progress.instance.setLevel(level);
    await Speech.instance.speak(S.levelSpeech(level));
  }

  Future<void> _pickKind(ReadingKind kind) async {
    if (kind == _kind) return;
    setState(() => _kind = kind);
    await Speech.instance.speak(
      kind == ReadingKind.poem ? S.poemsLabel : S.storiesLabel,
    );
  }

  Future<void> _open(int index) async {
    final items = _items;
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(readings: items, index: index),
      ),
    );
    if (!mounted) return;
    // A reading may have been finished, so the ticks and the count changed.
    setState(() {});
  }

  /// Opens the weekly story in the stories list, so Previous and Next keep
  /// working from there.
  Future<void> _openWeekly() async {
    final stories = storiesFor(_level);
    final story = _weekly;
    final index = stories.indexWhere((reading) => reading.id == story.id);
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ReaderScreen(readings: stories, index: index < 0 ? 0 : index),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    final read = items.where((r) => Progress.instance.isRead(r.id)).length;

    return KidScaffold(
      title: S.libraryTitle,
      mood: SceneMood.meadow,
      maxWidth: 900,
      child: Column(
        children: [
          _header(read, items.length),
          _kindSwitch(),
          _levelChips(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) return _weeklyCard();
                final reading = items[index - 1];
                return PopIn(
                  delay: index * 0.03,
                  rise: 10,
                  duration: const Duration(milliseconds: 420),
                  child: _ReadingTile(
                    reading: reading,
                    number: index,
                    read: Progress.instance.isRead(reading.id),
                    onTap: () => _open(index - 1),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(int read, int total) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: ChunkyCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        depth: 4,
        child: Row(
          children: [
            const Text('📚', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.libraryBody,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: KidColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _pill(
                        read >= total && total > 0
                            ? S.allReadingsDone
                            : S.readingProgress(read, total),
                      ),
                      _pill(S.agesLine(_level)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: KidColors.notice,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KidColors.panelEdge, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: KidColors.warmInk,
        ),
      ),
    );
  }

  /// The story of the week, a fixed entry point that changes every Monday.
  Widget _weeklyCard() {
    final story = _weekly;
    final read = Progress.instance.isRead(story.id);
    final ink = KidColors.readableOn(KidColors.blue);

    return Semantics(
      button: true,
      label: '${S.weeklyStory}, ${story.title(S.language)}',
      onTap: _openWeekly,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: _openWeekly,
          scale: 0.98,
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
            decoration: BoxDecoration(
              gradient: KidColors.faceGradient(KidColors.blue),
              borderRadius: BorderRadius.circular(KidColors.radius),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: KidColors.lift(KidColors.blue, depth: 4),
            ),
            child: Row(
              children: [
                EmojiBadge(
                  emoji: story.emoji,
                  size: 46,
                  emojiSize: 26,
                  background: KidColors.notice,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.weeklyStory,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        story.title(S.language),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        read ? S.weeklyStoryDone : S.weeklyStoryBody,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, size: 26, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Poems on the left, stories on the right, like a two-page book.
  Widget _kindSwitch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
      child: Row(
        children: [
          for (final kind in ReadingKind.values) ...[
            Expanded(
              child: Semantics(
                button: true,
                selected: _kind == kind,
                label: kind == ReadingKind.poem ? S.poemsLabel : S.storiesLabel,
                child: ExcludeSemantics(
                  child: Pressable(
                    onTap: () => _pickKind(kind),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: KidColors.faceGradient(
                          _kind == kind
                              ? KidColors.orange
                              : KidColors.lockedTop,
                        ),
                        borderRadius: BorderRadius.circular(KidColors.radius),
                        border: Border.all(
                          color: _kind == kind
                              ? Colors.white.withValues(alpha: 0.5)
                              : KidColors.cardBorder,
                          width: 2,
                        ),
                        boxShadow: KidColors.lift(
                          _kind == kind
                              ? KidColors.orange
                              : KidColors.lockedBottom,
                          depth: 4,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            kind == ReadingKind.poem ? '📜' : '📖',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              kind == ReadingKind.poem
                                  ? S.poemsLabel
                                  : S.storiesLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: _kind == kind
                                    ? KidColors.readableOn(KidColors.orange)
                                    : KidColors.inkSoft,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (kind != ReadingKind.values.last) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  Widget _levelChips() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          for (final level in Level.values) ...[
            Expanded(
              child: _PickChip(
                emoji: level.emoji,
                label: S.levelLabel(level),
                selected: _level == level,
                onTap: () => _pickLevel(level),
              ),
            ),
            if (level != Level.values.last) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// A small rounded choice chip used for the age groups.
class _PickChip extends StatelessWidget {
  const _PickChip({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.95,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
            decoration: BoxDecoration(
              color: selected ? KidColors.okSoft : KidColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? KidColors.okEdge : KidColors.cardBorder,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(emoji, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: selected ? KidColors.okInk : KidColors.inkSoft,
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

/// One poem or story in the list, with a tick once it has been finished.
class _ReadingTile extends StatelessWidget {
  const _ReadingTile({
    required this.reading,
    required this.number,
    required this.read,
    required this.onTap,
  });

  final Reading reading;
  final int number;
  final bool read;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = reading.title(S.language);
    final kind = S.readingKindName(reading.kind);

    return Semantics(
      button: true,
      label: read ? '$title, $kind, ${S.readBadge}' : '$title, $kind',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.98,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
            decoration: BoxDecoration(
              color: KidColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KidColors.cardBorder, width: 2),
              boxShadow: KidColors.lift(KidColors.card, depth: 4),
            ),
            child: Row(
              children: [
                EmojiBadge(
                  emoji: reading.emoji,
                  size: 46,
                  emojiSize: 26,
                  background: KidColors.notice,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                          color: KidColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '$kind $number',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KidColors.inkSoft,
                            ),
                          ),
                          if (read)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: KidColors.okSoft,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: KidColors.okEdge,
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: KidColors.okInk,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    S.readBadge,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: KidColors.okInk,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 26,
                  color: KidColors.inkSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
