import 'dart:math';

import '../content_language.dart';
import '../models.dart';
import 'helpers.dart';

/// Maths content, split by level.
///
/// Maths also builds five random questions for every session, so a child can
/// play again and again without seeing the same sheet. The fixed lists below
/// are mixed in with the random ones.

final Random _rnd = Random();

/// Makes a 4-option number question. The wrong answers are numbers near the
/// right answer, so the child has to think instead of just reading.
Question _numberQuestion(
  String prompt,
  int answer, {
  String? visual,
  String? topic,
  String? explanation,
}) {
  final numbers = <int>{answer};
  while (numbers.length < 4) {
    final d = answer + _rnd.nextInt(9) - 4;
    if (d >= 0) numbers.add(d);
  }
  final list = numbers.toList()..shuffle(_rnd);
  return Question(
    prompt: prompt,
    visual: visual,
    topic: topic,
    explanation: explanation,
    options: [for (final n in list) Option('$n')],
    answer: list.indexOf(answer),
  );
}

/// Five easy random maths questions for Little (ages 3 to 5).
List<Question> _randomLittle() {
  final out = <Question>[];

  // 1. Counting pictures.
  final count = 1 + _rnd.nextInt(5);
  final picture = ['🍎', '🐶', '⭐', '🌸', '🐟'][_rnd.nextInt(5)];
  out.add(
    _numberQuestion(
      'How many are there?',
      count,
      visual: List.filled(count, picture).join(' '),
      topic: 'Counting',
    ),
  );

  // 2. Adding small numbers (the answer is 5 or less).
  final a = 1 + _rnd.nextInt(3);
  final b = 1 + _rnd.nextInt(4 - a);
  out.add(
    _numberQuestion(
      '$a + $b = ?',
      a + b,
      topic: 'Adding numbers',
      explanation: '$a + $b = ${a + b}',
    ),
  );

  // 3. Which number is bigger?
  final p = 1 + _rnd.nextInt(8);
  final q = p + 1 + _rnd.nextInt(3);
  final flip = _rnd.nextBool();
  out.add(
    Question(
      prompt: 'Which number is bigger?',
      topic: 'Which number is bigger',
      options: flip
          ? [Option('$q'), Option('$p')]
          : [Option('$p'), Option('$q')],
      answer: flip ? 0 : 1,
    ),
  );

  // 4. Number after.
  final n = 1 + _rnd.nextInt(9);
  out.add(
    _numberQuestion(
      mathsAfter(n),
      n + 1,
      topic: 'Number order',
      explanation: '$n + 1 = ${n + 1}',
    ),
  );

  // 5. Number before.
  final m = 2 + _rnd.nextInt(9);
  out.add(
    _numberQuestion(
      mathsBefore(m),
      m - 1,
      topic: 'Number order',
      explanation: '$m - 1 = ${m - 1}',
    ),
  );

  return out;
}

/// Five random maths questions for Middle (ages 6 to 7): adding and taking
/// away within 20, skip counting, doubling and halves.
List<Question> _randomMiddle() {
  final out = <Question>[];

  // 1. Adding up to 20.
  final a = 2 + _rnd.nextInt(9);
  final b = 2 + _rnd.nextInt(19 - a);
  out.add(
    _numberQuestion(
      '$a + $b = ?',
      a + b,
      topic: 'Adding numbers',
      explanation: '$a + $b = ${a + b}',
    ),
  );

  // 2. Taking away.
  final c = 8 + _rnd.nextInt(13);
  final d = 1 + _rnd.nextInt(c - 1);
  out.add(
    _numberQuestion(
      '$c - $d = ?',
      c - d,
      topic: 'Taking away',
      explanation: '$c - $d = ${c - d}',
    ),
  );

  // 3. Skip counting in twos, fives or tens.
  final step = [2, 5, 10][_rnd.nextInt(3)];
  final start = step * (1 + _rnd.nextInt(5));
  out.add(
    _numberQuestion(
      mathsNext('$start, ${start + step}, ${start + step * 2}, ?'),
      start + step * 3,
      topic: 'Skip counting',
      explanation:
          '$start, ${start + step}, ${start + step * 2}, '
          '${start + step * 3}',
    ),
  );

  // 4. Doubling.
  final e = 2 + _rnd.nextInt(9);
  out.add(
    _numberQuestion(
      mathsDouble(e),
      e * 2,
      topic: 'Doubling',
      explanation: '$e + $e = ${e * 2}',
    ),
  );

  // 5. Halves of even numbers.
  final f = 2 * (2 + _rnd.nextInt(9));
  out.add(
    _numberQuestion(
      mathsHalf(f),
      f ~/ 2,
      topic: 'Halves',
      explanation: '$f ÷ 2 = ${f ~/ 2}',
    ),
  );

  return out;
}

