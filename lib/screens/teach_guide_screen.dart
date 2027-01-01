import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/haptics.dart';
import '../data/content_language.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/session_questions.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/milo.dart';
import '../widgets/scene_background.dart';

/// Teach the guide: the chosen friend tries to answer, and the child becomes
/// the expert who corrects them. Every corrected answer earns one bonus star.
///
/// Five short rounds are played, using questions from every subject at the
/// level chosen on the home screen. Only tap questions with answer buttons are
/// used, so nothing here needs the body outline.
class TeachGuideScreen extends StatefulWidget {
  const TeachGuideScreen({super.key, this.questions});

  /// Used by tests to supply a small, known set of questions. When null the
  /// questions come from [allSubjects] at the saved level.
  final List<Question>? questions;

  @override
  State<TeachGuideScreen> createState() => _TeachGuideScreenState();
}

class _TeachGuideScreenState extends State<TeachGuideScreen> {
  static const int _rounds = 5;

  final math.Random _random = math.Random();
  final Stopwatch _clock = Stopwatch();

  List<Question> _questions = [];
  int _index = 0;
  int _guidePick = 0;
  int _misses = 0;
  int _taught = 0;
  bool _solved = false;
  bool _revealed = false;
  bool _finished = false;
  BuddyMood _mood = BuddyMood.thinking;
  String _message = '';

  /// The friend the child picked. The screen always speaks and draws as this
  /// guide, never as Milo, so a child who picked Lulu plays "Teach Lulu".
  BuddyCharacter get _guide => Progress.instance.homeBuddy;

  Question get _q => _questions[_index];

  @override
  void initState() {
    super.initState();
    _prepare();
    _clock.start();
    _start();
  }

  @override
  void dispose() {
    Speech.instance.stop();
    // Count the time spent playing, for the grown-ups dashboard.
    _clock.stop();
    Progress.instance.addPlaySeconds(_clock.elapsed.inSeconds);
    super.dispose();
  }

  /// Builds a fresh set of questions. Plain assignments only, so it can run
  /// inside setState when the child plays again.
  void _prepare() {
    final level = Progress.instance.level;
    final pool = widget.questions != null
        ? List.of(widget.questions!)
        : [
            for (final subject in allSubjects)
              for (final question in questionPool(subject, level))
                if (!question.isBody && question.options.length >= 2) question,
          ];
    _questions = (pool..shuffle(_random)).take(_rounds).toList();
    _index = 0;
    _taught = 0;
    _finished = false;
    _solved = false;
    _revealed = false;
    _misses = 0;
  }

  Future<void> _start() async {
    await Speech.instance.configure();
    if (!mounted) return;
    await _askCurrent();
  }

  /// The question is English content, so it keeps the English voice. The
  /// guide's guess uses the guide's own voice so children can hear who is
  /// talking.
  Future<void> _askCurrent() async {
    final question = _q;
    final wrong = [
      for (var i = 0; i < question.options.length; i++)
        if (i != question.answer) i,
    ];
    setState(() {
      _guidePick = wrong[_random.nextInt(wrong.length)];
      _solved = false;
      _revealed = false;
      _misses = 0;
      _mood = BuddyMood.thinking;
      _message = S.guideSays(_optionText(question.options[_guidePick]));
    });

    await Speech.instance.speakContent(question.promptText);
    if (!mounted || _solved || _index >= _questions.length) return;
    await Speech.instance.speakContent(
      S.guideGuessContent(_optionText(question.options[_guidePick])),
      as: _guide,
    );
  }

  String _optionText(Option option) {
    final emoji = option.emoji;
    final label = _q.optionText(option);
    return emoji == null ? label : '$emoji $label';
  }

