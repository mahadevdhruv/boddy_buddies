import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/content_language.dart';
import '../data/haptics.dart';
import '../data/hints.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/session_questions.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/voice_clips.dart';
import '../theme/kid_theme.dart';
import '../theme/level_style.dart';
import '../widgets/body_outline.dart';
import '../widgets/chunky.dart';
import '../widgets/emoji_picture.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/maths_tools.dart';
import '../widgets/milo.dart';
import '../widgets/scene_background.dart';
import 'fruit_game_screen.dart';

/// The side margin the answer cards share with the question card.
const double _optionPagePadding = 16;

class SessionScreen extends StatefulWidget {
  const SessionScreen({
    super.key,
    required this.subject,
    required this.level,
    this.questions,
    this.onFinished,
  });

  final Subject subject;
  final Level level;

  /// A fixed list to ask instead of the subject's own questions.
  ///
  /// Used when the caller already knows which questions to ask, and by the
  /// layout tests so one exact question can be checked at every level.
  final List<Question>? questions;

  /// Called once the last question has been answered and the stars saved,
  /// with the score out of seven. A caller that needs its own record (a times
  /// table quiz, for example) uses this instead of reading the score back.
  final void Function(int stars)? onFinished;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  /// Counts how long the session screen is open, for the grown-ups dashboard.
  final Stopwatch _clock = Stopwatch();
  int _recordedSeconds = 0;
  bool _answeredRecorded = false;

  List<Question> _questions = [];

  int _index = 0;
  int _stars = 0;
  int _answered = 0;
  int _misses = 0;
  int _shakeTrigger = 0;
  bool _solved = false;
  bool _revealed = false;

  /// True once the child has asked for the hint on this question. The hint is
  /// only offered after a first gentle miss, so a fair first try stays fair.
  bool _hintOpen = false;

  bool _finished = false;
  BuddyMood _mood = BuddyMood.happy;
  String _message = '';

  /// First-try correct answers in a row. A broken run simply starts again.
  int _streak = 0;
  int _bestStreak = 0;

  /// Bonus stars won from streaks, saved with the session.
  int _bonusStars = 0;
  bool _celebrate = false;

  Question get _q => _questions[_index];

  /// The lesson grows with the child: see `theme/level_style.dart`.
  LevelStyle get _style => LevelStyle.of(widget.level);

  @override
  void initState() {
    super.initState();
    _prepareQuestions();
    _clock.start();
    _start();
  }

  @override
  void dispose() {
    Speech.instance.stop();
    VoiceClips.instance.stop();

    // Save any time played since the last save (for example when the child
    // goes back to the home screen in the middle of a session).
    _clock.stop();
    final seconds = _clock.elapsed.inSeconds - _recordedSeconds;
    if (seconds > 0 || (!_answeredRecorded && _answered > 0)) {
      Progress.instance.recordSession(
        subjectId: widget.subject.scoreId,
        seconds: seconds,
        answered: _answeredRecorded ? 0 : _answered,
      );
    }

    super.dispose();
  }

  /// Plain assignments only, so it can run inside setState.
  void _prepareQuestions() {
    final fixed = widget.questions;
    if (fixed != null && fixed.isNotEmpty) {
      _questions = List.of(fixed);
    } else {
      // The app's questions for the chosen level, plus at most two of the
      // grown-up's own, still seven in all.
      _questions = sessionQuestions(widget.subject, widget.level)..shuffle();
    }
    _index = 0;
    _stars = 0;
    _answered = 0;
    _streak = 0;
    _bonusStars = 0;
    _celebrate = false;
    _finished = false;
    _answeredRecorded = false;
  }

  Future<void> _start() async {
    await Speech.instance.configure();
    _askCurrent();
  }

  /// Feedback is spoken with the subject's own guide's voice.
  Future<void> _speak(String text) =>
      Speech.instance.speakAs(widget.subject.character, text);

