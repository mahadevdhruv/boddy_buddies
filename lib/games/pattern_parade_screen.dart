import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'quiz_game_screen.dart';

/// Pattern Parade: a row of shapes repeats, and the child taps the shape that
/// comes next. Little sees simple two-shape patterns, Big sees three and four
/// shape patterns.
class PatternParadeScreen extends StatelessWidget {
  const PatternParadeScreen({super.key});

  static const List<(String, String)> _shapes = [
    ('🔴', 'Red'),
    ('🔵', 'Blue'),
    ('🟡', 'Yellow'),
    ('🟢', 'Green'),
    ('🟣', 'Purple'),
    ('🟠', 'Orange'),
  ];

  @override
  Widget build(BuildContext context) {
    final rounds = _buildRounds(Progress.instance.level);
    return QuizGameScreen(
      title: S.patternParade,
      intro: S.patternParadeBody,
      emoji: '🔁',
      rounds: rounds,
    );
  }

  static List<QuizRound> _buildRounds(Level level) {
    final random = math.Random();
    final units = switch (level) {
      Level.little => [
        [0, 1],
        [0, 0, 1],
      ],
      Level.middle => [
        [0, 1],
        [0, 0, 1],
        [0, 1, 1],
        [0, 1, 2],
      ],
      Level.big => [
        [0, 0, 1],
        [0, 1, 1],
        [0, 1, 2],
        [0, 0, 1, 1],
      ],
    };
    final displayLength = level == Level.little ? 4 : 6;

    return [
      for (var round = 0; round < 3; round++)
        _oneRound(random, units[random.nextInt(units.length)], displayLength),
    ];
  }

  static QuizRound _oneRound(
    math.Random random,
    List<int> unit,
    int displayLength,
  ) {
    final symbols = List.of(_shapes)..shuffle(random);
    final sequence = [
      for (var i = 0; i < displayLength; i++) symbols[unit[i % unit.length]],
    ];
    final answer = symbols[displayLength % unit.length];

    final options = <(String, String)>{answer};
    while (options.length < 3) {
      options.add(symbols[random.nextInt(symbols.length)]);
    }
    final choices = options.toList()..shuffle(random);

    return QuizRound(
      prompt: _PatternStrip(sequence: sequence),
      spoken: S.patternQuestion,
      choices: [
        for (final option in choices)
          QuizChoice(
            emoji: option.$1,
            label: option.$2,
            correct: option == answer,
          ),
      ],
    );
  }
}

/// The row of shapes with a question mark at the end.
class _PatternStrip extends StatelessWidget {
  const _PatternStrip({required this.sequence});

  final List<(String, String)> sequence;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final shape in sequence) _tile(shape.$1),
            _tile('❓', dashed: true),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          S.patternQuestion,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: KidColors.ink,
          ),
        ),
      ],
    );
  }

  Widget _tile(String emoji, {bool dashed = false}) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: dashed ? KidColors.notice : KidColors.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: dashed ? KidColors.panelEdge : KidColors.cardBorder,
          width: 2,
        ),
        boxShadow: KidColors.soft,
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 24))),
    );
  }
}