/// Five harder random maths questions for Big (ages 8 to 9): times tables,
/// division, rounding and place value.
List<Question> _randomBig() {
  final out = <Question>[];

  // 1. Times tables up to 10 x 10.
  final e = 2 + _rnd.nextInt(9);
  final f = 2 + _rnd.nextInt(9);
  out.add(
    _numberQuestion(
      '$e × $f = ?',
      e * f,
      topic: 'Times tables',
      explanation: '$e × $f = ${e * f}',
    ),
  );

  // 2. Division that divides exactly.
  final g = 2 + _rnd.nextInt(9);
  final h = 2 + _rnd.nextInt(9);
  out.add(
    _numberQuestion(
      '${g * h} ÷ $g = ?',
      h,
      topic: 'Division',
      explanation: '${g * h} ÷ $g = $h',
    ),
  );

  // 3. Adding two-digit numbers.
  final a = 12 + _rnd.nextInt(70);
  final b = 11 + _rnd.nextInt(70);
  out.add(
    _numberQuestion(
      '$a + $b = ?',
      a + b,
      topic: 'Adding numbers',
      explanation: '$a + $b = ${a + b}',
    ),
  );

  // 4. Taking away two-digit numbers.
  final c = 40 + _rnd.nextInt(60);
  final d = 10 + _rnd.nextInt(c - 20);
  out.add(
    _numberQuestion(
      '$c - $d = ?',
      c - d,
      topic: 'Taking away',
      explanation: '$c - $d = ${c - d}',
    ),
  );

  // 5. Rounding to the nearest ten.
  final n = 11 + _rnd.nextInt(89);
  final rounded = (n / 10).round() * 10;
  out.add(
    _numberQuestion(
      mathsRoundTen(n),
      rounded,
      topic: 'Rounding',
      explanation: '${rounded ~/ 10} × 10 = $rounded',
    ),
  );

  return out;
}

