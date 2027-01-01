import '../models.dart';
import 'helpers.dart';

/// Environment content, split by level.
///
/// Little is animals, plants, weather and keeping the world clean. Middle adds
/// habitats, food chains, pollution and saving water. Big adds ecosystems,
/// biodiversity, climate change and sustainable living.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> environmentLittle = [
  q('Where does a fish live?', 'In water', [
    'On a tree',
    'In the sky',
    'In a nest',
  ], topic: 'Animals'),
  q('Where do birds make their homes?', 'In nests', [
    'In water',
    'Underground',
    'In a cave',
  ], topic: 'Animals'),
  q('What do plants need to grow?', 'Water', [
    'Shoes',
    'Toys',
    'Books',
  ], topic: 'Plants'),
  q('What gives us light in the day?', 'The sun', [
    'The moon',
    'A lamp',
    'A star',
  ], topic: 'Weather'),
  q('What falls from clouds when it rains?', 'Rain', [
    'Sand',
    'Leaves',
    'Stones',
  ], topic: 'Weather'),
  q('What do we breathe?', 'Air', ['Water', 'Milk', 'Juice'], topic: 'Air'),
  qi(
    'Which one is a tree?',
    ('🌳', 'Tree'),
    [('🐟', 'Fish'), ('🚗', 'Car'), ('🪑', 'Chair')],
    topic: 'Plants',
  ),
  qi(
    'Which one is a flower?',
    ('🌸', 'Flower'),
    [('🚲', 'Bicycle'), ('🐘', 'Elephant'), ('🪁', 'Kite')],
    topic: 'Plants',
  ),
  qi(
    'Which one is a bird?',
    ('🐦', 'Bird'),
    [('🐢', 'Turtle'), ('🌵', 'Cactus'), ('🍎', 'Apple')],
    topic: 'Animals',
  ),
  q('What colour are most leaves?', 'Green', [
    'Blue',
    'Black',
    'Purple',
  ], topic: 'Plants'),
  q('What do bees make?', 'Honey', [
    'Milk',
    'Bread',
    'Butter',
  ], topic: 'Animals'),
  q('Which animal says moo?', 'A cow', [
    'A duck',
    'A cat',
    'A lion',
  ], topic: 'Animals'),
  q('Which animal hops?', 'A rabbit', [
    'A snake',
    'A fish',
    'A cow',
  ], topic: 'Animals'),
  q('Where does a lion live?', 'In grassland', [
    'In the sea',
    'On a farm',
    'In a nest',
  ], topic: 'Animals'),
  q('What do we plant to grow a tree?', 'A seed', [
    'A stone',
    'A bottle',
    'A coin',
  ], topic: 'Plants'),
  q('What should we do with rubbish?', 'Put it in a bin', [
    'Throw it on the road',
    'Leave it in the garden',
    'Put it in water',
  ], topic: 'Clean world'),
  qi(
    'Which one means recycle?',
    ('♻️', 'Recycle'),
    [('🗑️', 'Rubbish bin'), ('🚰', 'Tap'), ('💡', 'Bulb')],
    topic: 'Clean world',
  ),
  q('What is a bird home called?', 'A nest', [
    'A den',
    'A hive',
    'A pond',
  ], topic: 'Animals'),
  q('What do plants drink?', 'Water', [
    'Juice',
    'Milk',
    'Tea',
  ], topic: 'Plants'),
  qi(
    'Which one is water?',
    ('💧', 'Water'),
    [('🔥', 'Fire'), ('🪨', 'Rock'), ('🌫️', 'Smoke')],
    topic: 'Water',
  ),
  qi(
    'Which one is the sun?',
    ('☀️', 'Sun'),
    [('🌙', 'Moon'), ('⭐', 'Star'), ('☁️', 'Cloud')],
    topic: 'Weather',
  ),
  qi(
    'Which one is a cloud?',
    ('☁️', 'Cloud'),
    [('🌳', 'Tree'), ('🐦', 'Bird'), ('🏠', 'House')],
    topic: 'Weather',
  ),
  q('What do we wear when it rains?', 'A raincoat', [
    'A swimsuit',
    'Sunglasses',
    'A crown',
  ], topic: 'Weather'),
  q('What keeps us warm in winter?', 'A coat', [
    'A fan',
    'A hat',
    'Ice',
  ], topic: 'Weather'),
  q('What do we use to see in the dark?', 'A lamp', [
    'A mirror',
    'A spoon',
    'A pillow',
  ], topic: 'Energy'),
  q('Which animal has a long trunk?', 'An elephant', [
    'A rabbit',
    'A duck',
    'A cat',
  ], topic: 'Animals'),
  q('Which animal is very tall?', 'A giraffe', [
    'A mouse',
    'A frog',
    'A hen',
  ], topic: 'Animals'),
  q('Which animal lives in the sea?', 'A dolphin', [
    'A camel',
    'A monkey',
    'A goat',
  ], topic: 'Animals'),
  q('Which animal has a shell?', 'A turtle', [
    'A bird',
    'A cow',
    'A dog',
  ], topic: 'Animals'),
  q('What do trees give us to breathe?', 'Air', [
    'Sand',
    'Salt',
    'Oil',
  ], topic: 'Plants'),
  q('What do flowers need?', 'Sun and water', [
    'Only toys',
    'Only stones',
    'Only darkness',
  ], topic: 'Plants'),
  q('What do we call the place where an animal lives?', 'Its home', [
    'Its food',
    'Its name',
    'Its colour',
  ], topic: 'Animals'),
  qi(
    'Which one is a pet?',
    ('🐶', 'Dog'),
    [('🦁', 'Lion'), ('🐊', 'Crocodile'), ('🦅', 'Eagle')],
    topic: 'Animals',
  ),
  qi(
    'Which one is a wild animal?',
    ('🦁', 'Lion'),
    [('🐶', 'Dog'), ('🐱', 'Cat'), ('🐄', 'Cow')],
    topic: 'Animals',
  ),
  q('Which season is cold and snowy?', 'Winter', [
    'Summer',
    'Monsoon',
    'Spring',
  ], topic: 'Seasons'),
  q('Which season has lots of rain?', 'Monsoon', [
    'Winter',
    'Summer',
    'Spring',
  ], topic: 'Seasons'),
  q('Which season is the hottest?', 'Summer', [
    'Winter',
    'Monsoon',
    'Autumn',
  ], topic: 'Seasons'),
  q('What is the star that gives Earth light called?', 'The sun', [
    'The moon',
    'A cloud',
    'A mountain',
  ], topic: 'Weather'),
  q('What should we do when we leave a room?', 'Turn off the light', [
    'Open the tap',
    'Leave the fan on',
    'Throw paper',
  ], topic: 'Energy'),
  q('Which one is a leaf?', 'A leaf', [
    'A stone',
    'A bottle',
    'A spoon',
  ], topic: 'Plants'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> environmentMiddle = [
  q('What is a habitat?', 'The place an animal lives', [
    'The food an animal eats',
    'The sound an animal makes',
    'The colour of an animal',
  ], topic: 'Habitats'),
  q('What is a food chain?', 'Who eats whom', [
    'A chain of shops',
    'A kind of plant',
    'A weather chart',
  ], topic: 'Food chains'),
  q('What do plants need besides sunlight to make food?', 'Water', [
    'Sand',
    'Oil',
    'Plastic',
  ], topic: 'Plants'),
  q('What do roots absorb from the soil?', 'Water and minerals', [
    'Sunlight',
    'Oxygen',
    'Sugar',
  ], topic: 'Plants'),
  q('What is the main source of energy for life on Earth?', 'The Sun', [
    'The Moon',
    'The wind',
    'The soil',
  ], topic: 'Energy'),
  q('What is pollution?', 'Harmful waste in nature', [
    'Clean air',
    'Fresh water',
    'Green grass',
  ], topic: 'Pollution'),
  q('Which one is renewable energy?', 'Solar power', [
    'Coal',
    'Petrol',
    'Diesel',
  ], topic: 'Energy'),
  q('Which one pollutes the air?', 'Smoke', [
    'Rain',
    'Wind',
    'Sunlight',
  ], topic: 'Pollution'),
  q('What are the three Rs?', 'Reduce, reuse, recycle', [
    'Run, rest, read',
    'Red, round, ripe',
    'Rain, river, rock',
  ], topic: 'Clean world'),
  q('What does recycle mean?', 'Making old things into new', [
    'Throwing things away',
    'Burning things',
    'Burying things',
  ], topic: 'Clean world'),
  q('What is the water cycle?', 'Water moving around Earth', [
    'A bicycle for water',
    'A kind of tap',
    'A water bottle',
  ], topic: 'Water'),
  q('What happens when water heats up?', 'It evaporates', [
    'It freezes',
    'It disappears forever',
    'It turns to stone',
  ], topic: 'Water'),
  q('What are clouds made of?', 'Tiny water droplets', [
    'Cotton',
    'Smoke',
    'Sand',
  ], topic: 'Weather'),
  q('What is a drought?', 'A long time with no rain', [
    'A lot of rain',
    'A strong wind',
    'A cold night',
  ], topic: 'Weather'),
  q('What is a flood?', 'Too much water on land', [
    'Too little water',
    'A kind of cloud',
    'A dry field',
  ], topic: 'Weather'),
  q('Where do polar bears live?', 'The Arctic', [
    'The desert',
    'The rainforest',
    'The savanna',
  ], topic: 'Habitats'),
  q('Which habitat is hot and dry?', 'Desert', [
    'Rainforest',
    'Ocean',
    'Polar region',
  ], topic: 'Habitats'),
  q('Which habitat is full of trees and rain?', 'Rainforest', [
    'Desert',
    'Polar region',
    'Grassland',
  ], topic: 'Habitats'),
  q('What is soil made from?', 'Rocks and dead plants', [
    'Plastic and glass',
    'Only water',
    'Only sand',
  ], topic: 'Soil'),
  q('Which animal is a herbivore?', 'A cow', [
    'A lion',
    'A tiger',
    'A wolf',
  ], topic: 'Food chains'),
  q('Which animal is a carnivore?', 'A lion', [
    'A cow',
    'A goat',
    'A deer',
  ], topic: 'Food chains'),
  q('Which animal is an omnivore?', 'A bear', [
    'A cow',
    'A tiger',
    'A sheep',
  ], topic: 'Food chains'),
  q('What is a predator?', 'An animal that hunts', [
    'An animal that is hunted',
    'A kind of plant',
    'A kind of rock',
  ], topic: 'Food chains'),
  q('What is prey?', 'An animal that is hunted', [
    'An animal that hunts',
    'A kind of tree',
    'A kind of soil',
  ], topic: 'Food chains'),
  q('Why are bees important?', 'They pollinate flowers', [
    'They make rain',
    'They clean rivers',
    'They move soil',
  ], topic: 'Animals'),
  q('What is deforestation?', 'Cutting down forests', [
    'Planting trees',
    'Cleaning rivers',
    'Saving water',
  ], topic: 'Forests'),
  q('Why are trees important?', 'They give oxygen', [
    'They make plastic',
    'They drink petrol',
    'They cause floods',
  ], topic: 'Forests'),
  q('What is a national park?', 'A protected wild area', [
    'A city park with shops',
    'A kind of zoo',
    'A farm',
  ], topic: 'Conservation'),
  q('Which one is a renewable resource?', 'Wind', [
    'Coal',
    'Oil',
    'Natural gas',
  ], topic: 'Energy'),
  q('Which one is a fossil fuel?', 'Coal', [
    'Wind',
    'Sunlight',
    'Flowing water',
  ], topic: 'Energy'),
  q('What does a solar panel do?', 'Turns sunlight into power', [
    'Turns water into ice',
    'Turns wind into rain',
    'Turns soil into rock',
  ], topic: 'Energy'),
  q('What should we do with plastic?', 'Recycle it', [
    'Bury it in the garden',
    'Throw it in the river',
    'Burn it indoors',
  ], topic: 'Clean world'),
  q('What is composting?', 'Turning food waste into soil', [
    'Burning rubbish',
    'Burying plastic',
    'Freezing food',
  ], topic: 'Clean world'),
  q('What is an endangered animal?', 'One that is nearly gone', [
    'One that is very common',
    'One that lives in a zoo',
    'One that eats plants',
  ], topic: 'Conservation'),
  q('Which animal is endangered?', 'The tiger', [
    'The pigeon',
    'The housefly',
    'The squirrel',
  ], topic: 'Conservation'),
  q('What causes global warming?', 'Too many greenhouse gases', [
    'Too many trees',
    'Too much rain',
    'Too much wind',
  ], topic: 'Climate'),
  q('What is a greenhouse gas?', 'A gas that traps heat', [
    'A gas that cools Earth',
    'A gas that makes rain',
    'A gas that cleans air',
  ], topic: 'Climate'),
  q('What is the ozone layer?', 'A shield high in the sky', [
    'A layer of soil',
    'A kind of cloud',
    'A warm ocean',
  ], topic: 'Climate'),
  q('What is an ecosystem?', 'Living things and their home', [
    'A kind of machine',
    'A kind of weather',
    'A kind of building',
  ], topic: 'Habitats'),
  q('How can we save water?', 'Turn off the tap', [
    'Leave the tap running',
    'Water the road',
    'Wash the car daily',
  ], topic: 'Water'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> environmentBig = [
  q('What is biodiversity?', 'The variety of living things', [
    'The number of buildings',
    'The depth of oceans',
    'The height of mountains',
  ], topic: 'Biodiversity'),
  q('What is an ecosystem?', 'Living and non-living things together', [
    'Only the animals in a place',
    'Only the plants in a place',
    'A kind of weather',
  ], topic: 'Ecosystems'),
  q('What is a producer in a food chain?', 'A plant that makes food', [
    'An animal that eats plants',
    'An animal that eats meat',
    'A fungus that breaks things down',
  ], topic: 'Food chains'),
  q('What is a consumer?', 'An animal that eats', [
    'A plant that makes food',
    'A rock in the soil',
    'A kind of sunlight',
  ], topic: 'Food chains'),
  q('What is a decomposer?', 'It breaks down dead things', [
    'It makes sunlight',
    'It eats only meat',
    'It builds nests',
  ], topic: 'Food chains'),
  q('What is a food web?', 'Many food chains joined', [
    'A single food chain',
    'A kind of spider home',
    'A farming tool',
  ], topic: 'Food chains'),
  q('What is the greenhouse effect?', 'Trapping heat near Earth', [
    'Cooling the whole planet',
    'Making rain fall',
    'Cleaning the oceans',
  ], topic: 'Climate'),
  q(
    'Which gas is the main greenhouse gas from burning fuel?',
    'Carbon dioxide',
    ['Oxygen', 'Nitrogen', 'Helium'],
    topic: 'Climate',
  ),
  q('What is a carbon footprint?', 'The carbon we add to the air', [
    'A mark left by a shoe',
    'A kind of forest',
    'A unit of water',
  ], topic: 'Climate'),
  q('What is climate change?', 'Long-term change in weather', [
    'One rainy day',
    'A single hot afternoon',
    'A change in the time',
  ], topic: 'Climate'),
  q('What is renewable energy?', 'Energy that does not run out', [
    'Energy from coal',
    'Energy from petrol',
    'Energy from diesel',
  ], topic: 'Energy'),
  q('Which one is renewable?', 'Wind', [
    'Coal',
    'Oil',
    'Petrol',
  ], topic: 'Energy'),
  q('Which one is non-renewable?', 'Petrol', [
    'Wind',
    'Sunlight',
    'Flowing water',
  ], topic: 'Energy'),
  q('What is a fossil fuel?', 'Coal, oil and gas', [
    'Wind and sunlight',
    'Wood and leaves',
    'Water and steam',
  ], topic: 'Energy'),
  q('What does sustainable mean?', 'Using without harming the future', [
    'Using everything quickly',
    'Never using anything',
    'Buying more things',
  ], topic: 'Sustainability'),
  q('What is conservation?', 'Protecting nature', [
    'Building more roads',
    'Cutting more trees',
    'Draining wetlands',
  ], topic: 'Conservation'),
  q('What is deforestation?', 'Cutting down forests', [
    'Planting new trees',
    'Protecting wildlife',
    'Saving water',
  ], topic: 'Forests'),
  q('What is reforestation?', 'Planting new forests', [
    'Cutting old forests',
    'Burning forests',
    'Flooding forests',
  ], topic: 'Forests'),
  q('What is an endangered species?', 'A species at risk of dying out', [
    'A species that is very common',
    'A species that lives in zoos',
    'A species that eats plants',
  ], topic: 'Conservation'),
  q('What is extinction?', 'A species disappearing forever', [
    'A species moving home',
    'A species growing in number',
    'A species changing colour',
  ], topic: 'Conservation'),
  q('What is habitat loss?', 'Animals losing their home', [
    'Animals finding new food',
    'Animals growing bigger',
    'Animals sleeping longer',
  ], topic: 'Conservation'),
  q('What is poaching?', 'Illegal hunting', [
    'Legal farming',
    'Planting trees',
    'Feeding animals',
  ], topic: 'Conservation'),
  q('What is the biosphere?', 'All life on Earth', [
    'Only the oceans',
    'Only the sky',
    'Only the soil',
  ], topic: 'Ecosystems'),
  q('What is an ecological niche?', 'The role of a species', [
    'The colour of a species',
    'The size of a species',
    'The sound of a species',
  ], topic: 'Ecosystems'),
  q('What comes after evaporation in the water cycle?', 'Condensation', [
    'Precipitation',
    'Collection',
    'Freezing',
  ], topic: 'Water'),
  q('What is acid rain?', 'Rain polluted by gases', [
    'Rain that tastes sweet',
    'Rain made of acid only',
    'Rain that falls at night',
  ], topic: 'Pollution'),
  q('What is eutrophication?', 'Too many nutrients in water', [
    'Too little water in a river',
    'Too much salt in soil',
    'Too much wind in a forest',
  ], topic: 'Pollution'),
  q('What is a clean fuel for cars?', 'Electric power', [
    'Burning coal',
    'Burning wood',
    'Burning plastic',
  ], topic: 'Energy'),
  q('What does a wind turbine do?', 'Turns wind into electricity', [
    'Turns water into ice',
    'Turns soil into rock',
    'Turns sun into rain',
  ], topic: 'Energy'),
  q('What does a solar cell do?', 'Turns light into electricity', [
    'Turns wind into rain',
    'Turns water into steam',
    'Turns soil into food',
  ], topic: 'Energy'),
  q('What is a landfill?', 'A place for rubbish', [
    'A place for trees',
    'A place for animals',
    'A place for clouds',
  ], topic: 'Waste'),
  q('What are microplastics?', 'Very small pieces of plastic', [
    'Very large plastic bottles',
    'A kind of sea animal',
    'A kind of rock',
  ], topic: 'Waste'),
  q('What is an invasive species?', 'A species that spreads harmfully', [
    'A species that is native',
    'A species that is extinct',
    'A species that lives in a zoo',
  ], topic: 'Ecosystems'),
  q('What is an adaptation?', 'A feature that helps survival', [
    'A kind of pollution',
    'A kind of weather',
    'A kind of rock',
  ], topic: 'Ecosystems'),
  q('What is natural selection?', 'The best adapted survive', [
    'All animals survive equally',
    'Humans choose every animal',
    'Animals never change',
  ], topic: 'Ecosystems'),
  q('What is a keystone species?', 'A species many others depend on', [
    'A species that is very small',
    'A species that lives alone',
    'A species that is extinct',
  ], topic: 'Ecosystems'),
  q('Why are mangroves important?', 'They protect coasts', [
    'They make deserts',
    'They cause droughts',
    'They block all rain',
  ], topic: 'Conservation'),
  q('What is the Paris Agreement?', 'A world climate promise', [
    'A trade deal about cars',
    'A rule about fishing',
    'A plan to build cities',
  ], topic: 'Climate'),
  q('What is net zero?', 'Balancing carbon in and out', [
    'Using no energy at all',
    'Cutting down all trees',
    'Making no rain',
  ], topic: 'Climate'),
  q('What is an environmental impact?', 'The effect on nature', [
    'The cost of a toy',
    'The speed of a car',
    'The colour of a building',
  ], topic: 'Sustainability'),
];
