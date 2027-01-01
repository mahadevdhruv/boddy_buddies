import '../models.dart';
import 'helpers.dart';

/// General Knowledge content, split by level.
///
/// Little is days, seasons, animals, helpers and healthy habits. Middle adds
/// India, planets, plants and the body. Big adds world geography, inventors
/// and space.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> gkLittle = [
  q('How many days are in a week?', '7', ['5', '6', '8'], topic: 'Days'),
  q('Which day comes after Monday?', 'Tuesday', [
    'Sunday',
    'Wednesday',
    'Friday',
  ], topic: 'Days'),
  q('Which day comes before Friday?', 'Thursday', [
    'Saturday',
    'Monday',
    'Tuesday',
  ], topic: 'Days'),
  q('Which month comes after January?', 'February', [
    'March',
    'December',
    'April',
  ], topic: 'Months'),
  q('Which is the first month of the year?', 'January', [
    'February',
    'December',
    'March',
  ], topic: 'Months'),
  q('How many months are in a year?', '12', [
    '10',
    '11',
    '13',
  ], topic: 'Months'),
  q('How many seasons are there?', '4', ['2', '3', '5'], topic: 'Seasons'),
  q('Which clothes do we wear in winter?', 'A sweater', [
    'A swimsuit',
    'Sandals',
    'Shorts',
  ], topic: 'Clothes'),
  q('How many times a day should we brush our teeth?', '2', [
    '1',
    '3',
    '5',
  ], topic: 'Healthy habits'),
  q('What do we use to dry ourselves after a bath?', 'A towel', [
    'A spoon',
    'A pillow',
    'A book',
  ], topic: 'Healthy habits'),
  q('What should we do when we sneeze?', 'Cover our mouth', [
    'Shout',
    'Run',
    'Sing',
  ], topic: 'Healthy habits'),
  q('Which animal says moo?', 'Cow', [
    'Cat',
    'Dog',
    'Duck',
  ], topic: 'Animal sounds'),
  q('Which animal says meow?', 'Cat', [
    'Cow',
    'Dog',
    'Hen',
  ], topic: 'Animal sounds'),
  q('Which animal says woof?', 'Dog', [
    'Cat',
    'Cow',
    'Sheep',
  ], topic: 'Animal sounds'),
  q('Which animal says quack?', 'Duck', [
    'Hen',
    'Cow',
    'Cat',
  ], topic: 'Animal sounds'),
  q('Where does a rabbit live?', 'In a burrow', [
    'In a nest',
    'In water',
    'In a hive',
  ], topic: 'Animal homes'),
  q('Where does a bird live?', 'In a nest', [
    'In water',
    'In a hive',
    'In a burrow',
  ], topic: 'Animal homes'),
  q('Where does a bee live?', 'In a hive', [
    'In a nest',
    'In water',
    'In a den',
  ], topic: 'Animal homes'),
  q('Who helps us when we are sick?', 'A doctor', [
    'A teacher',
    'A pilot',
    'A farmer',
  ], topic: 'Helpers'),
  q('Who teaches us at school?', 'A teacher', [
    'A doctor',
    'A driver',
    'A baker',
  ], topic: 'Helpers'),
  q('Who puts out fires?', 'A firefighter', [
    'A farmer',
    'A cook',
    'A singer',
  ], topic: 'Helpers'),
  q('Who brings us letters?', 'A postman', [
    'A pilot',
    'A chef',
    'A nurse',
  ], topic: 'Helpers'),
  q('Which vehicle flies in the sky?', 'An aeroplane', [
    'A boat',
    'A bicycle',
    'A bus',
  ], topic: 'Transport'),
  q('Which vehicle sails on water?', 'A boat', [
    'A car',
    'A train',
    'A bus',
  ], topic: 'Transport'),
  q('Which vehicle has two wheels?', 'A bicycle', [
    'A car',
    'A bus',
    'A truck',
  ], topic: 'Transport'),
  q('What colour is the sky on a clear day?', 'Blue', [
    'Green',
    'Brown',
    'Black',
  ], topic: 'Colours'),
  q('What colour is a ripe banana?', 'Yellow', [
    'Blue',
    'Purple',
    'Black',
  ], topic: 'Colours'),
  q('Which part of a plant is under the ground?', 'The root', [
    'The leaf',
    'The flower',
    'The stem',
  ], topic: 'Plants'),
  q('What do we wear on our feet?', 'Shoes', [
    'Gloves',
    'Hat',
    'Scarf',
  ], topic: 'Clothes'),
  q('What do we use when it rains?', 'An umbrella', [
    'A fan',
    'A spoon',
    'A pillow',
  ], topic: 'Weather'),
  q('Which meal do we eat in the morning?', 'Breakfast', [
    'Dinner',
    'Snack',
    'Lunch',
  ], topic: 'Meals'),
  q('Which is a healthy snack?', 'Fruit', [
    'Chocolate',
    'Chips',
    'Cola',
  ], topic: 'Healthy habits'),
  q('How many colours are in a rainbow?', '7', [
    '3',
    '5',
    '9',
  ], topic: 'Nature'),
  q('Which is the national animal of India?', 'Tiger', [
    'Lion',
    'Elephant',
    'Peacock',
  ], topic: 'India'),
  q('Which is the national bird of India?', 'Peacock', [
    'Parrot',
    'Crow',
    'Eagle',
  ], topic: 'India'),
  q('What do we say when someone helps us?', 'Thank you', [
    'Goodbye',
    'Hello',
    'Sorry',
  ], topic: 'Manners'),
  q('What should we do before eating?', 'Wash our hands', [
    'Run outside',
    'Watch TV',
    'Sleep',
  ], topic: 'Healthy habits'),
  q('Which is a good bedtime habit?', 'Brush your teeth', [
    'Eat sweets',
    'Play loudly',
    'Skip sleep',
  ], topic: 'Healthy habits'),
  q('What gives us light at night?', 'The moon', [
    'The sun',
    'A tree',
    'A chair',
  ], topic: 'Nature'),
  q('Which one is a pet animal?', 'A cat', [
    'A tiger',
    'A lion',
    'A bear',
  ], topic: 'Animals'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> gkMiddle = [
  q('How many days are in a leap year?', '366', [
    '365',
    '364',
    '367',
  ], topic: 'Calendar'),
  q('Which month has 28 or 29 days?', 'February', [
    'January',
    'March',
    'April',
  ], topic: 'Calendar'),
  q('Which is the last month of the year?', 'December', [
    'November',
    'October',
    'January',
  ], topic: 'Calendar'),
  q('How many weeks are in a year?', '52', [
    '48',
    '50',
    '56',
  ], topic: 'Calendar'),
  q('How many weeks are in a month?', 'About 4', [
    'About 2',
    'About 6',
    'About 8',
  ], topic: 'Calendar'),
  q('Which is the largest city in India by population?', 'Mumbai', [
    'Delhi',
    'Kolkata',
    'Chennai',
  ], topic: 'India'),
  q('Which is the largest bird?', 'The ostrich', [
    'The eagle',
    'The penguin',
    'The parrot',
  ], topic: 'Animals'),
  q('Which continent do penguins live on?', 'Antarctica', [
    'Africa',
    'Asia',
    'Europe',
  ], topic: 'Continents'),
  q('Which is the most populous state in India?', 'Uttar Pradesh', [
    'Maharashtra',
    'Bihar',
    'West Bengal',
  ], topic: 'India'),
  q('Which is the largest hot desert?', 'The Sahara', [
    'The Thar',
    'The Gobi',
    'The Arabian',
  ], topic: 'Landforms'),
  q('Which river flows through Gujarat?', 'The Narmada', [
    'The Ganga',
    'The Yamuna',
    'The Godavari',
  ], topic: 'Rivers'),
  q('Which is the highest mountain in India?', 'Kangchenjunga', [
    'Mount Everest',
    'K2',
    'Nanda Devi',
  ], topic: 'Mountains'),
  q('Which is the national tree of India?', 'The banyan', [
    'The neem',
    'The peepal',
    'The mango',
  ], topic: 'India'),
  q('Which is the national game of India?', 'Hockey', [
    'Cricket',
    'Football',
    'Tennis',
  ], topic: 'Sports'),
  q('How many players are in a cricket team?', '11', [
    '9',
    '10',
    '12',
  ], topic: 'Sports'),
  q('How many players are in a football team?', '11', [
    '7',
    '9',
    '12',
  ], topic: 'Sports'),
  q('How many spokes does the Ashoka Chakra have?', '24', [
    '12',
    '18',
    '32',
  ], topic: 'India'),
  q('Which colour is in the middle of the Indian flag?', 'White', [
    'Saffron',
    'Green',
    'Blue',
  ], topic: 'India'),
  q('Who is called the Father of the Nation in India?', 'Mahatma Gandhi', [
    'Jawaharlal Nehru',
    'Rabindranath Tagore',
    'Sardar Patel',
  ], topic: 'India'),
  q('Which festival is called the festival of lights?', 'Diwali', [
    'Holi',
    'Eid',
    'Onam',
  ], topic: 'Festivals'),
  q('Which festival is called the festival of colours?', 'Holi', [
    'Diwali',
    'Pongal',
    'Baisakhi',
  ], topic: 'Festivals'),
  q('Which is the largest land animal?', 'The elephant', [
    'The lion',
    'The horse',
    'The bear',
  ], topic: 'Animals'),
  q('Which is the fastest land animal?', 'The cheetah', [
    'The horse',
    'The lion',
    'The deer',
  ], topic: 'Animals'),
  q('Which animal is called the ship of the desert?', 'The camel', [
    'The horse',
    'The donkey',
    'The elephant',
  ], topic: 'Animals'),
  q('Which bird cannot fly?', 'The penguin', [
    'The parrot',
    'The sparrow',
    'The eagle',
  ], topic: 'Birds'),
  q('Which animal lays eggs?', 'The hen', [
    'The cow',
    'The dog',
    'The cat',
  ], topic: 'Animals'),
  q('Which part of a plant makes food?', 'The leaf', [
    'The root',
    'The stem',
    'The flower',
  ], topic: 'Plants'),
  q('Which part of a plant takes in water?', 'The root', [
    'The leaf',
    'The flower',
    'The fruit',
  ], topic: 'Plants'),
  q('What do bees make?', 'Honey', [
    'Milk',
    'Butter',
    'Bread',
  ], topic: 'Animals'),
  q('Which gas do we breathe in?', 'Oxygen', [
    'Carbon dioxide',
    'Nitrogen',
    'Helium',
  ], topic: 'Science'),
  q('How many teeth does a child have?', '20', [
    '16',
    '24',
    '32',
  ], topic: 'Body'),
  q('How many teeth does an adult have?', '32', [
    '20',
    '28',
    '36',
  ], topic: 'Body'),
  q('Which organ helps us digest food?', 'The stomach', [
    'The heart',
    'The lungs',
    'The brain',
  ], topic: 'Body'),
  q('What do we call a doctor for animals?', 'A vet', [
    'A nurse',
    'A dentist',
    'A chef',
  ], topic: 'Helpers'),
  q('Which instrument measures temperature?', 'A thermometer', [
    'A ruler',
    'A clock',
    'A scale',
  ], topic: 'Tools'),
  q('What do we call the person who flies a plane?', 'A pilot', [
    'A driver',
    'A sailor',
    'A guard',
  ], topic: 'Helpers'),
  q('Which is a renewable source of energy?', 'Sunlight', [
    'Coal',
    'Petrol',
    'Diesel',
  ], topic: 'Energy'),
  q('Which planet is known as the blue planet?', 'Earth', [
    'Mars',
    'Venus',
    'Jupiter',
  ], topic: 'Space'),
  q('Which planet do we live on?', 'Earth', [
    'Mars',
    'Venus',
    'Jupiter',
  ], topic: 'Space'),
  q('How many moons does Earth have?', '1', ['0', '2', '4'], topic: 'Space'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> gkBig = [
  q('Which country has the Eiffel Tower?', 'France', [
    'Italy',
    'Spain',
    'Germany',
  ], topic: 'World'),
  q('Which country is famous for the pyramids?', 'Egypt', [
    'Greece',
    'India',
    'China',
  ], topic: 'World'),
  q('Which is the smallest continent?', 'Australia', [
    'Europe',
    'Antarctica',
    'South America',
  ], topic: 'Continents'),
  q('Which river flows through London?', 'The Thames', [
    'The Nile',
    'The Amazon',
    'The Ganga',
  ], topic: 'Rivers'),
  q('Which ocean is the deepest?', 'The Pacific', [
    'The Atlantic',
    'The Indian',
    'The Arctic',
  ], topic: 'Oceans'),
  q('Which is the highest waterfall in the world?', 'Angel Falls', [
    'Niagara Falls',
    'Victoria Falls',
    'Jog Falls',
  ], topic: 'Landforms'),
  q('Which is the smallest country in the world?', 'Vatican City', [
    'Monaco',
    'Malta',
    'Nepal',
  ], topic: 'World'),
  q('How many states are in India?', '28', ['25', '27', '29'], topic: 'India'),
  q('Which is the capital of Gujarat?', 'Gandhinagar', [
    'Ahmedabad',
    'Surat',
    'Vadodara',
  ], topic: 'India'),
  q('Which is the capital of Maharashtra?', 'Mumbai', [
    'Pune',
    'Nagpur',
    'Nashik',
  ], topic: 'India'),
  q('Which is the capital of Japan?', 'Tokyo', [
    'Osaka',
    'Kyoto',
    'Beijing',
  ], topic: 'World'),
  q('Which is the capital of France?', 'Paris', [
    'London',
    'Rome',
    'Berlin',
  ], topic: 'World'),
  q('Which is the currency of India?', 'The rupee', [
    'The dollar',
    'The yen',
    'The euro',
  ], topic: 'World'),
  q('Which is the currency of Japan?', 'The yen', [
    'The rupee',
    'The dollar',
    'The pound',
  ], topic: 'World'),
  q('Which is the largest planet?', 'Jupiter', [
    'Saturn',
    'Earth',
    'Neptune',
  ], topic: 'Space'),
  q('Which planet is closest to Earth?', 'Venus', [
    'Mars',
    'Jupiter',
    'Mercury',
  ], topic: 'Space'),
  q('Which planet is famous for its rings?', 'Saturn', [
    'Mars',
    'Earth',
    'Venus',
  ], topic: 'Space'),
  q('What is the natural satellite of Earth?', 'The Moon', [
    'The Sun',
    'Mars',
    'Venus',
  ], topic: 'Space'),
  q('How long does Earth take to go around the Sun?', 'One year', [
    'One day',
    'One month',
    'One week',
  ], topic: 'Space'),
  q('What causes day and night?', 'Earth spinning', [
    'The Moon moving',
    'Clouds',
    'Rain',
  ], topic: 'Space'),
  q('Which is the hardest natural substance?', 'Diamond', [
    'Iron',
    'Gold',
    'Wood',
  ], topic: 'Materials'),
  q('What is water made of?', 'Hydrogen and oxygen', [
    'Only oxygen',
    'Only hydrogen',
    'Carbon and oxygen',
  ], topic: 'Science'),
  q('What is water called when it freezes?', 'Ice', [
    'Steam',
    'Vapour',
    'Cloud',
  ], topic: 'Science'),
  q('Which organ helps us breathe?', 'The lungs', [
    'The heart',
    'The liver',
    'The stomach',
  ], topic: 'Body'),
  q('How many chambers does the heart have?', '4', [
    '2',
    '3',
    '5',
  ], topic: 'Body'),
  q('Which vitamin do we get from sunlight?', 'Vitamin D', [
    'Vitamin A',
    'Vitamin B',
    'Vitamin C',
  ], topic: 'Body'),
  q('Which nutrient is found in milk?', 'Calcium', [
    'Iron',
    'Salt',
    'Sugar',
  ], topic: 'Body'),
  q('Who invented the telephone?', 'Alexander Graham Bell', [
    'Thomas Edison',
    'Isaac Newton',
    'Albert Einstein',
  ], topic: 'Inventors'),
  q('Who discovered gravity?', 'Isaac Newton', [
    'Galileo',
    'Einstein',
    'Edison',
  ], topic: 'Inventors'),
  q('Which is the largest mammal?', 'The blue whale', [
    'The elephant',
    'The giraffe',
    'The hippo',
  ], topic: 'Animals'),
  q('Which animal is called the king of the jungle?', 'The lion', [
    'The tiger',
    'The elephant',
    'The bear',
  ], topic: 'Animals'),
  q('Which is the tallest animal?', 'The giraffe', [
    'The elephant',
    'The camel',
    'The horse',
  ], topic: 'Animals'),
  q('What is the national anthem of India called?', 'Jana Gana Mana', [
    'Vande Mataram',
    'Sare Jahan Se Achha',
    'Jai Hind',
  ], topic: 'India'),
  q('Who wrote the national anthem of India?', 'Rabindranath Tagore', [
    'Mahatma Gandhi',
    'Bankim Chandra',
    'Sarojini Naidu',
  ], topic: 'India'),
  q('How many rings are on the Olympic flag?', '5', [
    '3',
    '4',
    '6',
  ], topic: 'Sports'),
  q('What does UN stand for?', 'United Nations', [
    'United Neighbours',
    'Universal News',
    'Union of Nations',
  ], topic: 'World'),
  q('What does the Red Cross help with?', 'People in need', [
    'Building roads',
    'Selling cars',
    'Farming',
  ], topic: 'World'),
  q('What is the study of stars called?', 'Astronomy', [
    'Biology',
    'Geology',
    'Zoology',
  ], topic: 'Science'),
  q('What instrument measures rainfall?', 'A rain gauge', [
    'A thermometer',
    'A barometer',
    'A telescope',
  ], topic: 'Tools'),
  q('Which is the largest organ of the human body?', 'The skin', [
    'The heart',
    'The brain',
    'The lungs',
  ], topic: 'Body'),
];
