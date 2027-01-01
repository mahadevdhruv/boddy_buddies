import '../models.dart';
import 'helpers.dart';

/// Reasoning content, split by level.
///
/// Little is patterns, sorting, comparing and ordering. Middle adds analogies,
/// number patterns and simple logic. Big adds harder sequences, deduction and
/// unit reasoning.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> reasoningLittle = [
  qi(
    'What comes next?',
    ('🔴', 'Red'),
    [('🔵', 'Blue'), ('🟡', 'Yellow')],
    visual: '🔴 🔵 🔵 🔴 🔵 🔵',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('⭐', 'Star'),
    [('🌙', 'Moon'), ('☀️', 'Sun')],
    visual: '⭐ ⭐ 🌙 ⭐ ⭐ 🌙',
    topic: 'Patterns',
  ),
  qi(
    'Which one does not belong?',
    ('🍎', 'Apple'),
    [('🚗', 'Car'), ('🚌', 'Bus'), ('🚲', 'Bicycle')],
    topic: 'Sorting',
  ),
  qi(
    'Which one does not belong?',
    ('🐶', 'Dog'),
    [('🍌', 'Banana'), ('🍇', 'Grapes'), ('🍓', 'Strawberry')],
    topic: 'Sorting',
  ),
  qi(
    'Which is the biggest?',
    ('🐘', 'Elephant'),
    [('🐭', 'Mouse'), ('🐱', 'Cat')],
    topic: 'Comparing',
  ),
  qi(
    'Which is the smallest?',
    ('🐜', 'Ant'),
    [('🐶', 'Dog'), ('🐄', 'Cow')],
    topic: 'Comparing',
  ),
  qi(
    'Which is the tallest?',
    ('🌳', 'Tree'),
    [('🌷', 'Flower'), ('🌱', 'Grass')],
    topic: 'Comparing',
  ),
  q('Which comes first in the day?', 'Morning', [
    'Night',
    'Evening',
    'Midnight',
  ], topic: 'Ordering'),
  q('Which meal comes first?', 'Breakfast', [
    'Dinner',
    'Snack',
    'Lunch',
  ], topic: 'Ordering'),
  q('What comes after 1, 2, 3?', '4', ['2', '5', '6'], topic: 'Sequences'),
  q('What comes before 3, 4, 5?', '2', ['1', '6', '7'], topic: 'Sequences'),
  qi(
    'Which one does not belong?',
    ('🟥', 'Square'),
    [('🔴', 'Red circle'), ('🔵', 'Blue circle'), ('🟡', 'Yellow circle')],
    topic: 'Sorting',
  ),
  qi(
    'What comes next?',
    ('🔴', 'Red'),
    [('🔵', 'Blue'), ('🟡', 'Yellow')],
    visual: '🔴 🔴 🔵 🔴 🔴 🔵 ❓',
    topic: 'Patterns',
  ),
  q('Which is heavier?', 'A car', [
    'A bicycle',
    'A ball',
    'A book',
  ], topic: 'Comparing'),
  q('Which is faster?', 'A car', [
    'A bicycle',
    'A snail',
    'A turtle',
  ], topic: 'Comparing'),
  qi(
    'What comes next?',
    ('⭐', 'Star'),
    [('🌙', 'Moon'), ('☀️', 'Sun')],
    visual: '⭐ 🌙 ☀️ ⭐ 🌙 ☀️ ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('🍎', 'Apple'),
    [('🍌', 'Banana'), ('🍇', 'Grapes')],
    visual: '🍎 🍌 🍌 🍎 🍌 🍌 ❓',
    topic: 'Patterns',
  ),
  qi(
    'Which one does not belong?',
    ('🚗', 'Car'),
    [('🐶', 'Dog'), ('🐱', 'Cat')],
    topic: 'Sorting',
  ),
  qi(
    'Which one does not belong?',
    ('🌳', 'Tree'),
    [('🍎', 'Apple'), ('🍌', 'Banana')],
    topic: 'Sorting',
  ),
  qi(
    'What comes next?',
    ('🚗', 'Car'),
    [('🚌', 'Bus'), ('🚲', 'Bicycle')],
    visual: '🚗 🚌 🚗 🚌 ❓',
    topic: 'Patterns',
  ),
  q('A fish lives in water. Where does it not live?', 'On a tree', [
    'In a pond',
    'In a river',
    'In the sea',
  ], topic: 'Reasoning'),
  q('What comes next? 5, 6, 7, ?', '8', ['4', '9', '10'], topic: 'Sequences'),
  q('What comes next? 2, 4, 6, ?', '8', ['7', '9', '10'], topic: 'Sequences'),
  q('What comes next? 5, 4, 3, ?', '2', ['1', '4', '6'], topic: 'Sequences'),
  q('Which one is not a fruit?', 'Carrot', [
    'Apple',
    'Mango',
    'Banana',
  ], topic: 'Sorting'),
  q('Which one is not an animal?', 'Chair', [
    'Cat',
    'Dog',
    'Cow',
  ], topic: 'Sorting'),
  q('Which one can fly?', 'A bird', [
    'A fish',
    'A dog',
    'A cow',
  ], topic: 'Sorting'),
  q('Which one can swim?', 'A fish', [
    'A cat',
    'A bird',
    'A cow',
  ], topic: 'Sorting'),
  q('Which one is round?', 'A ball', [
    'A box',
    'A book',
    'A door',
  ], topic: 'Shapes'),
  q('Which has more legs?', 'A dog', [
    'A bird',
    'A fish',
    'A snake',
  ], topic: 'Comparing'),
  q('Which is longer?', 'A train', [
    'A car',
    'A bike',
    'A shoe',
  ], topic: 'Comparing'),
  q('Which do you do first?', 'Wake up', [
    'Sleep',
    'Dream',
    'Snore',
  ], topic: 'Ordering'),
  q('Which do you do last at night?', 'Sleep', [
    'Brush your teeth',
    'Read a book',
    'Eat dinner',
  ], topic: 'Ordering'),
  qi(
    'What comes next?',
    ('🔺', 'Triangle'),
    [('🔻', 'Down triangle'), ('🔵', 'Blue circle')],
    visual: '🔺 🔺 🔻 🔺 🔺 🔻',
    topic: 'Patterns',
  ),
  q('Which one does not belong?', 'Garden', [
    'Kitchen',
    'Bathroom',
    'Bedroom',
  ], topic: 'Sorting'),
  q('Which one is missing? 1, 2, 4, 5', '3', [
    '6',
    '7',
    '8',
  ], topic: 'Sequences'),
  q('Which belongs in the kitchen?', 'A spoon', [
    'A pillow',
    'A blanket',
    'A toothbrush',
  ], topic: 'Sorting'),
  q('Which belongs in the bathroom?', 'Soap', [
    'A pan',
    'A pillow',
    'A book',
  ], topic: 'Sorting'),
  q('Which shape is the same as a square?', 'Square', [
    'Circle',
    'Triangle',
    'Star',
  ], topic: 'Shapes'),
  q(
    'What comes next?',
    'Green',
    ['Blue', 'Yellow', 'Red'],
    visual: '🟢 🟡 🟢 🟡',
    topic: 'Patterns',
  ),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> reasoningMiddle = [
  q('What comes next? 2, 4, 8, 16, ?', '32', [
    '20',
    '24',
    '30',
  ], topic: 'Patterns'),
  q('What comes next? 3, 6, 9, ?', '12', ['10', '11', '15'], topic: 'Patterns'),
  q('What comes next? 100, 90, 80, ?', '70', [
    '60',
    '75',
    '85',
  ], topic: 'Patterns'),
  q('What comes next? 1, 4, 9, 16, ?', '25', [
    '20',
    '24',
    '36',
  ], topic: 'Patterns'),
  q('What comes next? 1, 1, 2, 3, 5, ?', '8', [
    '6',
    '7',
    '10',
  ], topic: 'Patterns'),
  q('Which number does not belong?', '8', [
    '3',
    '5',
    '7',
  ], topic: 'Odd one out'),
  q('Which number does not belong?', '9', [
    '2',
    '4',
    '6',
  ], topic: 'Odd one out'),
  q('Which one does not belong?', 'Table', [
    'Cat',
    'Dog',
    'Cow',
  ], topic: 'Odd one out'),
  q('Which one does not belong?', 'Carrot', [
    'Apple',
    'Mango',
    'Banana',
  ], topic: 'Odd one out'),
  q('Which one does not belong?', 'Cube', [
    'Circle',
    'Square',
    'Triangle',
  ], topic: 'Odd one out'),
  q('Hand is to glove as foot is to what?', 'Sock', [
    'Hat',
    'Cup',
    'Book',
  ], topic: 'Analogies'),
  q('Bird is to nest as bee is to what?', 'Hive', [
    'Web',
    'Den',
    'Pond',
  ], topic: 'Analogies'),
  q('Doctor is to hospital as teacher is to what?', 'School', [
    'Market',
    'Station',
    'Farm',
  ], topic: 'Analogies'),
  q('Puppy is to dog as kitten is to what?', 'Cat', [
    'Cow',
    'Hen',
    'Goat',
  ], topic: 'Analogies'),
  q('Pen is to write as knife is to what?', 'Cut', [
    'Read',
    'Sing',
    'Jump',
  ], topic: 'Analogies'),
  qi(
    'What comes next?',
    ('🔵', 'Blue'),
    [('🔴', 'Red'), ('🟡', 'Yellow')],
    visual: '🔴 🔴 🔵 🔴 🔴 🔵 ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('🟡', 'Yellow'),
    [('🟢', 'Green'), ('🔵', 'Blue')],
    visual: '🟡 🟢 🟢 🟡 🟢 🟢 ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('🔴', 'Red'),
    [('🔵', 'Blue'), ('🟡', 'Yellow')],
    visual: '🔴 🔵 🟡 🔴 🔵 🟡 ❓',
    topic: 'Patterns',
  ),
  q('What comes next in the alphabet: A, C, E, ?', 'G', [
    'F',
    'H',
    'I',
  ], topic: 'Letters'),
  q('Which letter is missing: A, B, ?, D', 'C', [
    'E',
    'F',
    'G',
  ], topic: 'Letters'),
  q('Which number is between 10 and 15?', '12', [
    '7',
    '19',
    '21',
  ], topic: 'Ordering'),
  q('Which number is between 30 and 40?', '35', [
    '25',
    '45',
    '50',
  ], topic: 'Ordering'),
  q('If today is Monday, what is tomorrow?', 'Tuesday', [
    'Sunday',
    'Wednesday',
    'Friday',
  ], topic: 'Days'),
  q('If today is Friday, what was yesterday?', 'Thursday', [
    'Saturday',
    'Wednesday',
    'Monday',
  ], topic: 'Days'),
  q('A is taller than B. B is taller than C. Who is the tallest?', 'A', [
    'B',
    'C',
    'They are the same',
  ], topic: 'Logic'),
  q('Tom is older than Sam. Sam is older than Jo. Who is the youngest?', 'Jo', [
    'Tom',
    'Sam',
    'Tom and Sam',
  ], topic: 'Logic'),
  qi(
    'What comes next?',
    ('🔺', 'Triangle'),
    [('🔻', 'Down triangle'), ('🔵', 'Blue circle')],
    visual: '🔺 🔻 🔺 🔻',
    topic: 'Patterns',
  ),
  q('Which one does not belong?', 'Sunshine', [
    'Rain',
    'Snow',
    'Hail',
  ], topic: 'Odd one out'),
  qi(
    'What comes next?',
    ('🔺', 'Triangle'),
    [('🔵', 'Blue circle'), ('🟥', 'Square')],
    visual: '🔺 🔵 🟥 🔺 🔵 🟥 ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('⬅️', 'Left'),
    [('⬆️', 'Up'), ('➡️', 'Right')],
    visual: '⬆️ ➡️ ⬇️ ⬅️ ⬆️ ➡️ ⬇️ ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('⭐', 'Star'),
    [('🌙', 'Moon'), ('☀️', 'Sun')],
    visual: '⭐ 🌙 ☀️ ⭐ 🌙 ☀️ ❓',
    topic: 'Patterns',
  ),
  qi(
    'Which one does not belong?',
    ('🔺', 'Triangle'),
    [('🟥', 'Red square'), ('🟦', 'Blue square')],
    topic: 'Odd one out',
  ),
  qi(
    'Which one does not belong?',
    ('🍎', 'Apple'),
    [('🥕', 'Carrot'), ('🌽', 'Corn')],
    topic: 'Odd one out',
  ),
  q('Which one is used for measuring time?', 'A clock', [
    'A ruler',
    'A scale',
    'A cup',
  ], topic: 'Sorting'),
  q('What comes next? 12, 10, 8, ?', '6', ['4', '5', '7'], topic: 'Patterns'),
  q('What comes next? 5, 10, 15, ?', '20', [
    '16',
    '18',
    '25',
  ], topic: 'Patterns'),
  q('Which one is different?', 'Circle', [
    'Square',
    'Rectangle',
    'Triangle',
  ], topic: 'Odd one out'),
  q('Which shape has three sides?', 'Triangle', [
    'Square',
    'Circle',
    'Star',
  ], topic: 'Shapes'),
  q('Which is the largest two-digit number?', '99', [
    '90',
    '98',
    '100',
  ], topic: 'Numbers'),
  q('Which is the smallest three-digit number?', '100', [
    '99',
    '101',
    '110',
  ], topic: 'Numbers'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> reasoningBig = [
  q('What comes next? 2, 6, 12, 20, ?', '30', [
    '24',
    '28',
    '36',
  ], topic: 'Patterns'),
  q('What comes next? 3, 9, 27, ?', '81', [
    '54',
    '63',
    '72',
  ], topic: 'Patterns'),
  q('What comes next? 1, 8, 27, 64, ?', '125', [
    '100',
    '116',
    '144',
  ], topic: 'Patterns'),
  q('What comes next? 1, 2, 4, 7, 11, ?', '16', [
    '14',
    '15',
    '18',
  ], topic: 'Patterns'),
  q('What comes next? 20, 17, 14, ?', '11', [
    '10',
    '12',
    '13',
  ], topic: 'Patterns'),
  q('What comes next? 1, 1, 2, 6, 24, ?', '120', [
    '48',
    '96',
    '100',
  ], topic: 'Patterns'),
  q('Which number does not belong?', '9', [
    '2',
    '3',
    '5',
  ], topic: 'Odd one out'),
  q('Which number does not belong?', '20', [
    '4',
    '9',
    '16',
  ], topic: 'Odd one out'),
  qi(
    'What comes next?',
    ('➡️', 'Right'),
    [('⬆️', 'Up'), ('⬇️', 'Down')],
    visual: '⬆️ ⬆️ ➡️ ⬇️ ⬇️ ⬅️ ⬆️ ⬆️ ❓',
    topic: 'Patterns',
  ),
  q('Which one does not belong?', 'Wood', [
    'Copper',
    'Iron',
    'Silver',
  ], topic: 'Odd one out'),
  q('2 is to 8 as 3 is to what?', '27', ['9', '12', '18'], topic: 'Analogies'),
  qi(
    'What comes next?',
    ('🟡', 'Yellow'),
    [('🔴', 'Red'), ('🔵', 'Blue')],
    visual: '🔴 🔵 🟢 🟡 🔴 🔵 🟢 ❓',
    topic: 'Patterns',
  ),
  q('Author is to book as composer is to what?', 'Music', [
    'Painting',
    'Building',
    'Garden',
  ], topic: 'Analogies'),
  q('Eye is to see as ear is to what?', 'Hear', [
    'Smell',
    'Taste',
    'Touch',
  ], topic: 'Analogies'),
  qi(
    'What comes next?',
    ('🔺', 'Triangle'),
    [('🔵', 'Blue circle'), ('🟥', 'Square')],
    visual: '🔺 🔺 🔵 🔵 🔵 🔺 🔺 🔵 🔵 🔵 ❓',
    topic: 'Patterns',
  ),
  qi(
    'What comes next?',
    ('🍎', 'Apple'),
    [('🍌', 'Banana'), ('🍇', 'Grapes')],
    visual: '🍎 🍌 🍌 🍎 🍎 🍌 🍌 🍌 ❓',
    topic: 'Patterns',
  ),
  q('Which is heavier?', 'They weigh the same', [
    '1 kg of iron',
    '1 kg of cotton',
    'It depends on the colour',
  ], topic: 'Logic'),
  q('Which is more water?', '1 litre', [
    '750 ml',
    '500 ml',
    '250 ml',
  ], topic: 'Comparing'),
  q('Which is longer?', '1 metre', [
    '90 cm',
    '80 cm',
    '70 cm',
  ], topic: 'Comparing'),
  q('Which is more: half of 20 or a quarter of 40?', 'They are the same', [
    'Half of 20',
    'A quarter of 40',
    'Half of 20 is smaller',
  ], topic: 'Fractions'),
  q('Which fraction is the smallest?', '1/4', [
    '3/4',
    '1/2',
    '2/3',
  ], topic: 'Fractions'),
  q('Which fraction is the largest?', '1/2', [
    '1/3',
    '1/8',
    '1/10',
  ], topic: 'Fractions'),
  q('A is twice B. B is 5. What is A?', '10', [
    '7',
    '15',
    '25',
  ], topic: 'Logic'),
  q('A number plus 7 is 15. What is the number?', '8', [
    '7',
    '9',
    '22',
  ], topic: 'Logic'),
  q('A number times 3 is 27. What is the number?', '9', [
    '6',
    '8',
    '24',
  ], topic: 'Logic'),
  q('If 5 pens cost 50 coins, what does one pen cost?', '10 coins', [
    '5 coins',
    '45 coins',
    '55 coins',
  ], topic: 'Logic'),
  q('A train goes 60 km in one hour. How far in two hours?', '120 km', [
    '90 km',
    '100 km',
    '180 km',
  ], topic: 'Logic'),
  q('You have 3 apples, buy 2 more, then eat 1. How many are left?', '4', [
    '3',
    '5',
    '6',
  ], topic: 'Logic'),
  qi(
    'Which one does not belong?',
    ('🐟', 'Fish'),
    [('🐬', 'Dolphin'), ('🐋', 'Whale')],
    topic: 'Odd one out',
  ),
  q('If the time is 3:15, how many minutes past 3 is it?', '15', [
    '3',
    '30',
    '45',
  ], topic: 'Time'),
  qi(
    'Which one does not belong?',
    ('🟥', 'Red square'),
    [('🔴', 'Red circle'), ('🔵', 'Blue circle')],
    topic: 'Odd one out',
  ),
  qi(
    'Which one does not belong?',
    ('🚲', 'Bicycle'),
    [('🌳', 'Tree'), ('🌸', 'Flower')],
    topic: 'Odd one out',
  ),
  q('What comes next? A, B, D, G, ?', 'K', ['I', 'J', 'L'], topic: 'Letters'),
  q('What comes next? Z, X, V, T, ?', 'R', ['S', 'Q', 'P'], topic: 'Letters'),
  q('Which number is missing? 4, 9, ?, 25, 36', '16', [
    '14',
    '15',
    '20',
  ], topic: 'Patterns'),
  q('Which number is missing? 2, 3, 5, 7, ?, 13', '11', [
    '8',
    '9',
    '10',
  ], topic: 'Patterns'),
  q('Which decimal is the same as one half?', '0.5', [
    '0.2',
    '0.05',
    '5.0',
  ], topic: 'Numbers'),
  q('Which is greater?', '0.7', ['0.65', '0.6', '0.07'], topic: 'Numbers'),
  q('Which one does not belong?', 'Litre', [
    'Metre',
    'Centimetre',
    'Kilometre',
  ], topic: 'Odd one out'),
  qi(
    'What comes next?',
    ('🍇', 'Grapes'),
    [('🍎', 'Apple'), ('🍌', 'Banana')],
    visual: '🍇 🍇 🍎 🍌 🍇 🍇 🍎 🍌 ❓',
    topic: 'Patterns',
  ),
];
