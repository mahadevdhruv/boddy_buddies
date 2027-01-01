import 'subjects.dart';

/// One collectible sticker. A new sticker is earned for every 5 stars the
/// child collects across the whole app.
class Sticker {
  const Sticker(this.emoji, this.name);

  final String emoji;
  final String name;
}

const List<Sticker> allStickers = [
  Sticker('🌟', 'Shiny star'),
  Sticker('🐶', 'Milo'),
  Sticker('🐰', 'Lulu'),
  Sticker('🐼', 'Bao'),
  Sticker('🐧', 'Pip'),
  Sticker('🤖', 'Rosie'),
  Sticker('🐢', 'Tiko'),
  Sticker('🦉', 'Ollie'),
  Sticker('🐵', 'Kiki'),
  Sticker('🦓', 'Zuri'),
  Sticker('🦌', 'Fern'),
  Sticker('🦚', 'Nila'),
  Sticker('🐪', 'Coco'),
  Sticker('🐱', 'Pixel'),
  Sticker('🌈', 'Rainbow'),
  Sticker('🚀', 'Rocket'),
  Sticker('🦋', 'Butterfly'),
  Sticker('🐳', 'Whale'),
  Sticker('🎈', 'Balloon'),
  Sticker('🏝️', 'Island'),
  Sticker('🦄', 'Unicorn'),
  Sticker('🐙', 'Octopus'),
  Sticker('🎨', 'Paint'),
  Sticker('🪁', 'Kite'),
  Sticker('🍦', 'Ice cream'),
  Sticker('🏆', 'Trophy'),
  Sticker('🌻', 'Sunflower'),
  Sticker('🐝', 'Bee'),
  Sticker('🍉', 'Watermelon'),
  Sticker('🎸', 'Guitar'),
  Sticker('⚽', 'Football'),
  Sticker('🦖', 'Dinosaur'),
  Sticker('🧁', 'Cupcake'),
  Sticker('🚂', 'Train'),
  Sticker('🌙', 'Moon'),
  Sticker('🎁', 'Gift'),
];

/// The sticker book shows this many stickers on its first page. Once every one
/// of them is earned, page 2 opens with the next ten; page 3 follows when page
/// 2 is full.
const int stickersPerPage = 16;
const int stickersOnPageTwo = 10;
const int stickersOnPageThree = 10;

/// Islands on Milo's World. Each one opens at a star total and then leads to
/// that subject's session.
class Island {
  const Island({
    required this.id,
    required this.subjectId,
    required this.emoji,
    required this.name,
    required this.requiredStars,
  });

  /// Short id used by strings.dart for the translated island name.
  final String id;
  final String subjectId;
  final String emoji;
  final String name;
  final int requiredStars;

  Subject? get subject {
    for (final s in allSubjects) {
      if (s.id == subjectId) return s;
    }
    return null;
  }
}

const List<Island> allIslands = [
  Island(
    id: 'mathsMeadow',
    subjectId: 'maths',
    emoji: '🌼',
    name: 'Maths Meadow',
    requiredStars: 0,
  ),
  Island(
    id: 'storyBay',
    subjectId: 'english',
    emoji: '📚',
    name: 'Story Bay',
    requiredStars: 10,
  ),
  Island(
    id: 'weatherPeak',
    subjectId: 'science',
    emoji: '🌦️',
    name: 'Weather Peak',
    requiredStars: 20,
  ),
  Island(
    id: 'puzzleCove',
    subjectId: 'reasoning',
    emoji: '🧩',
    name: 'Puzzle Cove',
    requiredStars: 30,
  ),
  Island(
    id: 'knowledgeGrove',
    subjectId: 'gk',
    emoji: '🦉',
    name: 'Knowledge Grove',
    requiredStars: 40,
  ),
  Island(
    id: 'robotRidge',
    subjectId: 'coding',
    emoji: '⚙️',
    name: 'Robot Ridge',
    requiredStars: 50,
  ),
  Island(
    id: 'musicShore',
    subjectId: 'music',
    emoji: '🎶',
    name: 'Music Shore',
    requiredStars: 60,
  ),
  Island(
    id: 'explorerIsle',
    subjectId: 'geography',
    emoji: '🧭',
    name: 'Explorer Isle',
    requiredStars: 70,
  ),
  Island(
    id: 'greenGrove',
    subjectId: 'environment',
    emoji: '🌳',
    name: 'Green Grove',
    requiredStars: 80,
  ),
  Island(
    id: 'spaceStation',
    subjectId: 'science',
    emoji: '🚀',
    name: 'Space Station',
    requiredStars: 90,
  ),
  Island(
    id: 'celebrationCove',
    subjectId: 'culture',
    emoji: '🎭',
    name: 'Celebration Cove',
    requiredStars: 100,
  ),
  Island(
    id: 'treasureIsle',
    subjectId: 'geography',
    emoji: '💎',
    name: 'Treasure Isle',
    requiredStars: 110,
  ),
  Island(
    id: 'timeCliffs',
    subjectId: 'history',
    emoji: '🏺',
    name: 'Time Cliffs',
    requiredStars: 120,
  ),
  Island(
    id: 'circuitCity',
    subjectId: 'computers',
    emoji: '💻',
    name: 'Circuit City',
    requiredStars: 130,
  ),
];

/// The island that comes after [stars], or null when every island is open.
Island? nextLockedIsland(int stars) {
  for (final island in allIslands) {
    if (island.requiredStars > stars) return island;
  }
  return null;
}