/// Everything the app uses for one maths session at [level].
///
/// The random questions can repeat a fixed question's prompt, so the result
/// is filtered to keep one of each prompt. That stops a single session from
/// showing the same question twice.
List<Question> mathsSession(Level level) {
  final all = switch (level) {
    Level.little => [..._randomLittle(), ...mathsLittle],
    Level.middle => [..._randomMiddle(), ...mathsMiddle],
    Level.big => [..._randomBig(), ...mathsBig],
  };
  final seen = <String>{};
  return [
    for (final question in all)
      if (seen.add(question.prompt)) question,
  ];
}

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> mathsLittle = [
  q('How many sides does a triangle have?', '3', [
    '2',
    '4',
    '5',
  ], topic: 'Shapes'),
  q('How many sides does a square have?', '4', [
    '3',
    '5',
    '6',
  ], topic: 'Shapes'),
  qi(
    'Which shape is round?',
    ('🔴', 'Circle'),
    [('🟥', 'Square'), ('🔺', 'Triangle'), ('⭐', 'Star')],
    topic: 'Shapes',
  ),
  qi(
    'Which shape has three sides?',
    ('🔺', 'Triangle'),
    [('🔴', 'Circle'), ('🟥', 'Square'), ('⭐', 'Star')],
    topic: 'Shapes',
  ),
  q('How many wheels does a car have?', '4', [
    '2',
    '3',
    '6',
  ], topic: 'Counting'),
  q('How many fingers are on one hand?', '5', [
    '3',
    '4',
    '6',
  ], topic: 'Counting'),
  q(
    'How many fish can you see?',
    '4',
    ['2', '3', '5'],
    visual: '🐟 🐟 🐟 🐟',
    topic: 'Counting',
  ),
  q(
    'How many stars can you see?',
    '5',
    ['3', '4', '6'],
    visual: '⭐ ⭐ ⭐ ⭐ ⭐',
    topic: 'Counting',
  ),
  q('Which number is the smallest?', '1', [
    '4',
    '7',
    '9',
  ], topic: 'Number order'),
  q('Which number is the biggest?', '8', [
    '2',
    '5',
    '3',
  ], topic: 'Number order'),
  q('What number comes after 3?', '4', ['2', '5', '6'], topic: 'Number order'),
  q('1 + 1 = ?', '2', ['1', '3', '4'], topic: 'Adding numbers'),
  q('2 + 1 = ?', '3', ['1', '2', '4'], topic: 'Adding numbers'),
  q('5 - 1 = ?', '4', ['3', '5', '6'], topic: 'Taking away'),
  q('How many legs does a dog have?', '4', ['2', '3', '6'], topic: 'Counting'),
  q('Which is heavier?', 'An elephant', [
    'A feather',
    'A leaf',
    'A balloon',
  ], topic: 'Comparing'),
  q('Which is taller?', 'A tree', [
    'A flower',
    'A cup',
    'A shoe',
  ], topic: 'Comparing'),
  q('Which is bigger?', 'A bus', [
    'A car',
    'A bike',
    'A cup',
  ], topic: 'Comparing'),
  qi(
    'Which shape has no corners?',
    ('🔴', 'Circle'),
    [('🟥', 'Square'), ('🔺', 'Triangle'), ('⭐', 'Star')],
    topic: 'Shapes',
  ),
  q(
    'How many dots can you see?',
    '3',
    ['2', '4', '5'],
    visual: '⚫ ⚫ ⚫',
    topic: 'Counting',
  ),
  qi(
    'What comes next?',
    ('🟡', 'Yellow'),
    [('🔴', 'Red'), ('🔵', 'Blue')],
    visual: '🟡 🔴 🟡 🔴',
    topic: 'Patterns',
  ),
  qi(
    'Which one is a fruit?',
    ('🍌', 'Banana'),
    [('🥕', 'Carrot'), ('🥦', 'Broccoli'), ('🥔', 'Potato')],
    topic: 'Sorting',
  ),
  qi(
    'Which one is an animal?',
    ('🐶', 'Dog'),
    [('🚗', 'Car'), ('🪑', 'Chair'), ('📘', 'Book')],
    topic: 'Sorting',
  ),
  q('How many eyes do you have?', '2', ['1', '3', '4'], topic: 'Counting'),
  q('How many ears do you have?', '2', ['1', '3', '4'], topic: 'Counting'),
  q('2 + 2 = ?', '4', ['3', '5', '6'], topic: 'Adding numbers'),
  q('3 + 1 = ?', '4', ['2', '5', '6'], topic: 'Adding numbers'),
  q('4 - 2 = ?', '2', ['1', '3', '4'], topic: 'Taking away'),
  q(
    'Which number is missing?',
    '3',
    ['2', '4', '5'],
    visual: '1, 2, ?, 4',
    topic: 'Number order',
  ),
  q(
    'Which number is missing?',
    '7',
    ['6', '8', '9'],
    visual: '5, 6, ?, 8',
    topic: 'Number order',
  ),
  q('How many corners does a triangle have?', '3', [
    '2',
    '4',
    '5',
  ], topic: 'Shapes'),
  q('Which is longer?', 'A snake', [
    'An ant',
    'A bee',
    'A fly',
  ], topic: 'Comparing'),
  q('Which is smaller?', 'A mouse', [
    'A horse',
    'A cow',
    'An elephant',
  ], topic: 'Comparing'),
  q('How many fingers are on two hands?', '10', [
    '5',
    '8',
    '9',
  ], topic: 'Counting'),
  qi(
    'A ball looks like which shape?',
    ('🔴', 'Circle'),
    [('🟥', 'Square'), ('🔺', 'Triangle')],
    topic: 'Shapes',
  ),
  q(
    'How many birds can you see?',
    '6',
    ['4', '5', '7'],
    visual: '🐤 🐤 🐤 🐤 🐤 🐤',
    topic: 'Counting',
  ),
  q('Which number comes before 5?', '4', [
    '3',
    '6',
    '7',
  ], topic: 'Number order'),
  q('1 + 2 = ?', '3', ['2', '4', '5'], topic: 'Adding numbers'),
  qi(
    'Which one is a star?',
    ('⭐', 'Star'),
    [('🔴', 'Circle'), ('🟥', 'Square'), ('🔺', 'Triangle')],
    topic: 'Shapes',
  ),
  q('How many wheels does a bicycle have?', '2', [
    '3',
    '4',
    '5',
  ], topic: 'Counting'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> mathsMiddle = [
  q('6 + 3 = ?', '9', ['8', '10', '11'], topic: 'Adding numbers'),
  q('8 + 7 = ?', '15', ['13', '14', '16'], topic: 'Adding numbers'),
  q('12 - 5 = ?', '7', ['6', '8', '9'], topic: 'Taking away'),
  q('9 - 4 = ?', '5', ['4', '6', '7'], topic: 'Taking away'),
  q('10 + 10 = ?', '20', ['10', '15', '25'], topic: 'Adding numbers'),
  q('What is double 6?', '12', ['10', '11', '14'], topic: 'Doubling'),
  q('What is half of 10?', '5', ['2', '4', '6'], topic: 'Halves'),
  q('What is half of 8?', '4', ['2', '3', '5'], topic: 'Halves'),
  q('What comes next? 2, 4, 6, ?, 10', '8', [
    '7',
    '9',
    '11',
  ], topic: 'Skip counting'),
  q('What comes next? 5, 10, 15, ?, 25', '20', [
    '18',
    '22',
    '30',
  ], topic: 'Skip counting'),
  q('Which number is even?', '8', ['7', '9', '5'], topic: 'Even and odd'),
  q('3 × 2 = ?', '6', ['5', '7', '8'], topic: 'Times tables'),
  q('4 × 5 = ?', '20', ['15', '18', '24'], topic: 'Times tables'),
  q('5 × 5 = ?', '25', ['20', '24', '30'], topic: 'Times tables'),
  q('Which number is bigger?', '43', [
    '34',
    '33',
    '24',
  ], topic: 'Comparing numbers'),
  q('Which number is smaller?', '58', [
    '85',
    '78',
    '68',
  ], topic: 'Comparing numbers'),
  q('What number comes after 39?', '40', [
    '38',
    '41',
    '49',
  ], topic: 'Number order'),
  q('What number comes before 50?', '49', [
    '48',
    '51',
    '60',
  ], topic: 'Number order'),
  q('How many minutes are in an hour?', '60', [
    '30',
    '50',
    '100',
  ], topic: 'Time'),
  q('How many days are in a week?', '7', ['5', '6', '8'], topic: 'Time'),
  q('How many months are in a year?', '12', ['10', '11', '13'], topic: 'Time'),
  q('How many sides does a pentagon have?', '5', [
    '4',
    '6',
    '7',
  ], topic: 'Shapes'),
  q('How many sides does a hexagon have?', '6', [
    '5',
    '7',
    '8',
  ], topic: 'Shapes'),
  qi(
    'Which shape has four equal sides?',
    ('🟥', 'Square'),
    [('🔵', 'Circle'), ('🔺', 'Triangle'), ('⭐', 'Star')],
    topic: 'Shapes',
  ),
  q(
    "The big hand points to 12 and the small hand to 3. What time is it?",
    "3 o'clock",
    ["12 o'clock", "6 o'clock", "9 o'clock"],
    topic: 'Time',
  ),
  q('A pencil costs 2 coins. How much do 2 pencils cost?', '4 coins', [
    '2 coins',
    '3 coins',
    '6 coins',
  ], topic: 'Money'),
  q('Which holds more water?', 'A bucket', [
    'A cup',
    'A spoon',
    'A glass',
  ], topic: 'Measuring'),
  q('7 + 8 = ?', '15', ['14', '16', '17'], topic: 'Adding numbers'),
  q('20 - 8 = ?', '12', ['10', '11', '13'], topic: 'Taking away'),
  q('15 + 5 = ?', '20', ['18', '19', '25'], topic: 'Adding numbers'),
  q('100 - 10 = ?', '90', ['80', '89', '91'], topic: 'Taking away'),
  q('What is 10 more than 30?', '40', ['20', '35', '50'], topic: 'Place value'),
  q('What is 10 less than 70?', '60', ['50', '65', '80'], topic: 'Place value'),
  q('Which number is between 20 and 22?', '21', [
    '19',
    '23',
    '24',
  ], topic: 'Number order'),
  q('2 + 2 + 2 = ?', '6', ['4', '5', '8'], topic: 'Adding numbers'),
  q('5 + 5 + 5 = ?', '15', ['10', '12', '20'], topic: 'Adding numbers'),
  q('Which number does not belong?', '7', [
    '2',
    '4',
    '6',
  ], topic: 'Even and odd'),
  q('How many tens are in 40?', '4', ['3', '5', '40'], topic: 'Place value'),
  q('Which number has 3 tens and 5 ones?', '35', [
    '53',
    '30',
    '15',
  ], topic: 'Place value'),
  q('Which is the smallest number?', '19', [
    '91',
    '29',
    '90',
  ], topic: 'Comparing numbers'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> mathsBig = [
  q('7 × 8 = ?', '56', ['48', '54', '64'], topic: 'Times tables'),
  q('9 × 6 = ?', '54', ['45', '56', '63'], topic: 'Times tables'),
  q('12 × 4 = ?', '48', ['36', '44', '52'], topic: 'Times tables'),
  q('72 ÷ 8 = ?', '9', ['7', '8', '12'], topic: 'Division'),
  q('45 ÷ 5 = ?', '9', ['5', '8', '10'], topic: 'Division'),
  q('100 ÷ 4 = ?', '25', ['20', '24', '40'], topic: 'Division'),
  q('What is half of 20?', '10', ['5', '15', '40'], topic: 'Fractions'),
  q('What is one quarter of 12?', '3', ['2', '4', '6'], topic: 'Fractions'),
  q('What is one third of 9?', '3', ['2', '4', '6'], topic: 'Fractions'),
  q('What is three quarters of 8?', '6', ['3', '4', '5'], topic: 'Fractions'),
  q('Which fraction is bigger?', '1/2', [
    '1/4',
    '1/8',
    '1/10',
  ], topic: 'Fractions'),
  q('25 + 37 = ?', '62', ['52', '58', '72'], topic: 'Adding numbers'),
  q('84 - 49 = ?', '35', ['34', '45', '55'], topic: 'Taking away'),
  q('130 + 70 = ?', '200', ['190', '210', '230'], topic: 'Adding numbers'),
  q('500 - 250 = ?', '250', ['150', '200', '350'], topic: 'Taking away'),
  q('6 × 7 = ?', '42', ['36', '48', '54'], topic: 'Times tables'),
  q('8 × 9 = ?', '72', ['63', '64', '81'], topic: 'Times tables'),
  q('What is 47 rounded to the nearest ten?', '50', [
    '40',
    '45',
    '60',
  ], topic: 'Rounding'),
  q('What is 83 rounded to the nearest ten?', '80', [
    '70',
    '85',
    '90',
  ], topic: 'Rounding'),
  q('What is 268 rounded to the nearest ten?', '270', [
    '260',
    '300',
    '250',
  ], topic: 'Rounding'),
  q('A square has sides of 5 cm. What is its perimeter?', '20 cm', [
    '10 cm',
    '15 cm',
    '25 cm',
  ], topic: 'Perimeter'),
  q('A rectangle is 6 cm by 4 cm. What is its perimeter?', '20 cm', [
    '10 cm',
    '24 cm',
    '28 cm',
  ], topic: 'Perimeter'),
  q('A rectangle is 5 cm by 3 cm. What is its area?', '15 square cm', [
    '8 square cm',
    '16 square cm',
    '30 square cm',
  ], topic: 'Area'),
  q('How many sides does an octagon have?', '8', [
    '6',
    '7',
    '9',
  ], topic: 'Shapes'),
  q('How many degrees are in a right angle?', '90', [
    '45',
    '180',
    '360',
  ], topic: 'Angles'),
  q('How many degrees are in a full turn?', '360', [
    '90',
    '180',
    '270',
  ], topic: 'Angles'),
  q('Which of these numbers is prime?', '7', [
    '9',
    '15',
    '21',
  ], topic: 'Prime numbers'),
  q('Is 37 even or odd?', 'Odd', [
    'Even',
    'Both',
    'Neither',
  ], topic: 'Even and odd'),
  q('What comes next? 2, 4, 8, 16, ?', '32', [
    '24',
    '30',
    '36',
  ], topic: 'Patterns'),
  q('What comes next? 100, 90, 80, ?', '70', [
    '60',
    '75',
    '85',
  ], topic: 'Patterns'),
  q('What comes next? 3, 6, 9, 12, ?', '15', [
    '13',
    '14',
    '16',
  ], topic: 'Patterns'),
  q('What comes next? 1, 4, 9, 16, ?', '25', [
    '20',
    '24',
    '36',
  ], topic: 'Patterns'),
  q('How many minutes are in 2 hours?', '120', [
    '60',
    '100',
    '140',
  ], topic: 'Time'),
  q('What time is 45 minutes after 3:00?', '3:45', [
    '3:15',
    '4:15',
    '4:45',
  ], topic: 'Time'),
  q('What time is 30 minutes before 10:00?', '9:30', [
    '9:00',
    '10:30',
    '11:30',
  ], topic: 'Time'),
  q(
    'A book costs 45 coins and a pen costs 15 coins. What is the total?',
    '60 coins',
    ['50 coins', '55 coins', '70 coins'],
    topic: 'Money',
  ),
  q('You have 100 coins and spend 65. How much is left?', '35 coins', [
    '25 coins',
    '45 coins',
    '55 coins',
  ], topic: 'Money'),
  q('How many grams are in a kilogram?', '1000', [
    '100',
    '500',
    '10000',
  ], topic: 'Measuring'),
  q('How many centimetres are in a metre?', '100', [
    '10',
    '50',
    '1000',
  ], topic: 'Measuring'),
  q('Which is heavier?', '2 kg', [
    '500 g',
    '750 g',
    '1 kg',
  ], topic: 'Measuring'),
];
