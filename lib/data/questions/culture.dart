import '../models.dart';
import 'helpers.dart';

/// Culture content, split by level.
///
/// Culture here means the everyday things people share: festivals, food,
/// clothes, music, languages, art and the ways we greet each other. The tone
/// stays warm and curious. Nothing says one way of life is better than another.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> cultureLittle = [
  q('What do we say when we meet someone?', 'Hello', [
    'Goodbye',
    'Sorry',
    'Please',
  ], topic: 'Greetings'),
  q('What do we say when we get a gift?', 'Thank you', [
    'Go away',
    'Hurry up',
    'Good night',
  ], topic: 'Greetings'),
  q('What do we say when we hurt someone by mistake?', 'Sorry', [
    'Hello',
    'Well done',
    'Good morning',
  ], topic: 'Greetings'),
  q('Which festival is called the festival of lights?', 'Diwali', [
    'Easter',
    'Halloween',
    'Thanksgiving',
  ], topic: 'Festivals'),
  q('Which festival has colourful powder?', 'Holi', [
    'Christmas',
    'Diwali',
    'Eid',
  ], topic: 'Festivals'),
  qi(
    'Which one is a diya lamp?',
    ('🪔', 'Diya'),
    [('🎄', 'Christmas tree'), ('🎃', 'Pumpkin'), ('🎁', 'Gift box')],
    topic: 'Festivals',
  ),
  qi(
    'Which one is a kite?',
    ('🪁', 'Kite'),
    [('🚗', 'Car'), ('🍕', 'Pizza'), ('🐟', 'Fish')],
    topic: 'Festivals',
  ),
  q('What do we clap to?', 'Music', [
    'A book',
    'A chair',
    'A shoe',
  ], topic: 'Music and dance'),
  q('What do we use to make music with our hands?', 'A drum', [
    'A pillow',
    'A spoon',
    'A sock',
  ], topic: 'Music and dance'),
  q('What do people wear on their feet?', 'Shoes', [
    'Hats',
    'Gloves',
    'Scarves',
  ], topic: 'Clothes'),
  q('What do we wear on our head?', 'A hat', [
    'Socks',
    'Shoes',
    'Belts',
  ], topic: 'Clothes'),
  q('Which clothes keep your hands warm?', 'Gloves', [
    'Sandals',
    'Shorts',
    'Sunglasses',
  ], topic: 'Clothes'),
  q('What is a sari?', 'A long cloth worn by women', [
    'A kind of shoe',
    'A kind of hat',
    'A kind of drum',
  ], topic: 'Clothes'),
  qi(
    'Which one is a book?',
    ('📖', 'Book'),
    [('🍌', 'Banana'), ('🚲', 'Bicycle'), ('☂️', 'Umbrella')],
    topic: 'Art',
  ),
  q('What do we use to draw?', 'A pencil', [
    'A spoon',
    'A cup',
    'A stone',
  ], topic: 'Art'),
  q('Which colours do we mix to make green?', 'Blue and yellow', [
    'Red and blue',
    'Black and white',
    'Red and yellow',
  ], topic: 'Art'),
  q('What do we call a story with kings and magic?', 'A fairy tale', [
    'A shopping list',
    'A weather report',
    'A bus timetable',
  ], topic: 'Stories'),
  q('How many days are in a week?', 'Seven', [
    'Five',
    'Ten',
    'Three',
  ], topic: 'Time'),
  q('Which food do we eat with rice?', 'Dal', [
    'Ice cream',
    'Chocolate',
    'Cake',
  ], topic: 'Food'),
  q('What is rice cooked in?', 'Water', [
    'Sand',
    'Oil only',
    'Milk only',
  ], topic: 'Food'),
  q('Which food is made from milk?', 'Cheese', [
    'Bread',
    'Rice',
    'Salt',
  ], topic: 'Food'),
  qi(
    'Which one is bread?',
    ('🍞', 'Bread'),
    [('🥕', 'Carrot'), ('🧦', 'Sock'), ('🪀', 'Yo-yo')],
    topic: 'Food',
  ),
  qi(
    'Which one is a banana?',
    ('🍌', 'Banana'),
    [('🥔', 'Potato'), ('🧅', 'Onion'), ('🥦', 'Broccoli')],
    topic: 'Food',
  ),
  q('What do we call the place where we live?', 'Home', [
    'A shop',
    'A school bus',
    'A river',
  ], topic: 'Homes'),
  q('What do we call a house made of ice?', 'An igloo', [
    'A tent',
    'A boat',
    'A castle',
  ], topic: 'Homes'),
  q('Which animal pulls a cart in many villages?', 'A bullock', [
    'A penguin',
    'A dolphin',
    'A parrot',
  ], topic: 'Village life'),
  q('What do we call the language spoken in Gujarat?', 'Gujarati', [
    'French',
    'Japanese',
    'Spanish',
  ], topic: 'Languages'),
  q('What do we say to wish someone a good night?', 'Good night', [
    'Good morning',
    'Hello',
    'Thank you',
  ], topic: 'Greetings'),
  q('What do we call our mother\'s mother?', 'Grandmother', [
    'Uncle',
    'Cousin',
    'Neighbour',
  ], topic: 'Family'),
  q('Which festival has a Christmas tree?', 'Christmas', [
    'Diwali',
    'Holi',
    'Onam',
  ], topic: 'Festivals'),
  q('Which festival comes after a month of fasting?', 'Eid', [
    'Holi',
    'Christmas',
    'Baisakhi',
  ], topic: 'Festivals'),
  qi(
    'Which one is a painting?',
    ('🖼️', 'Painting'),
    [('🥁', 'Drum'), ('🎺', 'Trumpet'), ('🎻', 'Violin')],
    topic: 'Art',
  ),
  qi(
    'Which one is a paint brush?',
    ('🖌️', 'Brush'),
    [('🔨', 'Hammer'), ('✂️', 'Scissors'), ('🔑', 'Key')],
    topic: 'Art',
  ),
  q('What do we call a place with many books?', 'A library', [
    'A garden',
    'A kitchen',
    'A bus stop',
  ], topic: 'Stories'),
  q('What do we call a picture of a person?', 'A portrait', [
    'A map',
    'A recipe',
    'A ticket',
  ], topic: 'Art'),
  q('Which one is a musical instrument?', 'A flute', [
    'A ladder',
    'A bucket',
    'A blanket',
  ], topic: 'Music and dance'),
  q('What do people do at a birthday?', 'Sing and share cake', [
    'Go to sleep early',
    'Clean the road',
    'Wash the car',
  ], topic: 'Festivals'),
  q('Which colour is a bride\'s dress in many Indian weddings?', 'Red', [
    'Grey',
    'Black',
    'Green',
  ], topic: 'Clothes'),
  q('What is a flag?', 'A cloth symbol of a country', [
    'A kind of food',
    'A kind of dance',
    'A kind of animal',
  ], topic: 'Flags'),
  q('How many colours are on the Indian flag?', 'Three', [
    'One',
    'Five',
    'Seven',
  ], topic: 'Flags'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> cultureMiddle = [
  q('What is a festival?', 'A special day people celebrate', [
    'A kind of school',
    'A kind of weather',
    'A kind of animal',
  ], topic: 'Festivals'),
  q('Why do people celebrate festivals?', 'To share joy together', [
    'To make the roads busy',
    'To waste food',
    'To stay silent',
  ], topic: 'Festivals'),
  q('What is a tradition?', 'A custom passed down over years', [
    'A new toy',
    'A kind of cloud',
    'A bus route',
  ], topic: 'Traditions'),
  q('What is a language?', 'The words people speak', [
    'The food people eat',
    'The clothes people wear',
    'The houses people build',
  ], topic: 'Languages'),
  q(
    'How many official languages does India have in its Constitution?',
    'Twenty-two',
    ['Two', 'Five', 'Fifty'],
    topic: 'Languages',
  ),
  q('Which script is used to write Gujarati?', 'Gujarati script', [
    'Roman script',
    'Arabic script',
    'Cyrillic script',
  ], topic: 'Languages'),
  q('What is a folk dance?', 'A dance of the local people', [
    'A dance done only on television',
    'A dance for machines',
    'A dance in water',
  ], topic: 'Music and dance'),
  q('Which Gujarati folk dance is done in a circle?', 'Garba', [
    'Ballet',
    'Salsa',
    'Tap dance',
  ], topic: 'Music and dance'),
  q('What is classical music?', 'Old, carefully taught music', [
    'Any song on the radio',
    'Only drumming',
    'Only whistling',
  ], topic: 'Music and dance'),
  q('What is a rangoli?', 'A pattern drawn on the floor', [
    'A kind of soup',
    'A kind of shoe',
    'A kind of kite',
  ], topic: 'Art'),
  q('What is a mural?', 'A painting on a wall', [
    'A painting on water',
    'A song about walls',
    'A kind of door',
  ], topic: 'Art'),
  q('What is a museum?', 'A place that keeps old and rare things', [
    'A place to buy shoes',
    'A place to sleep',
    'A place to swim',
  ], topic: 'Museums'),
  q('What does a museum guard do?', 'Protects the things on show', [
    'Cooks the food',
    'Drives the bus',
    'Sings the songs',
  ], topic: 'Museums'),
  q('What is a folk tale?', 'An old story told by ordinary people', [
    'A weather report',
    'A shopping bill',
    'A train timetable',
  ], topic: 'Stories'),
  q('Who wrote many famous fables about animals?', 'Aesop', [
    'Newton',
    'Edison',
    'Columbus',
  ], topic: 'Stories'),
  q('What is a proverb?', 'A short saying with a lesson', [
    'A long speech',
    'A kind of song',
    'A kind of dance',
  ], topic: 'Stories'),
  q('What is a national anthem?', 'The official song of a country', [
    'A song about food',
    'A song for bedtime',
    'A song about rain',
  ], topic: 'Flags'),
  q('What is a national flag used for?', 'Showing which country it is', [
    'Wrapping parcels',
    'Cleaning windows',
    'Drying clothes',
  ], topic: 'Flags'),
  q('What does the wheel on the Indian flag stand for?', 'Progress', [
    'A bicycle shop',
    'The weather',
    'A kind of food',
  ], topic: 'Flags'),
  q('What is a greeting?', 'Words we say when we meet', [
    'Words we say to a machine',
    'A kind of food',
    'A kind of dance',
  ], topic: 'Greetings'),
  q('What does "Namaste" mean?', 'A respectful hello', [
    'Goodbye forever',
    'Please hurry',
    'I am hungry',
  ], topic: 'Greetings'),
  q('What is a joint family?', 'Relatives living together', [
    'A family with one person',
    'A family of toys',
    'A family of animals',
  ], topic: 'Family'),
  q('What is a community?', 'A group of people living together', [
    'A single house',
    'A single tree',
    'A single song',
  ], topic: 'Community'),
  q('What is a custom?', 'A usual way of doing something', [
    'A kind of machine',
    'A kind of cloud',
    'A kind of rock',
  ], topic: 'Traditions'),
  q(
    'Why do people wear special clothes at festivals?',
    'To celebrate together',
    ['To keep warm only', 'To hide their faces', 'To work in the field'],
    topic: 'Clothes',
  ),
  q('What is a turban?', 'A cloth wrapped around the head', [
    'A kind of shoe',
    'A kind of spoon',
    'A kind of drum',
  ], topic: 'Clothes'),
  q('What is a kimono?', 'A long robe from Japan', [
    'A hat from Spain',
    'A shoe from Brazil',
    'A drum from Egypt',
  ], topic: 'Clothes'),
  q('What is a cuisine?', 'A style of cooking', [
    'A style of dancing',
    'A style of building',
    'A style of singing',
  ], topic: 'Food'),
  q('Which spice makes food yellow?', 'Turmeric', [
    'Salt',
    'Sugar',
    'Cinnamon',
  ], topic: 'Food'),
  q('What is a staple food?', 'A food eaten every day', [
    'A food eaten once a year',
    'A food only for parties',
    'A food that is never eaten',
  ], topic: 'Food'),
  q('Which drink is made from tea leaves and milk?', 'Masala chai', [
    'Lemonade',
    'Coconut water',
    'Orange juice',
  ], topic: 'Food'),
  q('What is a stepwell used for?', 'Reaching water underground', [
    'Climbing a mountain',
    'Catching fish',
    'Storing grain',
  ], topic: 'Homes'),
  q('What is a courtyard?', 'An open space inside a home', [
    'A kind of roof',
    'A kind of door',
    'A kind of bed',
  ], topic: 'Homes'),
  q('What is architecture?', 'The art of designing buildings', [
    'The art of cooking',
    'The art of dancing',
    'The art of sailing',
  ], topic: 'Buildings'),
  q('What is a monument?', 'A building kept to remember something', [
    'A kind of vehicle',
    'A kind of fruit',
    'A kind of tool',
  ], topic: 'Buildings'),
  q('What is a story teller called?', 'A narrator', [
    'A painter',
    'A builder',
    'A driver',
  ], topic: 'Stories'),
  q('What is a puppet show?', 'A play with moving figures', [
    'A cooking contest',
    'A kind of race',
    'A kind of garden',
  ], topic: 'Stories'),
  q('What does a potter make?', 'Clay pots', [
    'Bread',
    'Shoes',
    'Glasses',
  ], topic: 'Crafts'),
  q('What does a weaver make?', 'Cloth', [
    'Clay pots',
    'Bricks',
    'Paper',
  ], topic: 'Crafts'),
  q('What is a fair trade?', 'Paying workers fairly for their goods', [
    'A race between traders',
    'A kind of market game',
    'A holiday for shops',
  ], topic: 'Community'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> cultureBig = [
  q('What is cultural heritage?', 'The traditions a people inherit', [
    'A kind of museum ticket',
    'A kind of weather',
    'A kind of transport',
  ], topic: 'Heritage'),
  q('What does UNESCO protect?', 'Sites of world importance', [
    'Only shopping malls',
    'Only car factories',
    'Only football grounds',
  ], topic: 'Heritage'),
  q('What is a civilisation?', 'A complex, organised society', [
    'A single family',
    'A single field',
    'A single song',
  ], topic: 'Heritage'),
  q('Which ancient civilisation built Mohenjo-daro?', 'The Indus Valley', [
    'The Roman',
    'The Aztec',
    'The Viking',
  ], topic: 'Heritage'),
  q(
    'What is the difference between a custom and a law?',
    'A law is enforced by the state',
    [
      'A custom is always written down',
      'A law is only for festivals',
      'There is no difference',
    ],
    topic: 'Traditions',
  ),
  q('What is cultural exchange?', 'Sharing customs between peoples', [
    'Trading only money',
    'Copying a country exactly',
    'Closing all borders',
  ], topic: 'Community'),
  q('What is a dialect?', 'A local form of a language', [
    'A kind of alphabet',
    'A kind of song',
    'A kind of flag',
  ], topic: 'Languages'),
  q('What does bilingual mean?', 'Speaking two languages', [
    'Speaking no languages',
    'Writing only numbers',
    'Singing only songs',
  ], topic: 'Languages'),
  q('Why do languages disappear?', 'Fewer people speak them', [
    'They become illegal everywhere',
    'They turn into songs',
    'They are banned by schools',
  ], topic: 'Languages'),
  q('What is a raga in Indian classical music?', 'A melodic pattern', [
    'A kind of drum',
    'A kind of dance shoe',
    'A kind of poem',
  ], topic: 'Music and dance'),
  q('What is a bhajan?', 'A devotional song', [
    'A folk dance',
    'A kind of drum',
    'A painting',
  ], topic: 'Music and dance'),
  q('Which instrument has strings and is played with a bow?', 'A violin', [
    'A flute',
    'A drum',
    'A trumpet',
  ], topic: 'Music and dance'),
  q('What is oral history?', 'History told by word of mouth', [
    'History written in a book',
    'History dug from the ground',
    'History shown in films',
  ], topic: 'Heritage'),
  q('What is archaeology?', 'Studying old things dug up', [
    'Studying the weather',
    'Studying the stars',
    'Studying the oceans',
  ], topic: 'Heritage'),
  q('What is an artefact?', 'An object made by people long ago', [
    'A kind of animal',
    'A kind of cloud',
    'A kind of seed',
  ], topic: 'Heritage'),
  q('What is a fresco?', 'A painting on fresh plaster', [
    'A kind of sculpture',
    'A kind of poem',
    'A kind of song',
  ], topic: 'Art'),
  q('What is a mosaic?', 'A picture made of small pieces', [
    'A kind of dance',
    'A kind of drum',
    'A kind of roof',
  ], topic: 'Art'),
  q('What is calligraphy?', 'Beautiful handwriting', [
    'Loud singing',
    'Fast running',
    'Tall building',
  ], topic: 'Art'),
  q('What is a folktale passed down for?', 'Teaching and entertaining', [
    'Selling goods',
    'Recording the weather',
    'Measuring land',
  ], topic: 'Stories'),
  q('What is an epic?', 'A long poem about heroes', [
    'A short joke',
    'A kind of songbird',
    'A kind of map',
  ], topic: 'Stories'),
  q('Which epic tells of Rama?', 'The Ramayana', [
    'The Odyssey',
    'The Iliad',
    'Beowulf',
  ], topic: 'Stories'),
  q('Which epic tells of the Pandavas?', 'The Mahabharata', [
    'The Aeneid',
    'The Kalevala',
    'The Edda',
  ], topic: 'Stories'),
  q('What is a cuisine influenced by?', 'Local crops and climate', [
    'The colour of the sky',
    'The number of buses',
    'The height of chairs',
  ], topic: 'Food'),
  q('What is fermentation used for?', 'Preserving and changing food', [
    'Freezing food solid',
    'Colouring cloth',
    'Building walls',
  ], topic: 'Food'),
  q('Which food is made by fermenting milk?', 'Yoghurt', [
    'Bread',
    'Rice',
    'Salt',
  ], topic: 'Food'),
  q('What is a sustainable craft?', 'A craft that does not waste resources', [
    'A craft done only at night',
    'A craft for machines',
    'A craft that uses no hands',
  ], topic: 'Crafts'),
  q('What is a guild?', 'A group of skilled workers', [
    'A kind of festival',
    'A kind of dance',
    'A kind of house',
  ], topic: 'Crafts'),
  q('What is a nomadic way of life?', 'Moving from place to place', [
    'Living in one city forever',
    'Living only underground',
    'Living only on water',
  ], topic: 'Community'),
  q('What is urbanisation?', 'More people moving to cities', [
    'More people moving to farms',
    'Fewer people being born',
    'Fewer houses being built',
  ], topic: 'Community'),
  q('What is a stereotype?', 'A fixed idea about a group', [
    'A kind of printing press',
    'A kind of festival food',
    'A kind of folk dance',
  ], topic: 'Community'),
  q(
    'Why is respecting other cultures important?',
    'It keeps peace and builds trust',
    [
      'It makes everyone the same',
      'It stops people learning',
      'It ends all traditions',
    ],
    topic: 'Community',
  ),
  q(
    'What is cultural appropriation?',
    'Using another culture without respect',
    [
      'Learning a language politely',
      'Visiting a museum',
      'Eating your own food',
    ],
    topic: 'Community',
  ),
  q('What does secular mean?', 'Treating all religions equally', [
    'Having no schools',
    'Having only one festival',
    'Having no government',
  ], topic: 'Community'),
  q('What is a republic?', 'A country led by elected people', [
    'A country led by one king forever',
    'A country with no rules',
    'A country of one family',
  ], topic: 'Flags'),
  q('What does the Ashoka Chakra have?', 'Twenty-four spokes', [
    'Twelve spokes',
    'Six spokes',
    'Forty spokes',
  ], topic: 'Flags'),
  q('What is a constitution?', 'The rules a country is built on', [
    'A kind of calendar',
    'A kind of anthem',
    'A kind of map',
  ], topic: 'Flags'),
  q('What is a translation?', 'Saying the same thing in another language', [
    'Changing the subject completely',
    'Writing without vowels',
    'Singing without words',
  ], topic: 'Languages'),
  q('What is an interpreter?', 'Someone who translates speech aloud', [
    'Someone who paints walls',
    'Someone who drives trains',
    'Someone who builds bridges',
  ], topic: 'Languages'),
  q('What is a proverb used for?', 'Giving advice briefly', [
    'Counting money',
    'Measuring distance',
    'Naming animals',
  ], topic: 'Stories'),
  q('What is a ritual?', 'A set of actions done in order', [
    'A kind of building',
    'A kind of vehicle',
    'A kind of fruit',
  ], topic: 'Traditions'),
];
