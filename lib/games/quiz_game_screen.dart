import 'package:flutter/material.dart';

import '../data/content_language.dart';
import '../data/haptics.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import 'game_shell.dart';

/// One tappable answer in a quiz game.
class QuizChoice {
  const QuizChoice({
    required this.emoji,
    required this.label,
    required this.correct,
    this.hideLabel = false,
  });

  final String emoji;
  final String label;
  final bool correct;

  /// Hides the word under the picture. The word is still read by TalkBack, so
  /// Listen & Find can test listening while staying accessible.
  final bool hideLabel;
}

/// One round of a quiz game: a prompt the child sees and hears, and a set of
/// picture answers.
class QuizRound {
  const QuizRound({
    required this.prompt,
    required this.spoken,
    required this.choices,
    this.repeatable = false,
    this.englishOnly = false,
  });

  /// The big picture or pattern shown above the answers.
  final Widget prompt;

  /// Spoken in English with the content voice when the round starts.
  final String spoken;
  final List<QuizChoice> choices;

  /// Shows a "hear it again" button, used by Listen & Find and Rhyme Time.
  final bool repeatable;

  /// Keeps the answer words in English. Rhyme Time needs this because a rhyme
  /// is about the sound of English, not the meaning of the word.
  final bool englishOnly;
}

/// A gentle three-round picture quiz shared by Pattern Parade, Odd One Out and
/// Listen & Find.
///
/// Every correct answer earns one bonus star, up to three. A wrong tap is
/// always gentle: the child can try again, and after two misses the right
/// answer turns green. There is no timer and no red cross.
class QuizGameScreen extends StatefulWidget {
  const QuizGameScreen({
    super.key,
    required this.title,
    required this.intro,
    required this.emoji,
    required this.rounds,
  });

  final String title;
  final String intro;
  final String emoji;
  final List<QuizRound> rounds;

  @override
  State<QuizGameScreen> createState() => _QuizGameScreenState();
}

class _QuizGameScreenState extends State<QuizGameScreen> {
  static const int _maxStars = 3;

  int _index = 0;
  int _earned = 0;
  int _misses = 0;
  bool _solved = false;
  bool _revealed = false;
  bool _done = false;
  bool _started = false;
  String _message = '';

  QuizRound get _round => widget.rounds[_index];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Speech.instance.speakContent(widget.intro);
    });
  }

  void _start() {
    setState(() => _started = true);
    _speakRound();
  }

  @override
  void dispose() {
    Speech.instance.stop();
    super.dispose();
  }

  void _speakRound() {
    Speech.instance.speakContent(_round.spoken);
  }

  void _tap(QuizChoice choice) {
    if (_solved) return;
    if (choice.correct) {
      setState(() {
        _solved = true;
        _earned = (_earned + 1).clamp(0, _maxStars);
        _message = S.brilliant;
      });
      Sounds.instance.cheer();
      Haptics.correct();
      Speech.instance.speak(S.brilliant);
      return;
    }

    _misses++;
    setState(() {
      _revealed = _misses >= 2;
      _message = _revealed ? S.greenAnswer : S.tryAgain;
    });
    Sounds.instance.oops();
    Speech.instance.speak(_message);
  }

  Future<void> _next() async {
    if (_index + 1 >= widget.rounds.length) {
      await _finish();
      return;
    }
    setState(() {
      _index++;
      _misses = 0;
      _solved = false;
      _revealed = false;
      _message = '';
    });
    _speakRound();
  }

  Future<void> _finish() async {
    final bonus = await finishGame(
      stars: _earned,
      seconds: widget.rounds.length * 12,
    );
    if (!mounted) return;
    setState(() => _done = true);
    await Speech.instance.speak(S.gameBonus(bonus));
    Sounds.instance.cheer();
    Haptics.success();
  }

  void _restart() {
    setState(() {
      _index = 0;
      _earned = 0;
      _misses = 0;
      _solved = false;
      _revealed = false;
      _done = false;
      _message = '';
    });
    _speakRound();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: widget.title,
      hud: [
        GameHudPill(text: S.gameRound(_index + 1, widget.rounds.length)),
        GameHudPill(text: '⭐ $_earned / $_maxStars'),
      ],
      overlay: _done
          ? GameResultCard(
              emoji: widget.emoji,
              title: S.gameFinished,
              bonus: _earned,
              onReplay: _restart,
            )
          : _started
          ? null
          : GameStartCard(
              emoji: widget.emoji,
              title: widget.title,
              body: widget.intro,
              onStart: _start,
            ),
      child: _board(),
    );
  }

  Widget _board() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = _round.choices.length;
        final perRow = count >= 4 ? 2 : 3;
        final tileWidth =
            ((constraints.maxWidth - 24 - (perRow - 1) * 10) / perRow).clamp(
              84.0,
              150.0,
            );

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Column(
                  children: [
                    const SizedBox(height: 4),
                    _round.prompt,
                    if (_round.repeatable) _hearAgainButton(),
                    if (_message.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      _messagePill(),
                    ],
                    if (_solved) ...[
                      const SizedBox(height: 10),
                      ChunkyButton(
                        label: S.nextTooltip,
                        icon: Icons.arrow_forward_rounded,
                        color: KidColors.green,
                        onTap: _next,
                      ),
                    ],
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final choice in _round.choices)
                    _ChoiceTile(
                      choice: choice,
                      width: tileWidth,
                      revealed: _revealed || _solved,
                      englishOnly: _round.englishOnly,
                      onTap: () => _tap(choice),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _hearAgainButton() {
    return Align(
      alignment: Alignment.center,
      child: TextButton.icon(
        onPressed: _speakRound,
        icon: const Icon(Icons.volume_up_rounded),
        label: Text(S.hearAgain),
      ),
    );
  }

  Widget _messagePill() {
    final good = _solved;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: good ? KidColors.okSoft : KidColors.notice,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: good ? KidColors.okEdge : KidColors.panelEdge,
          width: 2,
        ),
      ),
      child: Text(
        _message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          height: 1.2,
          fontWeight: FontWeight.w800,
          color: good ? KidColors.okInk : KidColors.warmInk,
        ),
      ),
    );
  }
}

/// One big, picture answer. The right answer turns green after two misses.
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.choice,
    required this.width,
    required this.revealed,
    required this.englishOnly,
    required this.onTap,
  });

  final QuizChoice choice;
  final double width;
  final bool revealed;
  final bool englishOnly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlight = revealed && choice.correct;
    final color = highlight ? KidColors.green : KidColors.blue;
    final label = englishOnly ? choice.label : contentText(choice.label);

    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: width,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.6),
                width: 2,
              ),
              boxShadow: KidColors.lift(color, depth: 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(choice.emoji, style: const TextStyle(fontSize: 34)),
                if (!choice.hideLabel) ...[
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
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
