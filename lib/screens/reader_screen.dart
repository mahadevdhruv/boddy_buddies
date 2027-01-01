import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/readings.dart';
import '../data/speech.dart';
import '../data/story_quiz.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'session_screen.dart';

/// Reads one poem or story out loud, one line at a time.
///
/// The line being spoken is highlighted and scrolled into view, so a child who
/// is learning to read can follow the words. Tapping any line starts from that
/// line, and the same reading is always available in both languages with the
/// toggle in the top bar.
///
/// A reading counts as finished only when the last line has been read, which
/// earns the tick in the library.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.readings,
    required this.index,
    this.badgeLabel,
  });

  /// The list the child is reading through, so Previous and Next work without
  /// coming back to the library.
  final List<Reading> readings;

  /// Which reading in [readings] is open.
  final int index;

  /// Replaces the age pill under the title.
  ///
  /// An island story episode belongs to the island, not to one age group, so
  /// the world map passes the island story label instead of "Ages 3 to 5".
  final String? badgeLabel;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final Stopwatch _clock = Stopwatch();
  final ScrollController _scroll = ScrollController();

  late int _index = widget.index;
  late AppLanguage _language = Progress.instance.language;

  /// The line being spoken, or -1 when nothing is being read.
  int _line = -1;
  bool _speaking = false;

  /// Bedtime mode: dim the screen and read the whole poem/story aloud.
  bool _bedtime = false;

  /// One key per line, so the reader can scroll to the line being spoken.
  List<GlobalKey> _lineKeys = [];

  Reading get _reading => widget.readings[_index];

  @override
  void initState() {
    super.initState();
    _clock.start();
    _lineKeys = _keysFor(_reading);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _sayTitle();
    });
  }

  @override
  void dispose() {
    Speech.instance.stop();
    // Reading is play time too, so the daily limit stays honest.
    _clock.stop();
    Progress.instance.addPlaySeconds(_clock.elapsed.inSeconds);
    _scroll.dispose();
    super.dispose();
  }

  List<GlobalKey> _keysFor(Reading reading) => [
    for (var i = 0; i < reading.lineCount; i++) GlobalKey(),
  ];

  /// Says what the reading is called, in the language being shown.
  Future<void> _sayTitle() async {
    final reading = _reading;
    final title = reading.title(_language);
    await Speech.instance.speakContent(
      '${S.readingKindName(reading.kind)}. $title. ${S.tapLineHint}',
    );
  }

  /// Stops the voice and clears the highlight.
  Future<void> _stop() async {
    await Speech.instance.stop();
    if (!mounted) return;
    if (_speaking || _line != -1) {
      setState(() {
        _speaking = false;
        _line = -1;
      });
    }
  }

  /// Reads from [from] to the end of the reading.
  Future<void> _start({int from = 0}) async {
    final lines = _reading.lines(_language);
    if (lines.isEmpty) return;
    final start = from.clamp(0, lines.length - 1);
    setState(() {
      _speaking = true;
      _line = start;
    });
    await Speech.instance.speakLines(
      lines,
      startAt: start,
      onLine: (i) {
        if (!mounted) return;
        setState(() => _line = i);
        _scrollTo(i);
      },
      onDone: _finished,
    );
  }

  /// The last line has been read: give the tick the first time round.
  Future<void> _finished() async {
    if (!mounted) return;
    setState(() {
      _speaking = false;
      _line = -1;
    });
    final first = await Progress.instance.markRead(_reading.id);
    if (!mounted) return;
    setState(() {});
    if (!first) return;
    // A story with questions invites the child to answer them; a poem simply
    // says well done.
    await Speech.instance.speak(
      hasStoryQuiz(_reading) ? S.storyQuizSpeech : S.finishedReading,
    );
  }

  /// Opens the three story questions as a bonus-only session.
  Future<void> _openQuiz() async {
    await _stop();
    if (!mounted) return;
    final reading = _reading;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SessionScreen(
          subject: storySubject(reading),
          level: reading.level,
          questions: storyQuizQuestions(reading),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  /// Tapping a line reads from there, or stops if that line is already being
  /// read, so the same tap always does something useful.
  Future<void> _tapLine(int i) async {
    if (_speaking && _line == i) {
      await _stop();
      return;
    }
    await Speech.instance.stop();
    if (!mounted) return;
    await _start(from: i);
  }

  void _scrollTo(int i) {
    if (i < 0 || i >= _lineKeys.length) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lineContext = _lineKeys[i].currentContext;
      if (lineContext == null) return;
      Scrollable.ensureVisible(
        lineContext,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOut,
        alignment: 0.35,
      );
    });
  }

  Future<void> _toggleLanguage() async {
    await _stop();
    if (!mounted) return;
    setState(() {
      _language = _otherLanguage;
      _line = -1;
      _lineKeys = _keysFor(_reading);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _sayTitle();
  }

  Future<void> _toggleBedtime() async {
    if (_bedtime) {
      await _stop();
      if (!mounted) return;
      setState(() => _bedtime = false);
      return;
    }
    setState(() => _bedtime = true);
    if (!_speaking) {
      await _start(from: 0);
    }
  }

  Future<void> _move(int delta) async {
    final next = _index + delta;
    if (next < 0 || next >= widget.readings.length) return;
    await _stop();
    if (!mounted) return;
    setState(() {
      _index = next;
      _line = -1;
      _lineKeys = _keysFor(_reading);
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    await _sayTitle();
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;
    final lines = reading.lines(_language);
    final read = Progress.instance.isRead(reading.id);

    final scaffold = KidScaffold(
      title: S.readingKindName(reading.kind),
      mood: SceneMood.meadow,
      maxWidth: 900,
      actions: [
        RoundChunkyButton(
          icon: _bedtime ? Icons.bedtime_rounded : Icons.bedtime_outlined,
          tooltip: S.bedtimeLabel,
          onTap: _toggleBedtime,
          color: KidColors.purple,
          size: 40,
        ),
        RoundChunkyButton(
          icon: Icons.translate_rounded,
          tooltip: '${S.readLanguageHint}: ${_otherLanguage.label}',
          onTap: _toggleLanguage,
          color: KidColors.purple,
          size: 40,
        ),
      ],
      child: Column(
        children: [
          _header(reading, read),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    Padding(
                      key: _lineKeys[i],
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _LineTile(
                        text: lines[i],
                        number: i + 1,
                        active: _line == i,
                        onTap: () => _tapLine(i),
                      ),
                    ),
                  if (reading.moral(_language).trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    _moral(reading),
                  ],
                  if (read && hasStoryQuiz(reading)) ...[
                    const SizedBox(height: 10),
                    _quizCard(reading),
                  ],
                ],
              ),
            ),
          ),
          _controls(),
        ],
      ),
    );
    return Stack(
      children: [
        scaffold,
        if (_bedtime)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(color: Colors.black.withValues(alpha: 0.45)),
            ),
          ),
      ],
    );
  }

  /// The language the "read in ..." button switches to.
  ///
  /// Readings are written by hand in English and Gujarati. Hindi falls back to
  /// the English words, so from Hindi the button offers the written Gujarati
  /// version; from English or Gujarati it offers English.
  AppLanguage get _otherLanguage => _language == AppLanguage.gujarati
      ? AppLanguage.english
      : AppLanguage.gujarati;

  Widget _header(Reading reading, bool read) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: ChunkyCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        depth: 4,
        child: Row(
          children: [
            EmojiBadge(
              emoji: reading.emoji,
              size: 48,
              emojiSize: 26,
              background: KidColors.notice,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reading.title(_language),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: KidColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _pill(widget.badgeLabel ?? S.agesLine(reading.level)),
                      if (read) _readPill(),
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

  Widget _readPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: KidColors.okSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KidColors.okEdge, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 14, color: KidColors.okInk),
          const SizedBox(width: 2),
          Text(
            S.readBadge,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: KidColors.okInk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _moral(Reading reading) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: KidColors.okSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KidColors.okEdge, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.moralHeading,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: KidColors.okInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  reading.moral(_language),
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: KidColors.okInk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The invitation to answer three questions, shown once the story is read.
  Widget _quizCard(Reading reading) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: KidColors.notice,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: KidColors.panelEdge, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('📖', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.storyQuiz,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: KidColors.warmInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.storyQuizBody,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: KidColors.warmInk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            label: S.storyQuizButton,
            icon: Icons.quiz_rounded,
            color: KidColors.purple,
            expand: true,
            onTap: _openQuiz,
          ),
        ],
      ),
    );
  }

  Widget _controls() {
    final canPrev = _index > 0;
    final canNext = _index < widget.readings.length - 1;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
        child: Row(
          children: [
            _navButton(
              icon: Icons.chevron_left_rounded,
              tooltip: S.previousReading,
              enabled: canPrev,
              onTap: () => _move(-1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ChunkyButton(
                label: _speaking ? S.stopButton : S.listenButton,
                icon: _speaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                color: _speaking ? KidColors.pink : KidColors.green,
                expand: true,
                onTap: _speaking ? () => _stop() : () => _start(),
              ),
            ),
            const SizedBox(width: 10),
            _navButton(
              icon: Icons.chevron_right_rounded,
              tooltip: S.nextReading,
              enabled: canNext,
              onTap: () => _move(1),
            ),
          ],
        ),
      ),
    );
  }

  /// A Previous or Next button that fades out at either end of the list.
  Widget _navButton({
    required IconData icon,
    required String tooltip,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: RoundChunkyButton(
          icon: icon,
          tooltip: tooltip,
          onTap: onTap,
          color: enabled ? KidColors.teal : KidColors.lockedBottom,
          size: 46,
        ),
      ),
    );
  }
}

/// One line of a poem or story. The line being read glows green and shows a
/// little speaker, so the words and the voice always match.
class _LineTile extends StatelessWidget {
  const _LineTile({
    required this.text,
    required this.number,
    required this.active,
    required this.onTap,
  });

  final String text;
  final int number;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: text,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.99,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.fromLTRB(10, 9, 12, 9),
            decoration: BoxDecoration(
              color: active ? KidColors.okSoft : KidColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: active ? KidColors.okEdge : KidColors.cardBorder,
                width: 2,
              ),
              boxShadow: active ? KidColors.soft : null,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? KidColors.okEdge : KidColors.notice,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: active
                          ? KidColors.readableOn(KidColors.okEdge)
                          : KidColors.warmInk,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.35,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                      color: active ? KidColors.okInk : KidColors.ink,
                    ),
                  ),
                ),
                if (active) ...[
                  const SizedBox(width: 6),
                  Icon(
                    Icons.volume_up_rounded,
                    size: 18,
                    color: KidColors.okInk,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
