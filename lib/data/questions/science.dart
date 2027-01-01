import '../models.dart';
import 'helpers.dart';

/// Science and Body content, split by level.
///
/// Little starts with the body outline and the five senses, then hygiene,
/// plants, animals and materials. Middle adds body systems, the water cycle
/// and forces. Big adds cells, digestion, chemistry and earth science.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> scienceLittle = [
  qb('Can you show me your nose?', 'nose'),
  qb('Where is your tummy?', 'tummy'),
  qb('Point to your mouth!', 'mouth'),
  qb('Show me your head!', 'head'),
  qb('Show me your hand!', 'hand'),
  qb('Show me your eye!', 'eye'),
  qb('Show me your foot!', 'foot'),
  q('Which body part do we use to see?', 'Eyes', [
    'Ears',
    'Nose',
    'Tongue',
  ], topic: 'Senses'),
  q('Which body part do we use to hear?', 'Ears', [
    'Eyes',
    'Nose',
    'Feet',
  ], topic: 'Senses'),
  q('Which body part do we use to smell?', 'Nose', [
    'Eyes',
    'Ears',
    'Hands',
  ], topic: 'Senses'),
  q('Which body part do we use to taste?', 'Tongue', [
    'Eyes',
    'Ears',
    'Nose',
  ], topic: 'Senses'),
  q('How many noses do you have?', '1', ['2', '3', '4'], topic: 'Body'),
  q('How many hands do you have?', '2', ['1', '3', '4'], topic: 'Body'),
  q('Which body part do we use to chew food?', 'Teeth', [
    'Ears',
    'Hair',
    'Feet',
  ], topic: 'Body'),
  q('Which body part do we use to walk?', 'Legs', [
    'Ears',
    'Nose',
    'Hair',
  ], topic: 'Body'),
  q('Where does food go after we eat it?', 'The tummy', [
    'The hair',
    'The ears',
    'The feet',
  ], topic: 'Body'),
  q('What do we use to keep our hands clean?', 'Soap and water', [
    'Sand',
    'Paint',
    'Glue',
  ], topic: 'Hygiene'),
  q('What should we do after using the toilet?', 'Wash our hands', [
    'Eat food',
    'Play outside',
    'Go to sleep',
  ], topic: 'Hygiene'),
  q('What do we use to clean our teeth?', 'A toothbrush', [
    'A spoon',
    'A comb',
    'A cup',
  ], topic: 'Hygiene'),
  q('Which food is healthy?', 'Fruit', [
    'Sweets',
    'Chips',
    'Cola',
  ], topic: 'Healthy food'),
  q('Which drink is the healthiest?', 'Water', [
    'Cola',
    'Sugary juice',
    'A milkshake',
  ], topic: 'Healthy food'),
  q('Which one is a plant?', 'A tree', [
    'A dog',
    'A car',
    'A cup',
  ], topic: 'Plants'),
  q('Which one is an animal?', 'A cow', [
    'A tree',
    'A rock',
    'A chair',
  ], topic: 'Animals'),
  q('What do plants need to grow?', 'Water and sun', [
    'Sand and ice',
    'Stones and wind',
    'Oil and salt',
  ], topic: 'Plants'),
  q('What do plants grow from?', 'Seeds', [
    'Stones',
    'Eggs',
    'Leaves',
  ], topic: 'Plants'),
  q('Which part of a plant is usually green?', 'The leaf', [
    'The seed',
    'The soil',
    'The pot',
  ], topic: 'Plants'),
  q('Which animal can fly?', 'A bird', [
    'A fish',
    'A cow',
    'A snake',
  ], topic: 'Animals'),
  q('Which animal lives in water?', 'A fish', [
    'A cat',
    'A cow',
    'A bird',
  ], topic: 'Animals'),
  q('What do we call a baby dog?', 'A puppy', [
    'A kitten',
    'A calf',
    'A chick',
  ], topic: 'Animals'),
  q('What do we call a baby cat?', 'A kitten', [
    'A puppy',
    'A calf',
    'A chick',
  ], topic: 'Animals'),
  q('What do we call a baby cow?', 'A calf', [
    'A puppy',
    'A kitten',
    'A chick',
  ], topic: 'Animals'),
  q('What falls from clouds when it rains?', 'Water', [
    'Sand',
    'Leaves',
    'Stones',
  ], topic: 'Weather'),
  q('What do we see in the sky at night?', 'The moon and stars', [
    'The sun',
    'Sand clouds',
    'Trees',
  ], topic: 'Sky'),
  q('What gives us light and heat in the day?', 'The sun', [
    'The moon',
    'A lamp',
    'A star',
  ], topic: 'Sky'),
  q('What do we wear when it is cold?', 'A coat', [
    'A swimsuit',
    'Sandals',
    'Shorts',
  ], topic: 'Weather'),
  q('Which one is hot?', 'Fire', ['Ice', 'Snow', 'Water'], topic: 'Materials'),
  q('Which one is cold?', 'Ice', [
    'Fire',
    'The sun',
    'A lamp',
  ], topic: 'Materials'),
  q('Which object is soft?', 'A pillow', [
    'A rock',
    'A table',
    'A cup',
  ], topic: 'Materials'),
  q('Which object is hard?', 'A rock', [
    'A pillow',
    'Cotton',
    'A sponge',
  ], topic: 'Materials'),
  q('Which one floats on water?', 'A leaf', [
    'A stone',
    'A coin',
    'A spoon',
  ], topic: 'Materials'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> scienceMiddle = [
  q('How many senses do we have?', '5', ['3', '4', '6'], topic: 'Senses'),
  q('Which sense tells you something is hot?', 'Touch', [
    'Sight',
    'Hearing',
    'Smell',
  ], topic: 'Senses'),
  q('Which organ pumps blood?', 'The heart', [
    'The brain',
    'The lungs',
    'The liver',
  ], topic: 'Body'),
  q('Which organ helps you breathe?', 'The lungs', [
    'The heart',
    'The brain',
    'The stomach',
  ], topic: 'Body'),
  q('Which organ controls the body?', 'The brain', [
    'The heart',
    'The lungs',
    'The liver',
  ], topic: 'Body'),
  q('How many bones are in an adult body?', '206', [
    '106',
    '306',
    '406',
  ], topic: 'Body'),
  q('Which is the largest organ of the body?', 'The skin', [
    'The heart',
    'The brain',
    'The lungs',
  ], topic: 'Body'),
  q('What do red blood cells carry?', 'Oxygen', [
    'Water',
    'Sugar',
    'Salt',
  ], topic: 'Body'),
  q('Which food group gives us energy?', 'Carbohydrates', [
    'Vitamins',
    'Minerals',
    'Water',
  ], topic: 'Healthy food'),
  q('Which vitamin do we get from sunlight?', 'Vitamin D', [
    'Vitamin A',
    'Vitamin B',
    'Vitamin C',
  ], topic: 'Healthy food'),
  q('Which nutrient is found in milk?', 'Calcium', [
    'Iron',
    'Salt',
    'Sugar',
  ], topic: 'Healthy food'),
  q('Which animal eats only plants?', 'A cow', [
    'A lion',
    'A tiger',
    'An eagle',
  ], topic: 'Animals'),
  q('Which animal eats only meat?', 'A lion', [
    'A cow',
    'A goat',
    'A rabbit',
  ], topic: 'Animals'),
  q('Which animal eats both plants and meat?', 'A bear', [
    'A cow',
    'A deer',
    'A goat',
  ], topic: 'Animals'),
  q('Which animal is a mammal?', 'A whale', [
    'A fish',
    'A bird',
    'A snake',
  ], topic: 'Animals'),
  q('Which animal lays eggs?', 'A hen', [
    'A cow',
    'A dog',
    'A cat',
  ], topic: 'Animals'),
  q('Which animal is cold-blooded?', 'A snake', [
    'A dog',
    'A cow',
    'A cat',
  ], topic: 'Animals'),
  q('What do plants make using sunlight?', 'Food', [
    'Water',
    'Soil',
    'Air',
  ], topic: 'Plants'),
  q('Which gas do plants take in?', 'Carbon dioxide', [
    'Oxygen',
    'Nitrogen',
    'Helium',
  ], topic: 'Plants'),
  q('Which gas do plants give out?', 'Oxygen', [
    'Carbon dioxide',
    'Nitrogen',
    'Hydrogen',
  ], topic: 'Plants'),
  q('Which part of a plant carries water?', 'The stem', [
    'The flower',
    'The fruit',
    'The seed',
  ], topic: 'Plants'),
  q('Which part of a plant makes seeds?', 'The flower', [
    'The leaf',
    'The root',
    'The stem',
  ], topic: 'Plants'),
  q('What is it called when water turns into vapour?', 'Evaporation', [
    'Condensation',
    'Freezing',
    'Melting',
  ], topic: 'Water cycle'),
  q('What is it called when vapour turns back into water?', 'Condensation', [
    'Evaporation',
    'Freezing',
    'Melting',
  ], topic: 'Water cycle'),
  q('What is falling rain called?', 'Precipitation', [
    'Evaporation',
    'Condensation',
    'Collection',
  ], topic: 'Water cycle'),
  q('Which one is a solid?', 'Ice', [
    'Water',
    'Steam',
    'Air',
  ], topic: 'Materials'),
  q('Which one is a gas?', 'Steam', [
    'Ice',
    'Water',
    'Sand',
  ], topic: 'Materials'),
  q('Which material is magnetic?', 'Iron', [
    'Wood',
    'Plastic',
    'Glass',
  ], topic: 'Materials'),
  q('Which material conducts electricity?', 'Copper', [
    'Rubber',
    'Wood',
    'Plastic',
  ], topic: 'Materials'),
  q('Which material is an insulator?', 'Rubber', [
    'Copper',
    'Iron',
    'Steel',
  ], topic: 'Materials'),
  q('Which force pulls things to the ground?', 'Gravity', [
    'Friction',
    'Magnetism',
    'Electricity',
  ], topic: 'Forces'),
  q('Which force slows a rolling ball?', 'Friction', [
    'Gravity',
    'Magnetism',
    'Electricity',
  ], topic: 'Forces'),
  q('Which one is a source of light?', 'The sun', [
    'A book',
    'A chair',
    'A cup',
  ], topic: 'Light'),
  q('Which one is a source of sound?', 'A drum', [
    'A pillow',
    'A cup',
    'A sock',
  ], topic: 'Sound'),
  q('How many planets are in our solar system?', '8', [
    '7',
    '9',
    '10',
  ], topic: 'Space'),
  q('Which planet is closest to the Sun?', 'Mercury', [
    'Earth',
    'Mars',
    'Venus',
  ], topic: 'Space'),
  q('What is the Moon?', 'A natural satellite of Earth', [
    'A planet',
    'A star',
    'The Sun',
  ], topic: 'Space'),
  q('What causes day and night?', 'Earth spinning', [
    'The Moon moving',
    'Clouds',
    'Rain',
  ], topic: 'Space'),
  q('Which season comes after winter?', 'Spring', [
    'Summer',
    'Autumn',
    'Monsoon',
  ], topic: 'Seasons'),
  q('What do we call animals that live in water?', 'Aquatic animals', [
    'Land animals',
    'Flying animals',
    'Desert animals',
  ], topic: 'Animals'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> scienceBig = [
  q('What is the powerhouse of the cell?', 'The mitochondria', [
    'The nucleus',
    'The cell wall',
    'The cytoplasm',
  ], topic: 'Cells'),
  q('What is the basic unit of life?', 'The cell', [
    'The atom',
    'The organ',
    'The bone',
  ], topic: 'Cells'),
  q('Which system carries blood around the body?', 'The circulatory system', [
    'The digestive system',
    'The nervous system',
    'The skeletal system',
  ], topic: 'Body systems'),
  q('Which system helps us breathe?', 'The respiratory system', [
    'The circulatory system',
    'The digestive system',
    'The skeletal system',
  ], topic: 'Body systems'),
  q('Which system supports the body?', 'The skeletal system', [
    'The digestive system',
    'The nervous system',
    'The respiratory system',
  ], topic: 'Body systems'),
  q('Which muscle helps us breathe?', 'The diaphragm', [
    'The biceps',
    'The heart',
    'The tongue',
  ], topic: 'Body systems'),
  q('What do the kidneys do?', 'Filter the blood', [
    'Pump the blood',
    'Store food',
    'Make bones',
  ], topic: 'Body systems'),
  q('Which organ makes bile?', 'The liver', [
    'The heart',
    'The lungs',
    'The brain',
  ], topic: 'Body systems'),
  q('Where is most food absorbed?', 'The small intestine', [
    'The stomach',
    'The large intestine',
    'The mouth',
  ], topic: 'Digestion'),
  q('Which acid is found in the stomach?', 'Hydrochloric acid', [
    'Citric acid',
    'Acetic acid',
    'Sulphuric acid',
  ], topic: 'Digestion'),
  q('What are the tiny air sacs in the lungs called?', 'Alveoli', [
    'Bronchi',
    'Veins',
    'Neurons',
  ], topic: 'Body systems'),
  q('Which blood cells fight infection?', 'White blood cells', [
    'Red blood cells',
    'Platelets',
    'Plasma',
  ], topic: 'Body systems'),
  q('What is the longest bone in the body?', 'The femur', [
    'The humerus',
    'The tibia',
    'The skull',
  ], topic: 'Bones'),
  q('What is the smallest bone in the body?', 'The stapes', [
    'The femur',
    'The rib',
    'The toe bone',
  ], topic: 'Bones'),
  q('How many teeth does an adult have?', '32', [
    '20',
    '28',
    '36',
  ], topic: 'Body'),
  q('Which vitamin helps blood clot?', 'Vitamin K', [
    'Vitamin A',
    'Vitamin C',
    'Vitamin D',
  ], topic: 'Healthy food'),
  q('Which vitamin deficiency causes scurvy?', 'Vitamin C', [
    'Vitamin A',
    'Vitamin D',
    'Vitamin K',
  ], topic: 'Healthy food'),
  q('What is photosynthesis?', 'Plants making food using sunlight', [
    'Animals eating plants',
    'Water turning into steam',
    'Roots drinking water',
  ], topic: 'Plants'),
  q('Which pigment makes leaves green?', 'Chlorophyll', [
    'Melanin',
    'Haemoglobin',
    'Carotene',
  ], topic: 'Plants'),
  q('What is the loss of water vapour from leaves called?', 'Transpiration', [
    'Respiration',
    'Condensation',
    'Photosynthesis',
  ], topic: 'Plants'),
  q('Which part of a flower makes pollen?', 'The stamen', [
    'The pistil',
    'The petal',
    'The sepal',
  ], topic: 'Plants'),
  q('What is pollination?', 'Pollen moving to another flower', [
    'Seeds falling to the ground',
    'Water moving up the stem',
    'Leaves making food',
  ], topic: 'Plants'),
  q('Which state of matter has a fixed shape?', 'Solid', [
    'Liquid',
    'Gas',
    'Plasma',
  ], topic: 'Materials'),
  q('What happens to water at 0 degrees Celsius?', 'It freezes', [
    'It boils',
    'It evaporates',
    'It disappears',
  ], topic: 'Materials'),
  q('What is the boiling point of water?', '100 degrees Celsius', [
    '0 degrees Celsius',
    '50 degrees Celsius',
    '200 degrees Celsius',
  ], topic: 'Materials'),
  q('What is a mixture of two metals called?', 'An alloy', [
    'A compound',
    'A solution',
    'A crystal',
  ], topic: 'Materials'),
  q('What is the pH of pure water?', '7', ['1', '5', '14'], topic: 'Materials'),
  q('Which gas is most abundant in air?', 'Nitrogen', [
    'Oxygen',
    'Carbon dioxide',
    'Hydrogen',
  ], topic: 'Materials'),
  q('What is the speed of light?', 'About 300,000 km per second', [
    'About 300 km per second',
    'About 30,000 km per hour',
    'About 1,000 km per hour',
  ], topic: 'Physics'),
  q('Which planet is called the Red Planet?', 'Mars', [
    'Venus',
    'Jupiter',
    'Mercury',
  ], topic: 'Space'),
  q('Which force keeps planets in orbit?', 'Gravity', [
    'Friction',
    'Magnetism',
    'Air pressure',
  ], topic: 'Space'),
  q('What is a solar eclipse?', 'The Moon blocks the Sun', [
    'The Sun blocks the Moon',
    'Earth blocks the Sun',
    'The Moon blocks Earth',
  ], topic: 'Space'),
  q('Which is the nearest star to Earth?', 'The Sun', [
    'Sirius',
    'The North Star',
    'Alpha Centauri',
  ], topic: 'Space'),
  q('Which layer of Earth do we live on?', 'The crust', [
    'The mantle',
    'The outer core',
    'The inner core',
  ], topic: 'Earth'),
  q('What causes earthquakes?', 'Moving tectonic plates', [
    'Heavy rain',
    'Strong wind',
    'High waves',
  ], topic: 'Earth'),
  q('Which instrument measures earthquakes?', 'A seismograph', [
    'A barometer',
    'A thermometer',
    'A telescope',
  ], topic: 'Earth'),
  q('What drives the water cycle?', 'The Sun', [
    'The Moon',
    'The wind',
    'The soil',
  ], topic: 'Earth'),
  q('Which energy comes from the Sun?', 'Solar energy', [
    'Coal energy',
    'Wind energy',
    'Nuclear energy',
  ], topic: 'Energy'),
  q('Which one is a renewable resource?', 'Sunlight', [
    'Coal',
    'Petrol',
    'Natural gas',
  ], topic: 'Energy'),
  q('What is the study of living things called?', 'Biology', [
    'Geology',
    'Astronomy',
    'Chemistry',
  ], topic: 'Science'),
];