  void _askCurrent() {
    setState(() {
      _solved = false;
      _revealed = false;
      _misses = 0;
      _hintOpen = false;
      // The guide listens while the question is read aloud.
      _mood = BuddyMood.thinking;
      _message = '';
      _celebrate = false;
    });
    // The question is spoken in the language it is written in, so a Gujarati
    // question gets the Gujarati voice. Any grown-up clip from the last answer
    // is stopped first, so two voices never talk over each other.
    VoiceClips.instance.stop();
    Speech.instance.speakContent(_q.promptText, as: widget.subject.character);
  }

  /// Reads a gentle nudge aloud and shows it on the card.
  ///
  /// A hint never gives the answer away: it points at the outline, compares the
  /// number with the other cards, or names the first letter.
  void _showHint() {
    if (_solved) return;
    setState(() => _hintOpen = true);
    Haptics.tap();
    Speech.instance.speakContent(hintFor(_q), as: widget.subject.character);
  }

  void _onOption(int i) {
    if (_solved || _q.isBody) return;
    _judge(i == _q.answer);
  }

  void _onBodyPart(String part) {
    if (_solved || !_q.isBody) return;
    _judge(part == _q.bodyTarget);
  }

  void _judge(bool correct) {
    if (correct) {
      final firstTry = _misses == 0;
      var celebrated = false;
      setState(() {
        _solved = true;
        _stars++;
        _mood = BuddyMood.cheering;
        if (firstTry) {
          _streak++;
          if (_streak > _bestStreak) _bestStreak = _streak;
          // Three and six in a row are worth a dance and a bonus star.
          if (_streak == 3 || _streak == 6) {
            _bonusStars++;
            celebrated = true;
          }
        } else {
          // A broken run is never punished. It just starts again.
          _streak = 0;
        }
        _celebrate = celebrated;
        _message = celebrated
            ? '${S.streakBanner(_streak)} ${S.bonusStarEarned}'
            : S.brilliant;
      });
      Sounds.instance.cheer();
      Haptics.correct();
      if (celebrated) {
        _speak(S.streakSpeech(_streak));
      } else {
        // A grown-up's own praise replaces the phone's voice for this line.
        VoiceClips.instance.say(
          VoiceClipId.correct,
          fallback: _message,
          as: widget.subject.character,
        );
      }
    } else {
      _misses++;
      // Remember the tricky question for the grown-ups dashboard. The topic
      // stays in English so the dashboard can translate it later.
      Progress.instance.recordMiss(widget.subject.scoreId, _q.topicLabel);
      setState(() {
        _shakeTrigger++;
        _mood = BuddyMood.encouraging;
        _revealed = _misses >= 2;
        _message = _revealed ? S.greenAnswer : S.tryAgain;
      });
      Sounds.instance.oops();
      if (_revealed) {
        _speak(_message);
      } else {
        // Only the gentle "try again" line is replaced. The answer is never
        // given away by a recording.
        VoiceClips.instance.say(
          VoiceClipId.tryAgain,
          fallback: _message,
          as: widget.subject.character,
        );
      }
    }
  }

