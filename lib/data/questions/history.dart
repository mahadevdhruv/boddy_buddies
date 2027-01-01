import '../models.dart';
import 'helpers.dart';

/// History content, split by level.
///
/// History is about people and change: what came before us, how things were
/// made, and how life got to be the way it is. Every question stays gentle.
/// Wars are mentioned only as something people worked to end.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> historyLittle = [
  q('What do we call the time that has already gone?', 'The past', [
    'The future',
    'Tomorrow',
    'Next week',
  ], topic: 'Time'),
  q('What do we call the time that is happening now?', 'The present', [
    'The past',
    'Long ago',
    'Last year',
  ], topic: 'Time'),
  q('What do we call the time that has not come yet?', 'The future', [
    'The past',
    'Yesterday',
    'Long ago',
  ], topic: 'Time'),
  q('Who are your parents\' parents?', 'Your grandparents', [
    'Your teachers',
    'Your neighbours',
    'Your cousins',
  ], topic: 'Family'),
  q('What did people use before cars to travel?', 'Horses and carts', [
    'Aeroplanes',
    'Rockets',
    'Trains only',
  ], topic: 'Travel'),
  q('Which came first: a bullock cart or a car?', 'A bullock cart', [
    'A car',
    'A rocket',
    'A bicycle',
  ], topic: 'Travel'),
  q('Which came first: a candle or an electric bulb?', 'A candle', [
    'An electric bulb',
    'A torch',
    'A laser',
  ], topic: 'Inventions'),
  q('What did people write on long ago in India?', 'Palm leaves', [
    'Computer screens',
    'Plastic sheets',
    'Glass windows',
  ], topic: 'Writing'),
  qi(
    'Which one is an old oil lamp?',
    ('🪔', 'Oil lamp'),
    [('💡', 'Light bulb'), ('🔦', 'Torch'), ('🕯️', 'Candle')],
    topic: 'Inventions',
  ),
  q('What is a museum for old things called?', 'A museum', [
    'A bakery',
    'A garage',
    'A playground',
  ], topic: 'Museums'),
  q('Who was Mahatma Gandhi?', 'A leader who helped India become free', [
    'A famous cricket player',
    'A king of England',
    'An inventor of cars',
  ], topic: 'Leaders'),
  q('What is a monument?', 'An old building people remember', [
    'A new toy shop',
    'A kind of fruit',
    'A kind of animal',
  ], topic: 'Monuments'),
  qi(
    'Which one is the Taj Mahal?',
    ('🕌', 'Taj Mahal'),
    [('🏰', 'Castle'), ('🏠', 'House'), ('⛺', 'Tent')],
    topic: 'Monuments',
  ),
  q('What did people use to light a fire long ago?', 'Stones and wood', [
    'Electric switches',
    'Batteries',
    'Gas lighters',
  ], topic: 'Inventions'),
  q('What is an old story about the past called?', 'A legend', [
    'A weather report',
    'A shopping list',
    'A bus route',
  ], topic: 'Stories'),
  q('What do we call a very old object dug from the ground?', 'A find', [
    'A new toy',
    'A fresh fruit',
    'A clean shirt',
  ], topic: 'Museums'),
  q('How did people send news long ago?', 'By letter', [
    'By mobile phone',
    'By email',
    'By video call',
  ], topic: 'Writing'),
  q('Which came first: a letter or an email?', 'A letter', [
    'An email',
    'A video call',
    'A text message',
  ], topic: 'Writing'),
  q('What is a photograph of long ago called?', 'An old photo', [
    'A new drawing',
    'A future plan',
    'A live video',
  ], topic: 'Time'),
  q('Who tells us stories about when they were young?', 'Our grandparents', [
    'Our postman',
    'Our bus driver',
    'Our shopkeeper',
  ], topic: 'Family'),
  q('What did children play with long ago?', 'Wooden toys', [
    'Tablet games',
    'Robot pets',
    'Video games',
  ], topic: 'Family'),
  q('Which came first: a wooden toy or a tablet?', 'A wooden toy', [
    'A tablet',
    'A smart watch',
    'A computer',
  ], topic: 'Inventions'),
  q('What do we call a place that keeps old records?', 'An archive', [
    'A cinema',
    'A bakery',
    'A garden',
  ], topic: 'Museums'),
  q('Who builds old buildings and monuments?', 'People long ago', [
    'Machines alone',
    'Animals',
    'The wind',
  ], topic: 'Monuments'),
  q('What is the old way of writing called?', 'Handwriting', [
    'Printing',
    'Typing',
    'Recording',
  ], topic: 'Writing'),
  q('What is a palace?', 'A grand home for a king or queen', [
    'A small shop',
    'A school bus',
    'A farm field',
  ], topic: 'Monuments'),
  q('What did a king wear on his head?', 'A crown', [
    'A helmet',
    'A cap',
    'A scarf',
  ], topic: 'Leaders'),
  q('Which came first: the wheel or the aeroplane?', 'The wheel', [
    'The aeroplane',
    'The rocket',
    'The helicopter',
  ], topic: 'Inventions'),
  qi(
    'Which one is a crown?',
    ('👑', 'Crown'),
    [('🎩', 'Top hat'), ('🧢', 'Cap'), ('⛑️', 'Helmet')],
    topic: 'Leaders',
  ),
  q('What is a fort?', 'A strong old building for defence', [
    'A kind of garden',
    'A kind of train',
    'A kind of school',
  ], topic: 'Monuments'),
  q('Which is older: a cave painting or a printed book?', 'A cave painting', [
    'A printed book',
    'A magazine',
    'A newspaper',
  ], topic: 'Writing'),
  q('What do people do on a special old day each year?', 'Remember it', [
    'Forget it',
    'Sell it',
    'Hide it',
  ], topic: 'Time'),
  q('What did people use to keep food cold long ago?', 'A deep pit or cellar', [
    'A freezer',
    'A fridge',
    'A cooler bag',
  ], topic: 'Inventions'),
  q(
    'Which came first: a steam train or a fast electric train?',
    'A steam train',
    ['A fast electric train', 'A monorail', 'A metro'],
    topic: 'Travel',
  ),
  q('What is a candle made of?', 'Wax', [
    'Glass',
    'Metal',
    'Stone',
  ], topic: 'Inventions'),
  q('Who works in a museum and explains the old things?', 'A guide', [
    'A chef',
    'A pilot',
    'A farmer',
  ], topic: 'Museums'),
  q('What is a statue?', 'A carved or cast figure', [
    'A kind of song',
    'A kind of drink',
    'A kind of cloud',
  ], topic: 'Monuments'),
  q('Which is older: a clay pot or a plastic bottle?', 'A clay pot', [
    'A plastic bottle',
    'A steel can',
    'A paper cup',
  ], topic: 'Inventions'),
  q('What do we call the story of a family?', 'Family history', [
    'Family dinner',
    'Family car',
    'Family game',
  ], topic: 'Family'),
  q('Why do we keep old photographs?', 'To remember people and times', [
    'To make the house heavy',
    'To sell the frames',
    'To block the windows',
  ], topic: 'Family'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> historyMiddle = [
  q('What is a timeline?', 'Events in the order they happened', [
    'A line drawn on a map',
    'A kind of clock',
    'A kind of train track',
  ], topic: 'Time'),
  q('What does BC mean in dates?', 'Before Christ', [
    'Before Computers',
    'Big City',
    'By Cart',
  ], topic: 'Time'),
  q('What does AD mean in dates?', 'In the year of our Lord (Anno Domini)', [
    'Always Dark',
    'Ancient Days',
    'All Done',
  ], topic: 'Time'),
  q('Which ancient civilisation built the pyramids?', 'Ancient Egypt', [
    'Ancient Rome',
    'Ancient China',
    'Ancient Greece',
  ], topic: 'Civilisations'),
  q('Which river did the Indus Valley people live beside?', 'The Indus', [
    'The Nile',
    'The Amazon',
    'The Thames',
  ], topic: 'Civilisations'),
  q('Which ancient city was in the Indus Valley?', 'Mohenjo-daro', [
    'Athens',
    'Rome',
    'Cairo',
  ], topic: 'Civilisations'),
  q('What were the Indus Valley streets built with?', 'Baked bricks', [
    'Plastic sheets',
    'Steel beams',
    'Glass blocks',
  ], topic: 'Civilisations'),
  q('Who was Ashoka?', 'An emperor who chose peace', [
    'A Greek sailor',
    'An Egyptian queen',
    'A Chinese poet',
  ], topic: 'Leaders'),
  q('Who built the Grand Trunk Road?', 'Sher Shah Suri', [
    'Alexander the Great',
    'Julius Caesar',
    'Genghis Khan',
  ], topic: 'Leaders'),
  q('Who was Akbar?', 'A Mughal emperor', [
    'A British general',
    'A Greek philosopher',
    'A Viking chief',
  ], topic: 'Leaders'),
  q('What is a dynasty?', 'A family that rules for years', [
    'A kind of palace',
    'A kind of road',
    'A kind of coin',
  ], topic: 'Leaders'),
  q('Which empire built the Taj Mahal?', 'The Mughal empire', [
    'The Roman empire',
    'The British empire',
    'The Greek empire',
  ], topic: 'Monuments'),
  q('Who built the Taj Mahal?', 'Shah Jahan', [
    'Akbar',
    'Ashoka',
    'Sher Shah Suri',
  ], topic: 'Monuments'),
  q('What is a primary source?', 'Something made at the time', [
    'A book written much later',
    'A modern film',
    'A school essay',
  ], topic: 'Sources'),
  q('Which is a primary source about a king?', 'A coin from his reign', [
    'A modern cartoon',
    'A school play',
    'A blog post',
  ], topic: 'Sources'),
  q('What is archaeology?', 'Studying the past from objects', [
    'Studying the weather',
    'Studying the stars',
    'Studying music',
  ], topic: 'Sources'),
  q('What is an invention?', 'Something new that is made', [
    'Something old that is lost',
    'A kind of story',
    'A kind of dance',
  ], topic: 'Inventions'),
  q('Who invented the printing press in Europe?', 'Johannes Gutenberg', [
    'Isaac Newton',
    'Thomas Edison',
    'Galileo Galilei',
  ], topic: 'Inventions'),
  q('What did the printing press make cheaper?', 'Books', [
    'Bread',
    'Shoes',
    'Ships',
  ], topic: 'Inventions'),
  q('Who greatly improved the steam engine?', 'James Watt', [
    'Isaac Newton',
    'Charles Darwin',
    'Albert Einstein',
  ], topic: 'Inventions'),
  q('What did the steam engine power first?', 'Factories and trains', [
    'Aeroplanes',
    'Rockets',
    'Submarines',
  ], topic: 'Inventions'),
  q('Who was the first person to walk on the Moon?', 'Neil Armstrong', [
    'Yuri Gagarin',
    'Kalpana Chawla',
    'Rakesh Sharma',
  ], topic: 'Space'),
  q('Who was the first person in space?', 'Yuri Gagarin', [
    'Neil Armstrong',
    'Rakesh Sharma',
    'Sunita Williams',
  ], topic: 'Space'),
  q('Who was the first Indian in space?', 'Rakesh Sharma', [
    'Kalpana Chawla',
    'Neil Armstrong',
    'Yuri Gagarin',
  ], topic: 'Space'),
  q('What did the East India Company trade first?', 'Spices and cloth', [
    'Cars and trains',
    'Computers and phones',
    'Aeroplanes',
  ], topic: 'India'),
  q('In which year did India become independent?', '1947', [
    '1857',
    '1920',
    '1962',
  ], topic: 'India'),
  q('Who led the Salt March in 1930?', 'Mahatma Gandhi', [
    'Jawaharlal Nehru',
    'Subhas Chandra Bose',
    'Bhagat Singh',
  ], topic: 'India'),
  q('What was the Salt March a protest against?', 'A tax on salt', [
    'A tax on books',
    'A tax on cloth',
    'A tax on tea',
  ], topic: 'India'),
  q('Who was the first Prime Minister of India?', 'Jawaharlal Nehru', [
    'Sardar Patel',
    'Mahatma Gandhi',
    'Rajendra Prasad',
  ], topic: 'India'),
  q('What is a republic?', 'A country with elected leaders', [
    'A country with a king forever',
    'A country with no rules',
    'A country with no people',
  ], topic: 'India'),
  q('What did people use before paper money?', 'Coins and barter', [
    'Credit cards',
    'Mobile payments',
    'Cheques',
  ], topic: 'Inventions'),
  q('What is the wheel an example of?', 'An early invention', [
    'A modern gadget',
    'A kind of food',
    'A kind of song',
  ], topic: 'Inventions'),
  q('Which came first: the bicycle or the motor car?', 'The bicycle', [
    'The motor car',
    'The aeroplane',
    'The rocket',
  ], topic: 'Travel'),
  q('What did the first trains burn for power?', 'Coal', [
    'Petrol',
    'Electricity',
    'Solar power',
  ], topic: 'Travel'),
  q('What is a colony?', 'A place ruled by another country', [
    'A place with no people',
    'A place on the Moon',
    'A place under the sea',
  ], topic: 'India'),
  q('What is a historian?', 'A person who studies the past', [
    'A person who cooks food',
    'A person who flies planes',
    'A person who grows crops',
  ], topic: 'Sources'),
  q('What is an excavation?', 'Carefully digging up an old site', [
    'Building a new road',
    'Planting a garden',
    'Painting a wall',
  ], topic: 'Sources'),
  q('What is a fossil?', 'A trace of an old living thing', [
    'A new kind of stone',
    'A kind of fuel',
    'A kind of tool',
  ], topic: 'Sources'),
  q('What was the Silk Road?', 'An old trade route to Asia', [
    'A road made of silk cloth',
    'A railway in Europe',
    'A river in Africa',
  ], topic: 'Travel'),
  q('What did traders carry on the Silk Road?', 'Silk, spices and ideas', [
    'Only water',
    'Only stones',
    'Only animals',
  ], topic: 'Travel'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> historyBig = [
  q('What is chronology?', 'Putting events in time order', [
    'Drawing maps of countries',
    'Counting money',
    'Naming plants',
  ], topic: 'Time'),
  q('What is a century?', 'One hundred years', [
    'Ten years',
    'One thousand years',
    'Fifty years',
  ], topic: 'Time'),
  q('What is a decade?', 'Ten years', [
    'One hundred years',
    'Five years',
    'One thousand years',
  ], topic: 'Time'),
  q('What is a millennium?', 'One thousand years', [
    'One hundred years',
    'Ten years',
    'One million years',
  ], topic: 'Time'),
  q(
    'Why can two historians tell a story differently?',
    'They use different sources',
    [
      'One of them is always lying',
      'History is only a game',
      'There is only one source',
    ],
    topic: 'Sources',
  ),
  q('What is bias in history?', 'A one-sided way of telling events', [
    'A kind of old coin',
    'A type of building',
    'A kind of map',
  ], topic: 'Sources'),
  q('What makes a source reliable?', 'It can be checked against others', [
    'It is very long',
    'It has pictures',
    'It is very old',
  ], topic: 'Sources'),
  q('What was the Renaissance?', 'A rebirth of art and learning', [
    'A kind of war',
    'A type of ship',
    'A farming method',
  ], topic: 'Europe'),
  q('Where did the Renaissance begin?', 'Italy', [
    'India',
    'China',
    'Brazil',
  ], topic: 'Europe'),
  q('Who painted the Mona Lisa?', 'Leonardo da Vinci', [
    'Michelangelo',
    'Raphael',
    'Vincent van Gogh',
  ], topic: 'Europe'),
  q('What did the Industrial Revolution change?', 'How goods were made', [
    'How rivers flow',
    'How plants grow',
    'How stars move',
  ], topic: 'Inventions'),
  q('Where did the Industrial Revolution begin?', 'Britain', [
    'India',
    'Japan',
    'Egypt',
  ], topic: 'Inventions'),
  q('What is a factory system?', 'Many workers making goods in one place', [
    'One person working at home',
    'A market with no goods',
    'A farm with no workers',
  ], topic: 'Inventions'),
  q('What did the spinning jenny do?', 'Spin thread faster', [
    'Weave silk by hand',
    'Print books',
    'Pump water',
  ], topic: 'Inventions'),
  q('What was the Enlightenment?', 'A time of new ideas about reason', [
    'A time with no books',
    'A kind of festival',
    'A type of ship',
  ], topic: 'Europe'),
  q('What did the French Revolution challenge?', 'The power of kings', [
    'The use of wheels',
    'The growing of crops',
    'The building of ships',
  ], topic: 'Europe'),
  q('What is a revolution?', 'A big, fast change in a country', [
    'A slow change in weather',
    'A kind of dance',
    'A kind of building',
  ], topic: 'Europe'),
  q('When did the First World War begin?', '1914', [
    '1939',
    '1947',
    '1905',
  ], topic: 'World'),
  q('When did the Second World War end?', '1945', [
    '1918',
    '1939',
    '1950',
  ], topic: 'World'),
  q('What was set up in 1945 to keep peace?', 'The United Nations', [
    'The European Union',
    'The Olympic Games',
    'The World Bank',
  ], topic: 'World'),
  q(
    'What is the Universal Declaration of Human Rights?',
    'A promise of rights for all people',
    ['A list of train times', 'A plan for one country', 'A book of recipes'],
    topic: 'World',
  ),
  q('What does the UN do?', 'Helps countries work together', [
    'Rules every country alone',
    'Builds all the roads',
    'Grows all the food',
  ], topic: 'World'),
  q('Who was Rosa Parks?', 'She stood up for equal rights', [
    'A famous painter',
    'An astronaut',
    'A queen of Spain',
  ], topic: 'World'),
  q('Who was Nelson Mandela?', 'A leader who ended apartheid', [
    'An inventor of the telephone',
    'A Roman emperor',
    'A composer of symphonies',
  ], topic: 'World'),
  q('What was apartheid?', 'A system that separated people unfairly', [
    'A kind of farming',
    'A kind of music',
    'A kind of ship',
  ], topic: 'World'),
  q('What is a constitution?', 'The basic rules of a country', [
    'A list of festivals',
    'A kind of anthem',
    'A kind of map',
  ], topic: 'India'),
  q('When did the Indian Constitution come into force?', '1950', [
    '1947',
    '1935',
    '1962',
  ], topic: 'India'),
  q(
    'Who chaired the drafting committee of the Indian Constitution?',
    'B. R. Ambedkar',
    ['Jawaharlal Nehru', 'Sardar Patel', 'Rajendra Prasad'],
    topic: 'India',
  ),
  q('What is the Dandi March also called?', 'The Salt March', [
    'The Freedom Run',
    'The Long Walk',
    'The Cotton March',
  ], topic: 'India'),
  q('What did the Quit India Movement ask for?', 'The end of British rule', [
    'More railways',
    'Free schools',
    'New coins',
  ], topic: 'India'),
  q(
    'What was the partition of India in 1947?',
    'The split into India and Pakistan',
    ['A new railway line', 'A kind of festival', 'A trade agreement'],
    topic: 'India',
  ),
  q(
    'Which ancient empire was led by Chandragupta Maurya?',
    'The Mauryan empire',
    ['The Gupta empire', 'The Mughal empire', 'The Chola empire'],
    topic: 'India',
  ),
  q('What was the Gupta period known for?', 'Science, maths and art', [
    'Building the Taj Mahal',
    'Inventing the train',
    'Founding the UN',
  ], topic: 'India'),
  q('Who wrote the Arthashastra?', 'Kautilya', [
    'Kalidasa',
    'Aryabhata',
    'Panini',
  ], topic: 'India'),
  q('What did Aryabhata work on?', 'Maths and astronomy', [
    'Painting and sculpture',
    'Ships and sailing',
    'Farming and crops',
  ], topic: 'India'),
  q(
    'What is the difference between prehistory and history?',
    'History has written records',
    [
      'Prehistory is newer',
      'History has no people',
      'Prehistory is only about animals',
    ],
    topic: 'Sources',
  ),
  q('What is an oral tradition?', 'Stories passed on by speaking', [
    'Stories carved in stone',
    'Stories printed in books',
    'Stories stored on phones',
  ], topic: 'Sources'),
  q('Why are museums important?', 'They keep objects safe for everyone', [
    'They sell the objects',
    'They hide the objects',
    'They break the objects',
  ], topic: 'Sources'),
  q('What is a heritage site?', 'A place protected for its history', [
    'A place to build factories',
    'A place with no history',
    'A place for parking',
  ], topic: 'Sources'),
  q('What does "industrial" describe?', 'Making goods in factories', [
    'Growing crops by hand',
    'Fishing in rivers',
    'Travelling by horse',
  ], topic: 'Inventions'),
];