  void _onOption(int i) {
    if (_solved) return;
    if (i == _q.answer) {
      _teach();
      return;
    }

    _misses++;
    // A wrong tap is never a red cross: just a gentle nudge and another look.
    setState(() {
      _mood = BuddyMood.encouraging;
      _revealed = _misses >= 2;
      if (_revealed) {
        _message = S.teachReveal;
      } else if (i == _guidePick) {
        _message = S.guideWasWrong;
      } else {
        _message = S.tryAgain;
      }
    });
    Sounds.instance.oops();
    Speech.instance.speakAs(_guide, _message);
  }

  Future<void> _teach() async {
    final learned = _optionText(_q.options[_q.answer]);
    final line = '${S.youTaughtGuide} ${S.guideKnows(learned)}';
    setState(() {
      _solved = true;
      _taught++;
      _mood = BuddyMood.cheering;
      _message = line;
    });
    // Reward the effort straight away, so leaving early never loses a star.
    await Progress.instance.addBonusStars(1);
    await Progress.instance.addTaughtGuide(1);
    Sounds.instance.cheer();
    Haptics.correct();
    await Speech.instance.speakAs(_guide, line);
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
      await Speech.instance.speakAs(
        _guide,
        '${S.teachSummary(_taught)} ${S.bonusEarned(_taught)}',
      );
      return;
    }
    setState(() => _index++);
    await _askCurrent();
  }

  Future<void> _again() async {
    setState(_prepare);
    await _askCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final accent = KidColors.orangeDeep;
    return KidScaffold(
      title: S.teachGuide,
      mood: SceneMood.sunset,
      maxWidth: 900,
      actions: [StarPill(text: '⭐ $_taught')],
      child: _finished ? _summary(accent) : _lesson(accent),
    );
  }

  Widget _lesson(Color accent) {
    final q = _q;
    return Column(
      children: [
        _header(accent),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              children: [
                _podium(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Semantics(
                    button: true,
                    label: q.promptText,
                    onTap: () => Speech.instance.speakContent(q.promptText),
                    child: ExcludeSemantics(child: _questionCard(accent, q)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _guideBubble(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _options(),
                ),
              ],
            ),
          ),
        ),
        _footer(accent),
      ],
    );
  }

  /// The guide's turn counter and a row of round lights.
  Widget _header(Color accent) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  S.guideTurn(_index + 1, _questions.length),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: KidColors.inkSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < _questions.length; i++)
                Expanded(
                  child: Container(
                    height: 9,
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    decoration: BoxDecoration(
                      color: i < _index
                          ? accent
                          : i == _index
                          ? accent.withValues(alpha: 0.55)
                          : KidColors.card.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: KidColors.cardBorder,
                        width: 1.2,
                      ),
                      boxShadow: i == _index
                          ? [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.35),
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// The guide stands on a little grassy mound in the evening light.
  Widget _podium() {
    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 10,
            child: Buddy(
              character: _guide,
              mood: _mood,
              size: 96,
              outfit: Progress.instance.miloOutfit,
            ),
          ),
          // Painted last so the guide's feet stand behind the mound.
          Positioned(
            bottom: 2,
            child: Container(
              width: 124,
              height: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [KidColors.grassLight, KidColors.grass],
                ),
                borderRadius: const BorderRadius.all(Radius.elliptical(62, 11)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    offset: Offset(0, 3),
                    blurRadius: 7,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _questionCard(Color accent, Question q) {
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      radius: 26,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 7,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, KidColors.shade(accent, -0.12)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    q.promptText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: KidColors.ink,
                    ),
                  ),
                  if (q.visual != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      q.visual!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 36),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The guide's guess, in a friendly paper speech bubble.
  Widget _guideBubble() {
    final option = _q.options[_guidePick];
    return ChunkyCard(
      color: KidColors.notice,
      depth: 4,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Buddy(character: _guide, mood: _mood, size: 38),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              S.guideSays(_optionText(option)),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: KidColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _footer(Color accent) {
    final showMessage = (_solved || _misses > 0) && _message.isNotEmpty;
    if (!showMessage && !_solved) return const SizedBox(height: 10);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_solved)
            TweenAnimationBuilder<double>(
              key: ValueKey('taught-$_index'),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (context, t, child) =>
                  Transform.scale(scale: 0.5 + t * 0.5, child: child),
              child: const ExcludeSemantics(
                child: Text('🎉 ⭐ 🎉', style: TextStyle(fontSize: 28)),
              ),
            ),
          if (showMessage)
            Container(
              margin: const EdgeInsets.only(top: 2, bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: KidColors.card.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: accent.withValues(alpha: 0.35),
                  width: 2,
                ),
                boxShadow: KidColors.soft,
              ),
              child: Text(
                _message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: KidColors.ink,
                ),
              ),
            ),
          if (_solved)
            RoundChunkyButton(
              icon: Icons.arrow_forward_rounded,
              tooltip: S.nextTooltip,
              onTap: _next,
              color: accent,
              size: 56,
            ),
        ],
      ),
    );
  }

  Widget _options() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth >= 600 ? 200.0 : 150.0;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: [
            for (var i = 0; i < _q.options.length; i++)
              _TeachOption(
                option: _q.options[i],
                label: _q.optionText(_q.options[i]),
                width: cardWidth,
                correct: i == _q.answer && (_revealed || _solved),
                guideGuess: i == _guidePick && !_solved,
                onTap: () => _onOption(i),
              ),
          ],
        );
      },
    );
  }

  Widget _summary(Color accent) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: PopIn(
          child: ChunkyCard(
            color: KidColors.card,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 158,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Positioned(
                        bottom: 12,
                        child: Buddy(
                          character: _guide,
                          mood: BuddyMood.cheering,
                          size: 116,
                          outfit: Progress.instance.miloOutfit,
                        ),
                      ),
                      Positioned(
                        bottom: 4,
                        child: Container(
                          width: 140,
                          height: 24,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [KidColors.grassLight, KidColors.grass],
                            ),
                            borderRadius: BorderRadius.all(
                              Radius.elliptical(70, 12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.teachSummary(_taught),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: KidColors.notice,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: KidColors.panelEdge, width: 2),
                  ),
                  child: Text(
                    '⭐ ${S.bonusEarned(_taught)}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      color: KidColors.orangeDeep,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: [
                    ChunkyButton(
                      label: S.teachAgain,
                      icon: Icons.replay_rounded,
                      color: accent,
                      onTap: _again,
                    ),
                    ChunkyButton(
                      label: S.home,
                      icon: Icons.home_rounded,
                      color: KidColors.teal,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One answer button. The correct answer turns green after two gentle misses,
/// and the guide's own guess has a warm amber edge so the child can spot it.
class _TeachOption extends StatelessWidget {
  const _TeachOption({
    required this.option,
    required this.label,
    required this.width,
    required this.correct,
    required this.guideGuess,
    required this.onTap,
  });

  final Option option;
  final String label;
  final double width;
  final bool correct;
  final bool guideGuess;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final base = correct
        ? KidColors.okEdge
        : guideGuess
        ? KidColors.panelBottom
        : KidColors.shade(KidColors.cream, -0.16);

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.96,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: width,
            constraints: const BoxConstraints(minHeight: 88),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: correct
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [KidColors.okSoft, KidColors.okEdge],
                    )
                  : guideGuess
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [KidColors.card, KidColors.notice],
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.cardGradient,
                    ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: correct
                    ? KidColors.green
                    : guideGuess
                    ? KidColors.panelEdge
                    : KidColors.ink.withValues(alpha: 0.16),
                width: correct || guideGuess ? 3 : 2,
              ),
              boxShadow: KidColors.lift(base, depth: 5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (option.emoji != null) ...[
                  Text(option.emoji!, style: const TextStyle(fontSize: 32)),
                  const SizedBox(height: 4),
                ],
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: KidColors.ink,
                  ),
                ),
                if (correct)
                  Icon(
                    Icons.check_circle_rounded,
                    color: KidColors.green,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
