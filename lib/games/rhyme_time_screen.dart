import 'package:flutter/material.dart';

import '../data/progress.dart';
import '../data/rhymes.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'quiz_game_screen.dart';

/// Rhyme Time: hear a word, then tap the word that rhymes with it.
///
/// The game reuses the shared three-round quiz, so a wrong tap is gentle, the
/// right answer turns green after two misses, and one bonus star is earned per
/// round up to three. The words themselves stay in English because a rhyme is
/// about the sound of English; only the prompt around them is translated.
class RhymeTimeScreen extends StatelessWidget {
  const RhymeTimeScreen({super.key, this.rounds});

  /// Lets a test fix the rounds. A real play builds three rounds for the
  /// child's level.
  final List<RhymeRound>? rounds;

  @override
  Widget build(BuildContext context) {
    final data = rounds ?? rhymeRoundsFor(Progress.instance.level);
    return QuizGameScreen(
      title: S.rhymeTimeTitle,
      intro: S.rhymeTimeBody,
      emoji: '🎵',
      rounds: [
        for (final round in data)
          QuizRound(
            prompt: _RhymeCard(target: round.target),
            spoken: S.rhymeTimeQuestion(round.target),
            repeatable: true,
            englishOnly: true,
            choices: [
              for (final word in round.choices)
                QuizChoice(
                  emoji: '🔤',
                  label: word,
                  correct: word == round.answer,
                ),
            ],
          ),
      ],
    );
  }
}

/// The word to listen to, shown large above the answers.
class _RhymeCard extends StatelessWidget {
  const _RhymeCard({required this.target});

  final String target;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: KidColors.soft,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🎵', style: TextStyle(fontSize: 30)),
          const SizedBox(height: 4),
          Text(
            target,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              height: 1.1,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            S.rhymeTimeQuestion(target),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: KidColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
