import '../models.dart';
import 'helpers.dart';

/// Geography content, split by level.
///
/// Little is land, water, weather, directions and the place we live. Middle
/// adds India, continents, oceans, rivers and map symbols. Big adds world
/// capitals, hemispheres, time zones and earth science.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> geographyLittle = [
  q('What is the big blue part of the Earth?', 'Ocean', [
    'Mountain',
    'Forest',
    'Desert',
  ], topic: 'Land and water'),
  q('Where do fish live?', 'In water', [
    'In trees',
    'In the sky',
    'In sand',
  ], topic: 'Land and water'),
  q('What is a very big hill called?', 'Mountain', [
    'Puddle',
    'Sock',
    'Cup',
  ], topic: 'Landforms'),
  q('Which place is hot and sandy?', 'Desert', [
    'Snowfield',
    'Swimming pool',
    'Forest',
  ], topic: 'Landforms'),
  q('What do we call a place with many trees?', 'Forest', [
    'Desert',
    'Ocean',
    'Beach',
  ], topic: 'Landforms'),
  q('Where does the sun come up?', 'East', [
    'West',
    'Down',
    'North',
  ], topic: 'Directions'),
  q('Where does the sun go down?', 'West', [
    'East',
    'Up',
    'South',
  ], topic: 'Directions'),
  q('What is a map?', 'A drawing of a place', [
    'A kind of food',
    'A song',
    'A toy',
  ], topic: 'Maps'),
  q('Which one is a country?', 'India', [
    'Monday',
    'Blue',
    'A spoon',
  ], topic: 'Countries'),
  q('Which one is a city in India?', 'Delhi', [
    'Japan',
    'The Pacific',
    'Africa',
  ], topic: 'Cities'),
  q('Where do we live with our family?', 'Home', [
    'A river',
    'A mountain',
    'A cloud',
  ], topic: 'Places'),
  q('Where do children learn?', 'School', [
    'A beach',
    'A desert',
    'A lake',
  ], topic: 'Places'),
  q('Which one is water?', 'A river', [
    'A field',
    'A rock',
    'A tree',
  ], topic: 'Land and water'),
  q('Which one is land?', 'A field', [
    'A river',
    'A lake',
    'A wave',
  ], topic: 'Land and water'),
  q('What is a very large sandy place called?', 'A desert', [
    'A lake',
    'A forest',
    'A beach',
  ], topic: 'Landforms'),
  q('Which one is cold and white?', 'Snow', [
    'Sand',
    'Grass',
    'Fire',
  ], topic: 'Weather'),
  q('What falls from clouds?', 'Rain', [
    'Sand',
    'Leaves',
    'Stones',
  ], topic: 'Weather'),
  q('What do we use to stay dry in the rain?', 'An umbrella', [
    'A fan',
    'A spoon',
    'A pillow',
  ], topic: 'Weather'),
  q('Which season is hot?', 'Summer', [
    'Winter',
    'Snow',
    'Ice',
  ], topic: 'Seasons'),
  q('Which season is cold?', 'Winter', [
    'Summer',
    'Spring',
    'Monsoon',
  ], topic: 'Seasons'),
  q('What do we call the ground we walk on?', 'The ground', [
    'The sky',
    'The moon',
    'The sea',
  ], topic: 'Land and water'),
  q('Which one is a direction?', 'North', [
    'Monday',
    'Blue',
    'Seven',
  ], topic: 'Directions'),
  q('What is a small house in a village called?', 'A hut', [
    'A palace',
    'A tower',
    'A ship',
  ], topic: 'Places'),
  q('What is a very big road called?', 'A highway', [
    'A path',
    'A bridge',
    'A tunnel',
  ], topic: 'Places'),
  q('What do we call a place with many houses and shops?', 'A town', [
    'A forest',
    'A desert',
    'A lake',
  ], topic: 'Places'),
  q('What is a river?', 'Water that flows', [
    'A kind of tree',
    'A kind of cloud',
    'A kind of rock',
  ], topic: 'Land and water'),
  q('What is an island?', 'Land with water all around', [
    'A hill with snow',
    'A road in a city',
    'A house on a boat',
  ], topic: 'Land and water'),
  q('Which animal lives in a desert?', 'A camel', [
    'A penguin',
    'A polar bear',
    'A whale',
  ], topic: 'Animal homes'),
  q('Which animal lives in a very cold place?', 'A penguin', [
    'A camel',
    'A monkey',
    'A parrot',
  ], topic: 'Animal homes'),
  q('Where does a boat travel?', 'On water', [
    'In the sky',
    'Under the ground',
    'In a tree',
  ], topic: 'Travel'),
  q('Where does an aeroplane travel?', 'In the sky', [
    'On water',
    'Under the ground',
    'In a cave',
  ], topic: 'Travel'),
  qi(
    'Which one is a mountain?',
    ('⛰️', 'Mountain'),
    [('🌊', 'Ocean'), ('🏜️', 'Desert'), ('🌳', 'Forest')],
    topic: 'Landforms',
  ),
  qi(
    'Which one is a beach?',
    ('🏖️', 'Beach'),
    [('⛰️', 'Mountain'), ('🌳', 'Forest'), ('🏜️', 'Desert')],
    topic: 'Landforms',
  ),
  qi(
    'Which one shows the whole Earth?',
    ('🌍', 'Globe'),
    [('📘', 'Book'), ('🍎', 'Apple')],
    topic: 'Maps',
  ),
  q(
    'What do we call a big area of fresh water with land all around it?',
    'A lake',
    ['A river', 'A sea', 'A wave'],
    topic: 'Land and water',
  ),
  q('What is a sandy place next to the sea called?', 'A beach', [
    'A forest',
    'A desert',
    'A mountain',
  ], topic: 'Landforms'),
  q('Which one is a continent?', 'Africa', [
    'The Pacific',
    'India',
    'Mumbai',
  ], topic: 'Continents'),
  q('Which one is an ocean?', 'The Indian Ocean', [
    'The Sahara',
    'The Ganges',
    'Mount Everest',
  ], topic: 'Oceans'),
  q('What do we call the line where the sky meets the land?', 'The horizon', [
    'The roof',
    'The floor',
    'The wall',
  ], topic: 'Land and water'),
  q('Which one helps us find directions?', 'A compass', [
    'A spoon',
    'A pillow',
    'A book',
  ], topic: 'Directions'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> geographyMiddle = [
  q('How many continents are there?', '7', [
    '5',
    '6',
    '8',
  ], topic: 'Continents'),
  q('Which is the largest continent?', 'Asia', [
    'Africa',
    'Europe',
    'Australia',
  ], topic: 'Continents'),
  q('Which is the smallest continent?', 'Australia', [
    'Europe',
    'Antarctica',
    'South America',
  ], topic: 'Continents'),
  q('Which continent is the Sahara in?', 'Africa', [
    'Asia',
    'Europe',
    'Australia',
  ], topic: 'Continents'),
  q('Which continent is India in?', 'Asia', [
    'Africa',
    'Europe',
    'North America',
  ], topic: 'Continents'),
  q('Which is the coldest continent?', 'Antarctica', [
    'Europe',
    'Asia',
    'Africa',
  ], topic: 'Continents'),
  q('How many oceans are there?', '5', ['3', '4', '6'], topic: 'Oceans'),
  q('Which is the largest ocean?', 'The Pacific', [
    'The Atlantic',
    'The Indian',
    'The Arctic',
  ], topic: 'Oceans'),
  q('Which ocean is between Africa and Australia?', 'The Indian Ocean', [
    'The Pacific',
    'The Atlantic',
    'The Arctic',
  ], topic: 'Oceans'),
  q('Which ocean is between America and Europe?', 'The Atlantic', [
    'The Pacific',
    'The Indian',
    'The Arctic',
  ], topic: 'Oceans'),
  q('Which ocean is at the North Pole?', 'The Arctic', [
    'The Pacific',
    'The Atlantic',
    'The Indian',
  ], topic: 'Oceans'),
  q('Which is the longest river in India?', 'The Ganga', [
    'The Yamuna',
    'The Narmada',
    'The Godavari',
  ], topic: 'Rivers'),
  q('Which river flows through Egypt?', 'The Nile', [
    'The Amazon',
    'The Ganga',
    'The Thames',
  ], topic: 'Rivers'),
  q('Which is the highest mountain in the world?', 'Mount Everest', [
    'K2',
    'Kilimanjaro',
    'Mont Blanc',
  ], topic: 'Mountains'),
  q('Which mountain range is in the north of India?', 'The Himalayas', [
    'The Alps',
    'The Andes',
    'The Rockies',
  ], topic: 'Mountains'),
  q('Which is the largest desert in India?', 'The Thar', [
    'The Sahara',
    'The Gobi',
    'The Arabian',
  ], topic: 'Landforms'),
  q('What is the capital of India?', 'New Delhi', [
    'Mumbai',
    'Kolkata',
    'Chennai',
  ], topic: 'India'),
  q('Which state is Ahmedabad in?', 'Gujarat', [
    'Rajasthan',
    'Punjab',
    'Kerala',
  ], topic: 'India'),
  q('Which state is Mumbai in?', 'Maharashtra', [
    'Gujarat',
    'Goa',
    'Karnataka',
  ], topic: 'India'),
  q('Which state is Chennai in?', 'Tamil Nadu', [
    'Kerala',
    'Telangana',
    'Odisha',
  ], topic: 'India'),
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
  q('Which is the national flower of India?', 'Lotus', [
    'Rose',
    'Sunflower',
    'Marigold',
  ], topic: 'India'),
  q('Which is the national fruit of India?', 'Mango', [
    'Apple',
    'Banana',
    'Orange',
  ], topic: 'India'),
  q('How many colours are in the Indian flag?', '3', [
    '2',
    '4',
    '5',
  ], topic: 'India'),
  q('Which colour is at the top of the Indian flag?', 'Saffron', [
    'White',
    'Green',
    'Blue',
  ], topic: 'India'),
  q('What is the wheel in the Indian flag called?', 'The Ashoka Chakra', [
    'The Sun',
    'The Moon',
    'The Star',
  ], topic: 'India'),
  q('Which direction is at the top of a map?', 'North', [
    'South',
    'East',
    'West',
  ], topic: 'Directions'),
  q('Which direction is opposite to east?', 'West', [
    'North',
    'South',
    'Up',
  ], topic: 'Directions'),
  q('What do we use on a map to show a city?', 'A dot', [
    'A line',
    'A circle of stars',
    'A cloud',
  ], topic: 'Maps'),
  q('What does a blue line on a map usually show?', 'A river', [
    'A road',
    'A mountain',
    'A forest',
  ], topic: 'Maps'),
  q(
    'What is a place where a river falls from a height called?',
    'A waterfall',
    ['A lake', 'A beach', 'A desert'],
    topic: 'Landforms',
  ),
  q('What is a large area of flat land called?', 'A plain', [
    'A valley',
    'A mountain',
    'A hill',
  ], topic: 'Landforms'),
  q('Which one is a landform?', 'A valley', [
    'A cloud',
    'A song',
    'A number',
  ], topic: 'Landforms'),
  q('What do we call a very dry place with little rain?', 'A desert', [
    'A forest',
    'A lake',
    'A swamp',
  ], topic: 'Landforms'),
  q('What do we call the weather over many years?', 'Climate', [
    'A season',
    'A day',
    'A storm',
  ], topic: 'Climate'),
  q('Which season brings rain in India?', 'The monsoon', [
    'Winter',
    'Spring',
    'Autumn',
  ], topic: 'Climate'),
  q('Which is the hottest season in India?', 'Summer', [
    'Winter',
    'Monsoon',
    'Spring',
  ], topic: 'Climate'),
  q('What is a globe?', 'A model of the Earth', [
    'A kind of map of a city',
    'A drawing of the sky',
    'A model of the Moon',
  ], topic: 'Maps'),
  q('Which line goes around the middle of the Earth?', 'The equator', [
    'The horizon',
    'The prime meridian',
    'The tropic of snow',
  ], topic: 'Maps'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> geographyBig = [
  q('What is the capital of Japan?', 'Tokyo', [
    'Osaka',
    'Kyoto',
    'Beijing',
  ], topic: 'World capitals'),
  q('What is the capital of France?', 'Paris', [
    'London',
    'Rome',
    'Berlin',
  ], topic: 'World capitals'),
  q('What is the capital of the United Kingdom?', 'London', [
    'Paris',
    'Dublin',
    'Edinburgh',
  ], topic: 'World capitals'),
  q('What is the capital of the United States?', 'Washington, D.C.', [
    'New York',
    'Chicago',
    'Los Angeles',
  ], topic: 'World capitals'),
  q('What is the capital of Australia?', 'Canberra', [
    'Sydney',
    'Melbourne',
    'Perth',
  ], topic: 'World capitals'),
  q('What is the capital of China?', 'Beijing', [
    'Shanghai',
    'Tokyo',
    'Hong Kong',
  ], topic: 'World capitals'),
  q('What is the currency of Japan?', 'The yen', [
    'The rupee',
    'The dollar',
    'The pound',
  ], topic: 'World'),
  q('Which is the largest country by area?', 'Russia', [
    'Canada',
    'China',
    'India',
  ], topic: 'World'),
  q('Which country has the most people?', 'India', [
    'China',
    'The United States',
    'Russia',
  ], topic: 'World'),
  q('Which country is shaped like a boot?', 'Italy', [
    'Spain',
    'Greece',
    'Portugal',
  ], topic: 'World'),
  q('Which is the largest hot desert in the world?', 'The Sahara', [
    'The Thar',
    'The Gobi',
    'The Arabian',
  ], topic: 'Landforms'),
  q('Which is the longest river in the world?', 'The Nile', [
    'The Amazon',
    'The Ganga',
    'The Yangtze',
  ], topic: 'Rivers'),
  q('Which is the longest river in South America?', 'The Amazon', [
    'The Nile',
    'The Orinoco',
    'The Paraná',
  ], topic: 'Rivers'),
  q('Which is the highest mountain range in the world?', 'The Himalayas', [
    'The Alps',
    'The Andes',
    'The Rockies',
  ], topic: 'Mountains'),
  q('Which is the largest island in the world?', 'Greenland', [
    'Madagascar',
    'Sri Lanka',
    'Borneo',
  ], topic: 'Landforms'),
  q('Which is the deepest ocean?', 'The Pacific', [
    'The Atlantic',
    'The Indian',
    'The Arctic',
  ], topic: 'Oceans'),
  q('Which is the smallest ocean?', 'The Arctic', [
    'The Pacific',
    'The Atlantic',
    'The Indian',
  ], topic: 'Oceans'),
  q('What is the imaginary line at 0 degrees latitude?', 'The equator', [
    'The prime meridian',
    'The tropic of Cancer',
    'The horizon',
  ], topic: 'Maps'),
  q(
    'What is the imaginary line at 0 degrees longitude?',
    'The prime meridian',
    ['The equator', 'The tropic of Capricorn', 'The date line'],
    topic: 'Maps',
  ),
  q('Which hemisphere is India in?', 'The northern hemisphere', [
    'The southern hemisphere',
    'The eastern hemisphere only',
    'Both hemispheres',
  ], topic: 'Maps'),
  q('Which hemisphere is Australia in?', 'The southern hemisphere', [
    'The northern hemisphere',
    'The western hemisphere only',
    'Both hemispheres',
  ], topic: 'Maps'),
  q('How many time zones are there in the world?', '24', [
    '12',
    '20',
    '36',
  ], topic: 'Time zones'),
  q('What is the study of maps called?', 'Cartography', [
    'Geology',
    'Astronomy',
    'Biology',
  ], topic: 'Maps'),
  q('What does a compass needle point to?', 'Magnetic north', [
    'The Sun',
    'The Moon',
    'The nearest city',
  ], topic: 'Directions'),
  q('What is the scale on a map used for?', 'Measuring distance', [
    'Measuring temperature',
    'Measuring weight',
    'Measuring time',
  ], topic: 'Maps'),
  q(
    'What is the place where a river meets the sea called?',
    'The river mouth',
    ['The source', 'The bank', 'The valley'],
    topic: 'Rivers',
  ),
  q('What is a group of islands called?', 'An archipelago', [
    'A peninsula',
    'A plateau',
    'A delta',
  ], topic: 'Landforms'),
  q('What is a narrow passage of water between two lands called?', 'A strait', [
    'A bay',
    'A gulf',
    'A lake',
  ], topic: 'Landforms'),
  q(
    'What is a large area of flat land high above the sea called?',
    'A plateau',
    ['A valley', 'A delta', 'A plain'],
    topic: 'Landforms',
  ),
  q('What is molten rock under the Earth called?', 'Magma', [
    'Lava',
    'Sand',
    'Clay',
  ], topic: 'Earth'),
  q('What is a mountain that can erupt called?', 'A volcano', [
    'A glacier',
    'A canyon',
    'A plateau',
  ], topic: 'Earth'),
  q('What is the Richter scale used to measure?', 'Earthquake strength', [
    'Rainfall',
    'Wind speed',
    'Temperature',
  ], topic: 'Earth'),
  q('What happens to water when it evaporates?', 'It becomes vapour', [
    'It becomes ice',
    'It disappears',
    'It becomes rock',
  ], topic: 'Earth'),
  q('Which gas is most common in the atmosphere?', 'Nitrogen', [
    'Oxygen',
    'Carbon dioxide',
    'Hydrogen',
  ], topic: 'Earth'),
  q('What do we call the layer of gases around Earth?', 'The atmosphere', [
    'The crust',
    'The mantle',
    'The core',
  ], topic: 'Earth'),
  q('Which is the largest democracy in the world?', 'India', [
    'The United States',
    'China',
    'Japan',
  ], topic: 'World'),
  q('Which organisation helps countries work together?', 'The United Nations', [
    'The Olympic Committee',
    'The World Bank',
    'The Red Cross',
  ], topic: 'World'),
  q('What is the capital of Gujarat?', 'Gandhinagar', [
    'Ahmedabad',
    'Surat',
    'Vadodara',
  ], topic: 'India'),
  q('Which is the largest state in India by area?', 'Rajasthan', [
    'Madhya Pradesh',
    'Maharashtra',
    'Uttar Pradesh',
  ], topic: 'India'),
  q('Which is the smallest state in India by area?', 'Goa', [
    'Sikkim',
    'Tripura',
    'Manipur',
  ], topic: 'India'),
];
