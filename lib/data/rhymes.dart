import 'dart:math';

import 'models.dart';

/// One Rhyme Time round: a word to listen to, the word that rhymes, and the
/// three words on screen.
class RhymeRound {
  const RhymeRound({
    required this.target,
    required this.answer,
    required this.choices,
  });

  final String target;
  final String answer;
  final List<String> choices;
}

/// A family of words that share an ending sound. The first word is the one the
/// child hears; the others rhyme with it.
class RhymeFamily {
  const RhymeFamily(this.level, this.words);

  final Level level;
  final List<String> words;
}

/// English words only. A rhyme is about the sound of English, so these words
/// are never translated. The prompt around them is translated as usual.
const List<RhymeFamily> allRhymeFamilies = [
  // Little: short, familiar words.
  RhymeFamily(Level.little, ['cat', 'hat', 'bat', 'mat']),
  RhymeFamily(Level.little, ['dog', 'log', 'frog', 'fog']),
  RhymeFamily(Level.little, ['sun', 'run', 'fun', 'bun']),
  RhymeFamily(Level.little, ['bed', 'red', 'shed', 'fed']),

  // Middle: longer endings.
  RhymeFamily(Level.middle, ['cake', 'lake', 'snake', 'rake']),
  RhymeFamily(Level.middle, ['star', 'car', 'jar', 'far']),
  RhymeFamily(Level.middle, ['bee', 'tree', 'see', 'knee']),
  RhymeFamily(Level.middle, ['ball', 'wall', 'tall', 'fall']),

  // Big: endings that need careful listening.
  RhymeFamily(Level.big, ['light', 'night', 'kite', 'bright']),
  RhymeFamily(Level.big, ['goat', 'boat', 'coat', 'float']),
  RhymeFamily(Level.big, ['king', 'ring', 'sing', 'wing']),
  RhymeFamily(Level.big, ['moon', 'soon', 'spoon', 'balloon']),
];

/// Three rounds for [level]. A play always uses a different family for each
/// round, so the child never answers the same rhyme twice in one go.
List<RhymeRound> rhymeRoundsFor(Level level, {Random? random}) {
  final rnd = random ?? Random();
  final pool = [
    for (final family in allRhymeFamilies)
      if (family.level == level) family,
  ]..shuffle(rnd);

  // A level always has four families, but keep the game playable if a future
  // edit leaves fewer than three.
  if (pool.length < 3) {
    final rest = [
      for (final family in allRhymeFamilies)
        if (!pool.contains(family)) family,
    ]..shuffle(rnd);
    pool.addAll(rest.take(3 - pool.length));
  }

  final rounds = <RhymeRound>[];
  for (final family in pool.take(3)) {
    final answer = family.words[1 + rnd.nextInt(family.words.length - 1)];

    // Two words from other families make the wrong choices. A word from the
    // same family would rhyme too, so it is never used as a distractor.
    final others = [
      for (final other in allRhymeFamilies)
        if (other != family) ...other.words,
    ]..shuffle(rnd);
    final distractors = <String>[];
    for (final word in others) {
      if (word == answer || distractors.contains(word)) continue;
      distractors.add(word);
      if (distractors.length == 2) break;
    }

    final choices = [answer, ...distractors]..shuffle(rnd);
    rounds.add(
      RhymeRound(target: family.words.first, answer: answer, choices: choices),
    );
  }
  return rounds;
}
