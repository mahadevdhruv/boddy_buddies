import 'models.dart';

/// One basket in a sorting round. The id picks the translated name from
/// `Strings.sortingBasketName`, so the words stay in one place.
class SortingBasket {
  const SortingBasket(this.id, this.emoji);

  final String id;
  final String emoji;
}

/// One thing the child has to sort. The id picks the translated name from
/// `Strings.sortingItemName`.
class SortingItem {
  const SortingItem(this.emoji, this.id, this.basketId);

  final String emoji;
  final String id;
  final String basketId;
}

/// Three things to put into two baskets.
class SortingRound {
  const SortingRound({
    required this.level,
    required this.baskets,
    required this.items,
  });

  final Level level;
  final List<SortingBasket> baskets;
  final List<SortingItem> items;
}

const _fruit = SortingBasket('fruit', '🍎');
const _animals = SortingBasket('animals', '🐾');
const _vehicles = SortingBasket('vehicles', '🚗');
const _toys = SortingBasket('toys', '🧸');
const _food = SortingBasket('food', '🍽️');
const _drinks = SortingBasket('drinks', '🥤');
const _landAnimals = SortingBasket('landAnimals', '🦁');
const _seaAnimals = SortingBasket('seaAnimals', '🐟');
const _plants = SortingBasket('plants', '🌱');
const _birds = SortingBasket('birds', '🐦');
const _mammals = SortingBasket('mammals', '🐄');
const _livingThings = SortingBasket('livingThings', '🌿');
const _nonLivingThings = SortingBasket('nonLivingThings', '🪨');
const _flying = SortingBasket('flying', '🕊️');
const _swimming = SortingBasket('swimming', '🐬');

const List<SortingRound> allSortingRounds = [
  // Little: very different kinds of thing, so the choice is easy to see.
  SortingRound(
    level: Level.little,
    baskets: [_fruit, _animals],
    items: [
      SortingItem('🍎', 'apple', 'fruit'),
      SortingItem('🐶', 'dog', 'animals'),
      SortingItem('🍌', 'banana', 'fruit'),
    ],
  ),
  SortingRound(
    level: Level.little,
    baskets: [_vehicles, _animals],
    items: [
      SortingItem('🚗', 'car', 'vehicles'),
      SortingItem('🐱', 'cat', 'animals'),
      SortingItem('🚌', 'bus', 'vehicles'),
    ],
  ),
  SortingRound(
    level: Level.little,
    baskets: [_toys, _food],
    items: [
      SortingItem('⚽', 'ball', 'toys'),
      SortingItem('🍎', 'apple', 'food'),
      SortingItem('🧸', 'teddy', 'toys'),
    ],
  ),

  // Middle: everyday groups a six or seven year old knows.
  SortingRound(
    level: Level.middle,
    baskets: [_food, _drinks],
    items: [
      SortingItem('🍞', 'bread', 'food'),
      SortingItem('🥛', 'milk', 'drinks'),
      SortingItem('🧃', 'juice', 'drinks'),
    ],
  ),
  SortingRound(
    level: Level.middle,
    baskets: [_landAnimals, _seaAnimals],
    items: [
      SortingItem('🦁', 'lion', 'landAnimals'),
      SortingItem('🐟', 'fish', 'seaAnimals'),
      SortingItem('🐘', 'elephant', 'landAnimals'),
    ],
  ),
  SortingRound(
    level: Level.middle,
    baskets: [_plants, _animals],
    items: [
      SortingItem('🌳', 'tree', 'plants'),
      SortingItem('🐶', 'dog', 'animals'),
      SortingItem('🌸', 'flower', 'plants'),
    ],
  ),

  // Big: groups that need a little thinking.
  SortingRound(
    level: Level.big,
    baskets: [_birds, _mammals],
    items: [
      SortingItem('🦉', 'owl', 'birds'),
      SortingItem('🐄', 'cow', 'mammals'),
      SortingItem('🦜', 'parrot', 'birds'),
    ],
  ),
  SortingRound(
    level: Level.big,
    baskets: [_livingThings, _nonLivingThings],
    items: [
      SortingItem('🌳', 'tree', 'livingThings'),
      SortingItem('🪨', 'rock', 'nonLivingThings'),
      SortingItem('🪑', 'chair', 'nonLivingThings'),
    ],
  ),
  SortingRound(
    level: Level.big,
    baskets: [_flying, _swimming],
    items: [
      SortingItem('🦋', 'butterfly', 'flying'),
      SortingItem('🐟', 'fish', 'swimming'),
      SortingItem('✈️', 'plane', 'flying'),
    ],
  ),
];

/// The three rounds for one age group. Each level has its own three, so a
/// Little child never meets "living and non-living".
List<SortingRound> sortingRoundsFor(Level level) => [
  for (final round in allSortingRounds)
    if (round.level == level) round,
];
