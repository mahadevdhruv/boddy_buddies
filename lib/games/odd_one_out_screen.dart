import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import 'quiz_game_screen.dart';

/// Odd One Out: three pictures belong together and one does not. The child
/// taps the one that is different.
///
/// Little sees groups that look very different (animals, fruit, vehicles).
/// Middle adds everyday groups such as shapes and letters. Big gets groups
/// that need a little thinking, like things that fly or things with wheels.
class OddOneOutScreen extends StatelessWidget {
  const OddOneOutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return QuizGameScreen(
      title: S.oddOneOut,
      intro: S.oddOneOutBody,
      emoji: '🧩',
      rounds: _buildRounds(Progress.instance.level),
    );
  }

  static List<QuizRound> _buildRounds(Level level) {
    final random = math.Random();
    final groups = [
      for (final group in _groups)
        if (group.minLevel <= level.index) group,
    ];
    final rounds = <QuizRound>[];

    // Each round needs two different groups, so retry until three are ready.
    var guard = 0;
    while (rounds.length < 3 && guard++ < 200) {
      final group = groups[random.nextInt(groups.length)];
      final other = groups[random.nextInt(groups.length)];
      if (identical(group, other)) continue;

      final same = List.of(group.items)..shuffle(random);
      final odd = other.items[random.nextInt(other.items.length)];
      final choices = <QuizChoice>[
        for (final item in same.take(3))
          QuizChoice(emoji: item.$1, label: item.$2, correct: false),
        QuizChoice(emoji: odd.$1, label: odd.$2, correct: true),
      ]..shuffle(random);

      rounds.add(
        QuizRound(
          prompt: const _QuestionCard(),
          spoken: S.oddOneOutQuestion,
          choices: choices,
        ),
      );
    }
    return rounds;
  }
}

/// The big question at the top of the board.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: KidColors.soft,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🧩', style: TextStyle(fontSize: 30)),
          const SizedBox(height: 4),
          Text(
            S.oddOneOutQuestion,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// A group of pictures that share something, and the level it starts at.
class _Group {
  const _Group(this.minLevel, this.items);

  final int minLevel;
  final List<(String, String)> items;
}

const List<_Group> _groups = [
  // Little: very different kinds of thing.
  _Group(0, [
    ('🍎', 'apple'),
    ('🍌', 'banana'),
    ('🍇', 'grapes'),
    ('🍓', 'strawberry'),
  ]),
  _Group(0, [('🐶', 'dog'), ('🐱', 'cat'), ('🐰', 'rabbit'), ('🐮', 'cow')]),
  _Group(0, [('🚗', 'car'), ('🚌', 'bus'), ('🚲', 'bike'), ('🚂', 'train')]),
  _Group(0, [('👁️', 'eye'), ('👂', 'ear'), ('👃', 'nose'), ('👄', 'mouth')]),
  _Group(0, [
    ('⚽', 'ball'),
    ('🧸', 'teddy'),
    ('🪁', 'kite'),
    ('🎈', 'balloon'),
  ]),
  _Group(0, [
    ('🌧️', 'rain'),
    ('☀️', 'sun'),
    ('❄️', 'snow'),
    ('🌈', 'rainbow'),
  ]),

  // Middle: everyday groups a six or seven year old knows.
  _Group(1, [
    ('🔴', 'red circle'),
    ('🔵', 'blue circle'),
    ('🟡', 'yellow circle'),
    ('🟢', 'green circle'),
  ]),
  _Group(1, [
    ('🅰️', 'letter A'),
    ('🅱️', 'letter B'),
    ('🆎', 'letters AB'),
    ('1️⃣', 'number 1'),
  ]),
  _Group(1, [
    ('🎸', 'guitar'),
    ('🥁', 'drum'),
    ('🎺', 'trumpet'),
    ('🎹', 'piano'),
  ]),
  _Group(1, [
    ('👕', 'shirt'),
    ('👖', 'trousers'),
    ('🧦', 'socks'),
    ('👟', 'shoes'),
  ]),
  _Group(1, [
    ('🥕', 'carrot'),
    ('🥦', 'broccoli'),
    ('🌽', 'corn'),
    ('🍌', 'banana'),
  ]),
  _Group(1, [
    ('🐟', 'fish'),
    ('🐙', 'octopus'),
    ('🦀', 'crab'),
    ('🦁', 'lion'),
  ]),

  // Big: groups that need a little thinking.
  _Group(2, [
    ('✈️', 'aeroplane'),
    ('🦋', 'butterfly'),
    ('🐦', 'bird'),
    ('🐘', 'elephant'),
  ]),
  _Group(2, [('🚗', 'car'), ('🚲', 'bike'), ('🛴', 'scooter'), ('🚢', 'ship')]),
  _Group(2, [
    ('🍳', 'frying pan'),
    ('🍴', 'fork'),
    ('🥄', 'spoon'),
    ('🛏️', 'bed'),
  ]),
  _Group(2, [('🌍', 'Earth'), ('🌕', 'Moon'), ('⭐', 'star'), ('🪐', 'planet')]),
  _Group(2, [
    ('🐬', 'dolphin'),
    ('🐳', 'whale'),
    ('🦈', 'shark'),
    ('🦒', 'giraffe'),
  ]),
  _Group(2, [
    ('2️⃣', 'number 2'),
    ('4️⃣', 'number 4'),
    ('6️⃣', 'number 6'),
    ('3️⃣', 'number 3'),
  ]),
];
