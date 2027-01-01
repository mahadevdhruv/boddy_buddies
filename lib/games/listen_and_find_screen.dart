import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/content_language.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'quiz_game_screen.dart';

/// Listen & Find: the app says a word and the child taps the matching picture.
/// The words are hidden under the pictures so the game really is about
/// listening, and TalkBack still reads every picture.
class ListenAndFindScreen extends StatelessWidget {
  const ListenAndFindScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return QuizGameScreen(
      title: S.listenAndFind,
      intro: S.listenAndFindBody,
      emoji: '👂',
      rounds: _buildRounds(Progress.instance.level),
    );
  }

  static List<QuizRound> _buildRounds(Level level) {
    final random = math.Random();
    final words = _words(level);

    return [for (var round = 0; round < 3; round++) _oneRound(random, words)];
  }

  static QuizRound _oneRound(math.Random random, List<(String, String)> words) {
    final pool = List.of(words)..shuffle(random);
    final target = pool.first;
    final others = pool.skip(1).take(3).toList();

    return QuizRound(
      prompt: _SpeakerCard(word: target.$2),
      spoken: S.listenFindSpeak(contentText(target.$2)),
      repeatable: true,
      choices: [
        QuizChoice(
          emoji: target.$1,
          label: target.$2,
          correct: true,
          hideLabel: true,
        ),
        for (final other in others)
          QuizChoice(
            emoji: other.$1,
            label: other.$2,
            correct: false,
            hideLabel: true,
          ),
      ]..shuffle(random),
    );
  }

  /// Short, familiar words for Little and longer words for Big.
  static List<(String, String)> _words(Level level) => switch (level) {
    Level.little => const [
      ('🐱', 'cat'),
      ('🐶', 'dog'),
      ('☀️', 'sun'),
      ('🚌', 'bus'),
      ('🍎', 'apple'),
      ('⚽', 'ball'),
      ('🐟', 'fish'),
      ('⭐', 'star'),
      ('🌳', 'tree'),
      ('🛏️', 'bed'),
      ('👒', 'hat'),
      ('🥛', 'milk'),
    ],
    Level.middle => const [
      ('🐘', 'elephant'),
      ('🦋', 'butterfly'),
      ('☂️', 'umbrella'),
      ('🚲', 'bicycle'),
      ('🚀', 'rocket'),
      ('🎸', 'guitar'),
      ('🐧', 'penguin'),
      ('🌋', 'volcano'),
      ('🏰', 'castle'),
      ('✂️', 'scissors'),
      ('🥪', 'sandwich'),
      ('🌈', 'rainbow'),
    ],
    Level.big => const [
      ('🔭', 'telescope'),
      ('🔬', 'microscope'),
      ('🚁', 'helicopter'),
      ('🐛', 'caterpillar'),
      ('🐬', 'dolphin'),
      ('🧭', 'compass'),
      ('🦎', 'lizard'),
      ('🎷', 'saxophone'),
      ('🌡️', 'thermometer'),
      ('⚓', 'anchor'),
      ('🍄', 'mushroom'),
      ('🏞️', 'waterfall'),
    ],
  };
}

/// A big speaker with the "Find this:" prompt. The word is not written down,
/// so the child has to listen; the button below reads it again.
class _SpeakerCard extends StatelessWidget {
  const _SpeakerCard({required this.word});

  final String word;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            gradient: KidColors.tileGradient(KidColors.teal),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: KidColors.lift(KidColors.teal, depth: 5),
          ),
          child: const Center(
            child: Text('🔊', style: TextStyle(fontSize: 46)),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          S.listenAndFindQuestion,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: KidColors.ink,
          ),
        ),
      ],
    );
  }
}