  Future<void> _next() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _answered++;
      });
      _askCurrent();
      return;
    }

    // The session is over: save the stars, the time played and the answers.
    _clock.stop();
    final seconds = _clock.elapsed.inSeconds - _recordedSeconds;
    _recordedSeconds = _clock.elapsed.inSeconds;
    if (widget.subject.bonusOnly) {
      // The Challenge mixes subjects, so its stars are bonus stars and never
      // change any one subject's score.
      await Progress.instance.addBonusStars(_stars + _bonusStars);
    } else {
      await Progress.instance.addStars(widget.subject.scoreId, _stars);
      await Progress.instance.addBonusStars(_bonusStars);
    }
    await Progress.instance.recordStreak(_bestStreak);
    await Progress.instance.recordSession(
      subjectId: widget.subject.scoreId,
      seconds: seconds,
      answered: _answered + 1, // include the last question
    );
    _answeredRecorded = true;
    widget.onFinished?.call(_stars);
    if (!mounted) return;
    setState(() => _finished = true);
    _finishSpeech();
    // Keep counting time if the child stays on the summary screen.
    _clock.start();
  }

  /// The closing words. A grown-up's "well done" recording plays first, then
  /// the guide still speaks the star count so the reward is never lost. The
  /// Challenge keeps its own champion line.
  Future<void> _finishSpeech() async {
    if (widget.subject.id == 'challenge') {
      await _speak(S.championSpeech);
      return;
    }
    final played = await VoiceClips.instance.playAndWait(VoiceClipId.wellDone);
    // The child may have tapped "Play again" while the recording finished.
    if (!mounted || !_finished) return;
    await _speak(played ? S.starsEarnedSpeech(_stars) : S.sessionDone(_stars));
  }

  void _replay() {
    setState(_prepareQuestions);
    _askCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final accent = KidColors.subjectColor(widget.subject.scoreId);
    final title = widget.subject.bonusOnly
        ? '${widget.subject.emoji}  ${S.subjectName(widget.subject)}'
        : '${widget.subject.emoji}  ${S.subjectName(widget.subject)}  •  '
              '${S.levelLabel(widget.level)}';
    return KidScaffold(
      mood: SceneMood.meadow,
      tint: accent,
      title: title,
      actions: [
        if (widget.subject.id == 'maths') ...[
          RoundChunkyButton(
            icon: Icons.calculate_outlined,
            tooltip: S.mathsToolsTooltip,
            onTap: _openTools,
            color: KidColors.blue,
            size: 36,
          ),
          const SizedBox(width: 8),
        ],
        StarPill(text: '⭐ $_stars', fontSize: 15),
      ],
      child: _finished ? _summary(accent) : _lesson(accent),
    );
  }

  Widget _lesson(Color accent) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // One lesson lives on one screen. On a short phone, or with large text,
        // the guide, the pictures and the cards shrink together instead of the
        // last row hiding under the feedback bar.
        final style = _style.fitted(
          height: constraints.maxHeight,
          textScale: MediaQuery.textScalerOf(context).scale(1),
        );
        final q = _q;
        // The question and answers scroll together only as a safety net: with
        // the fitted style they already fit, so a child never has to scroll to
        // find an answer.
        return Column(
          children: [
            _progressHeader(accent, style),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _podium(style),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Semantics(
                        button: true,
                        label: '${q.promptText}. ${S.tapToHear}',
                        onTap: () => Speech.instance.speakContent(
                          q.promptText,
                          as: widget.subject.character,
                        ),
                        child: ExcludeSemantics(
                          child: GestureDetector(
                            onTap: () => Speech.instance.speakContent(
                              q.promptText,
                              as: widget.subject.character,
                            ),
                            child: _questionCard(accent, q, style),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: style.optionSpacing,
                      ),
                      child: Center(
                        child: _Shake(
                          trigger: _shakeTrigger,
                          content: q.isBody
                              ? BodyOutline(
                                  onPart: _onBodyPart,
                                  highlight: _revealed ? q.bodyTarget : null,
                                )
                              : _options(accent, style),
                        ),
                      ),
                    ),
                    if (_hintOpen) _hintCard(accent),
                  ],
                ),
              ),
            ),
            _feedbackBar(accent, style),
          ],
        );
      },
    );
  }

  /// The spoken hint sits under the answers, so the child can look at it while
  /// choosing. Tapping it reads it again.
  Widget _hintCard(Color accent) {
    final text = hintFor(_q);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Semantics(
        button: true,
        label: '${S.hintButton}. $text',
        onTap: () =>
            Speech.instance.speakContent(text, as: widget.subject.character),
        child: ExcludeSemantics(
          child: GestureDetector(
            onTap: () => Speech.instance.speakContent(
              text,
              as: widget.subject.character,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: KidColors.notice,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: KidColors.panelEdge, width: 2),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('💡', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: KidColors.warmInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The progress lights, and for Middle and Big the question number.
  ///
  /// Little counts in lights only: "Question 3 of 7" is a reading task on top
  /// of the question itself, so the youngest children do not see it. Big also
  /// sees the topic name, which helps an older child connect the question to
  /// what they are learning.
  Widget _progressHeader(Color accent, LevelStyle style) {
    final showTopic = style.showTopicLine && _q.topic != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Column(
        children: [
          if (style.showProgressText) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.questionOf(_index + 1, _questions.length),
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
            if (showTopic)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _q.topicText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: KidColors.inkSoft.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              for (var i = 0; i < _questions.length; i++)
                Expanded(
                  child: Container(
                    height: style.progressLightHeight,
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

  /// The guide stands on a little grassy mound, like a paper cut-out.
  Widget _podium(LevelStyle style) {
    final moundWidth = style.buddySize * 1.23;
    return SizedBox(
      height: style.podiumHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 10,
            child: Buddy(
              character: widget.subject.character,
              mood: _mood,
              size: style.buddySize,
            ),
          ),
          // The mound is painted last, so the guide's feet stand behind it.
          Positioned(
            bottom: 2,
            child: Container(
              width: moundWidth,
              height: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [KidColors.grassLight, KidColors.grass],
                ),
                borderRadius: BorderRadius.all(
                  Radius.elliptical(moundWidth / 2, 11),
                ),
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

  Widget _questionCard(Color accent, Question q, LevelStyle style) {
    final radius = KidColors.levelRadius(widget.level);
    return ChunkyCard(
      color: KidColors.card,
      padding: EdgeInsets.zero,
      radius: radius + 2,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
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
                      fontSize: style.promptSize,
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
                      style: TextStyle(fontSize: style.visualSize),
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

  Widget _feedbackBar(Color accent, LevelStyle style) {
    final still = Progress.instance.motionReduced;
    final explanation = _revealed && style.showAnswerExplanation
        ? _q.explanationText
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The youngest children still hear about the bonus star, but the
          // bouncing dance is saved for the older ones. Calm mode and the
          // motion setting keep it still.
          if (_celebrate && style.showStreakCelebration && !still)
            _Dance(streak: _streak),
          // The star is only there once the answer is in: it used to reserve
          // 44 dp on every question, which on a short phone pushed the last row
          // of answer cards under the bar.
          AnimatedSize(
            duration: still ? Duration.zero : const Duration(milliseconds: 260),
            curve: Curves.easeOut,
            child: _solved
                ? const PopIn(
                    rise: 0,
                    child: Text('⭐', style: TextStyle(fontSize: 44)),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (_message.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 8, top: 2),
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
          // Big sees the working once the answer has been revealed. It never
          // appears before a child has had a fair try.
          if (explanation != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                explanation,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: KidColors.inkSoft,
                ),
              ),
            ),
          if (_solved)
            RoundChunkyButton(
              icon: Icons.arrow_forward_rounded,
              tooltip: S.nextTooltip,
              onTap: _next,
              color: accent,
              size: 58,
            )
          else if (_misses > 0)
            // Offered only after a first gentle miss. Tapping reads it aloud.
            ChunkyButton(
              label: S.hintButton,
              icon: Icons.lightbulb_outline_rounded,
              color: KidColors.gold,
              onTap: _showHint,
              semanticLabel: S.hintTooltip,
            ),
        ],
      ),
    );
  }

  /// The answer cards, laid out so a row never leaves one card on its own.
  ///
  /// A phone keeps up to three cards in a row; four go in two rows of two,
  /// because three cards plus a lonely fourth is what pushed the last row under
  /// the feedback bar. A tablet has room for one row. Each card is measured
  /// from the space that is actually left, so the widest phone and the
  /// narrowest one both show every answer at once.
  Widget _options(Color accent, LevelStyle style) {
    final q = _q;
    final indices = _shownOptions(style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final columns = wide
            ? indices.length
            : (indices.length <= 3 ? indices.length : 2);
        final spacing = style.optionSpacing;
        final usable = constraints.maxWidth - _optionPagePadding * 2;
        final slot = (usable - spacing * (columns - 1)) / columns;
        final cardWidth = math.min(
          slot,
          wide ? style.answerCardWidthWide : style.answerCardWidth,
        );

        final rows = <Widget>[];
        for (var start = 0; start < indices.length; start += columns) {
          final end = math.min(start + columns, indices.length);
          rows.add(
            Padding(
              padding: EdgeInsets.only(top: start == 0 ? 0 : spacing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = start; i < end; i++) ...[
                    if (i > start) SizedBox(width: spacing),
                    _OptionCard(
                      option: q.options[i],
                      label: q.optionText(q.options[i]),
                      accent: accent,
                      width: cardWidth,
                      padding: style.answerPadding,
                      emojiSize: style.emojiSize,
                      labelSize: style.answerSize,
                      picturesOnly: q.picturesOnly,
                      highlighted: _revealed && i == q.answer,
                      onTap: () => _onOption(i),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: _optionPagePadding),
          child: Column(mainAxisSize: MainAxisSize.min, children: rows),
        );
      },
    );
  }

  /// The answer cards to show at this level.
  ///
  /// Little sees fewer choices at once; the correct answer is always kept and
  /// the rest keep their order, so the layout never jumps between rebuilds.
  List<int> _shownOptions(LevelStyle style) {
    final count = _q.options.length;
    if (count <= style.maxAnswerCards) {
      return [for (var i = 0; i < count; i++) i];
    }
    final keep = <int>{_q.answer};
    for (var i = 0; i < count && keep.length < style.maxAnswerCards; i++) {
      keep.add(i);
    }
    return keep.toList()..sort();
  }

  Widget _summary(Color accent) {
    final challenge = widget.subject.id == 'challenge';
    final bonusOnly = widget.subject.bonusOnly;
    final total = Progress.instance.starsFor(widget.subject.scoreId);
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
                          character: widget.subject.character,
                          mood: BuddyMood.proud,
                          size: 116,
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
                  '⭐ $_stars / ${_questions.length}',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 2,
                  children: [
                    for (var i = 0; i < _questions.length; i++)
                      Text(
                        i < _stars ? '⭐' : '☆',
                        style: const TextStyle(fontSize: 22),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (challenge) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: KidColors.notice,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: KidColors.panelEdge, width: 2),
                    ),
                    child: Text(
                      '🏆 ${S.champion}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: KidColors.warmInk,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.championBody,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: KidColors.inkSoft,
                    ),
                  ),
                ] else if (bonusOnly)
                  Text(
                    S.bonusOnlyNote,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: KidColors.inkSoft,
                    ),
                  )
                else
                  Text(
                    S.totalStarsFor(
                      S.subjectNameForId(widget.subject.scoreId) ??
                          S.subjectName(widget.subject),
                      total,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: KidColors.inkSoft,
                    ),
                  ),
                if (_bonusStars > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: KidColors.notice,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: KidColors.panelEdge, width: 2),
                    ),
                    child: Text(
                      '⭐ ${S.bonusEarned(_bonusStars)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: KidColors.warmInk,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RoundChunkyButton(
                      icon: Icons.replay_rounded,
                      tooltip: S.replayTooltip,
                      onTap: _replay,
                      color: accent,
                      size: 54,
                    ),
                    ChunkyButton(
                      label: S.playGame,
                      icon: Icons.sports_esports_rounded,
                      color: KidColors.orange,
                      onTap: _playGame,
                    ),
                    RoundChunkyButton(
                      icon: Icons.home_rounded,
                      tooltip: S.home,
                      onTap: () => Navigator.of(context).pop(),
                      color: KidColors.teal,
                      size: 54,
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

  /// Opens the maths helpers without leaving the question.
  ///
  /// The tools are for thinking, so the clock keeps running and nothing is
  /// scored. Only maths offers them.
  Future<void> _openTools() async {
    await Speech.instance.stop();
    if (!mounted) return;
    await showMathsTools(
      context,
      level: widget.level,
      character: widget.subject.character,
    );
  }

  /// The fruit game is a reward after the session. It respects the daily limit.
  Future<void> _playGame() async {
    if (Progress.instance.timeIsUp) {
      await Speech.instance.speak(S.timeUpSpeech);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.timeUpBanner)));
      return;
    }
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FruitGameScreen()));
  }
}

/// A short victory dance: three bouncing faces plus the streak number.
class _Dance extends StatelessWidget {
  const _Dance({required this.streak});

  final int streak;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(streak),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.elasticOut,
      builder: (context, t, child) => Transform.scale(
        scale: 0.4 + t * 0.8,
        child: Transform.rotate(angle: (1 - t) * 0.35, child: child),
      ),
      child: const ExcludeSemantics(
        child: Text('🎉 🐶 🎉', style: TextStyle(fontSize: 30)),
      ),
    );
  }
}

/// Shakes its content once each time [trigger] changes (used for wrong answers).
class _Shake extends StatelessWidget {
  const _Shake({required this.trigger, required this.content});

  final int trigger;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    if (trigger == 0) return content;
    return TweenAnimationBuilder<double>(
      key: ValueKey(trigger),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 500),
      builder: (context, t, child) => Transform.translate(
        offset: Offset(math.sin(t * math.pi * 4) * 10 * (1 - t), 0),
        child: child,
      ),
      child: content,
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.label,
    required this.accent,
    required this.width,
    required this.padding,
    required this.emojiSize,
    required this.labelSize,
    this.picturesOnly = false,
    required this.highlighted,
    required this.onTap,
  });

  final Option option;
  final String label;
  final Color accent;
  final double width;

  /// The room above and below the picture, from [LevelStyle.answerPadding].
  final double padding;
  final double emojiSize;
  final double labelSize;

  /// True when only the picture is drawn; the word stays for TalkBack.
  final bool picturesOnly;
  final bool highlighted;
  final VoidCallback onTap;

  /// How wide the phone's emoji pictures are compared with their font size.
  ///
  /// Measured on a phone, a picture's text box is 1.25 times its font size
  /// across, while the picture inside it is only about one font size wide. A
  /// card that sizes a picture by its height alone therefore lays it out wider
  /// than the card: the box is squeezed against the card's edges, the picture is
  /// painted from the left of that box and cut off on the right, and a child
  /// sees a picture that is not in the middle. Sizing against this keeps the
  /// whole picture inside its card, in the middle of it.
  static const double _emojiAspect = 1.3;

  @override
  Widget build(BuildContext context) {
    // A picture-only card has no word under the picture, so the picture gets the
    // whole card instead of the room a label would need.
    final double sidePad = picturesOnly ? 4 : 10;
    // What is left across the card once its padding and its border are taken
    // off; the 2 dp border is part of the card's own decoration.
    final double room = width - (sidePad + 2) * 2;
    // The phone's text setting still makes a picture bigger on a wide card, but
    // never past the card's own edge.
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final double pictureSize = math.min(
      (picturesOnly ? emojiSize * 1.5 : emojiSize) * scale,
      room / _emojiAspect,
    );

    // TalkBack says the answer once and can tap it; the emoji and text inside
    // are hidden so nothing is read twice.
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
            padding: EdgeInsets.symmetric(
              horizontal: sidePad,
              vertical: padding,
            ),
            decoration: BoxDecoration(
              gradient: highlighted
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [KidColors.okSoft, KidColors.okEdge],
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.cardGradient,
                    ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: highlighted
                    ? KidColors.green
                    : accent.withValues(alpha: 0.4),
                width: highlighted ? 4 : 2,
              ),
              boxShadow: KidColors.lift(
                highlighted
                    ? KidColors.okEdge
                    : KidColors.shade(KidColors.cream, -0.16),
                depth: 5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (option.emoji != null)
                  EmojiPicture(
                    emoji: option.emoji!,
                    size: pictureSize,
                    // Only a picture-only card moves the picture into the middle
                    // of its box. A card with a word keeps the picture resting
                    // on its word, the way the font draws it.
                    centre: picturesOnly,
                  ),
                if (!picturesOnly)
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: labelSize,
                      fontWeight: FontWeight.w900,
                      color: KidColors.ink,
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
