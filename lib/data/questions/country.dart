import '../models.dart';
import 'helpers.dart';

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5): flags and country names
// ---------------------------------------------------------------------------
final List<Question> countryLittle = [
  qi(
    'Which one is India’s flag?',
    ('🇮🇳', 'India'),
    [('🇺🇸', 'USA'), ('🇬🇧', 'UK'), ('🇯🇵', 'Japan')],
    topic: 'Flags',
  ),
  qi(
    'Which one is the USA’s flag?',
    ('🇺🇸', 'USA'),
    [('🇮🇳', 'India'), ('🇬🇧', 'UK'), ('🇧🇷', 'Brazil')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Japan’s flag?',
    ('🇯🇵', 'Japan'),
    [('🇮🇳', 'India'), ('🇺🇸', 'USA'), ('🇨🇳', 'China')],
    topic: 'Flags',
  ),
  qi(
    'Which one is France’s flag?',
    ('🇫🇷', 'France'),
    [('🇮🇹', 'Italy'), ('🇩🇪', 'Germany'), ('🇪🇸', 'Spain')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Brazil’s flag?',
    ('🇧🇷', 'Brazil'),
    [('🇦🇷', 'Argentina'), ('🇲🇽', 'Mexico'), ('🇨🇱', 'Chile')],
    topic: 'Flags',
  ),
  q('Which country do we live in?', 'India', [
    'China',
    'Japan',
    'Brazil',
  ], topic: 'Countries'),
  q('Which country has the Taj Mahal?', 'India', [
    'France',
    'Japan',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country has the Eiffel Tower?', 'France', [
    'India',
    'Japan',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country has the Great Wall?', 'China', [
    'India',
    'France',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country is shaped like a boot?', 'Italy', [
    'India',
    'France',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country has the pyramids of Giza?', 'Egypt', [
    'India',
    'France',
    'Japan',
  ], topic: 'Famous for'),
  q('Which country is famous for sushi?', 'Japan', [
    'India',
    'France',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country is famous for pizza?', 'Italy', [
    'India',
    'Japan',
    'Brazil',
  ], topic: 'Famous for'),
  q('Which country is famous for samba?', 'Brazil', [
    'India',
    'France',
    'Japan',
  ], topic: 'Famous for'),
  q('What is the capital of India?', 'New Delhi', [
    'Mumbai',
    'Kolkata',
    'Chennai',
  ], topic: 'Capitals'),
  q('What is the capital of France?', 'Paris', [
    'London',
    'Rome',
    'Berlin',
  ], topic: 'Capitals'),
  q('What is the capital of Japan?', 'Tokyo', [
    'Beijing',
    'Seoul',
    'Bangkok',
  ], topic: 'Capitals'),
  q('What is the capital of the USA?', 'Washington DC', [
    'New York',
    'Los Angeles',
    'Chicago',
  ], topic: 'Capitals'),
  q('What is the capital of the UK?', 'London', [
    'Paris',
    'Rome',
    'Berlin',
  ], topic: 'Capitals'),
  q('What is the capital of China?', 'Beijing', [
    'Tokyo',
    'Seoul',
    'Bangkok',
  ], topic: 'Capitals'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7): more flags and capitals
// ---------------------------------------------------------------------------
final List<Question> countryMiddle = [
  qi(
    'Which one is Germany’s flag?',
    ('🇩🇪', 'Germany'),
    [('🇫🇷', 'France'), ('🇮🇹', 'Italy'), ('🇪🇸', 'Spain')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Italy’s flag?',
    ('🇮🇹', 'Italy'),
    [('🇩🇪', 'Germany'), ('🇫🇷', 'France'), ('🇪🇸', 'Spain')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Spain’s flag?',
    ('🇪🇸', 'Spain'),
    [('🇵🇹', 'Portugal'), ('🇬🇷', 'Greece'), ('🇹🇷', 'Turkey')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Australia’s flag?',
    ('🇦🇺', 'Australia'),
    [('🇳🇿', 'New Zealand'), ('🇬🇧', 'UK'), ('🇺🇸', 'USA')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Canada’s flag?',
    ('🇨🇦', 'Canada'),
    [('🇺🇸', 'USA'), ('🇧🇷', 'Brazil'), ('🇲🇽', 'Mexico')],
    topic: 'Flags',
  ),
  q('Which country has the Colosseum?', 'Italy', [
    'France',
    'Spain',
    'Germany',
  ], topic: 'Famous for'),
  q('Which country has the Leaning Tower?', 'Italy', [
    'France',
    'Spain',
    'Germany',
  ], topic: 'Famous for'),
  q('Which country is famous for flamenco?', 'Spain', [
    'Italy',
    'France',
    'Germany',
  ], topic: 'Famous for'),
  q('Which country is famous for Oktoberfest?', 'Germany', [
    'France',
    'Italy',
    'Spain',
  ], topic: 'Famous for'),
  q('Which country is famous for the kangaroo?', 'Australia', [
    'New Zealand',
    'UK',
    'USA',
  ], topic: 'Famous for'),
  q('Which country is famous for maple syrup?', 'Canada', [
    'USA',
    'Brazil',
    'Mexico',
  ], topic: 'Famous for'),
  q('Which country has the Amazon rainforest?', 'Brazil', [
    'Mexico',
    'Argentina',
    'Chile',
  ], topic: 'Famous for'),
  q('Which country has Machu Picchu?', 'Peru', [
    'Brazil',
    'Mexico',
    'Argentina',
  ], topic: 'Famous for'),
  q('Which country has the Christ the Redeemer statue?', 'Brazil', [
    'Mexico',
    'Peru',
    'Argentina',
  ], topic: 'Famous for'),
  q('Which country is famous for the tango?', 'Argentina', [
    'Brazil',
    'Spain',
    'Mexico',
  ], topic: 'Famous for'),
  q('What is the capital of Germany?', 'Berlin', [
    'Munich',
    'Hamburg',
    'Frankfurt',
  ], topic: 'Capitals'),
  q('What is the capital of Italy?', 'Rome', [
    'Milan',
    'Venice',
    'Naples',
  ], topic: 'Capitals'),
  q('What is the capital of Spain?', 'Madrid', [
    'Barcelona',
    'Seville',
    'Valencia',
  ], topic: 'Capitals'),
  q('What is the capital of Australia?', 'Canberra', [
    'Sydney',
    'Melbourne',
    'Perth',
  ], topic: 'Capitals'),
  q('What is the capital of Canada?', 'Ottawa', [
    'Toronto',
    'Vancouver',
    'Montreal',
  ], topic: 'Capitals'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9): more countries and capitals
// ---------------------------------------------------------------------------
final List<Question> countryBig = [
  qi(
    'Which one is Russia’s flag?',
    ('🇷🇺', 'Russia'),
    [('🇨🇳', 'China'), ('🇯🇵', 'Japan'), ('🇰🇷', 'South Korea')],
    topic: 'Flags',
  ),
  qi(
    'Which one is South Korea’s flag?',
    ('🇰🇷', 'South Korea'),
    [('🇨🇳', 'China'), ('🇯🇵', 'Japan'), ('🇷🇺', 'Russia')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Egypt’s flag?',
    ('🇪🇬', 'Egypt'),
    [('🇲🇦', 'Morocco'), ('🇸🇦', 'Saudi Arabia'), ('🇹🇷', 'Turkey')],
    topic: 'Flags',
  ),
  qi(
    'Which one is South Africa’s flag?',
    ('🇿🇦', 'South Africa'),
    [('🇰🇪', 'Kenya'), ('🇳🇬', 'Nigeria'), ('🇪🇬', 'Egypt')],
    topic: 'Flags',
  ),
  qi(
    'Which one is Turkey’s flag?',
    ('🇹🇷', 'Turkey'),
    [('🇹🇳', 'Tunisia'), ('🇵🇰', 'Pakistan'), ('🇦🇿', 'Azerbaijan')],
    topic: 'Flags',
  ),
  q('Which country has the Kremlin?', 'Russia', [
    'China',
    'Japan',
    'Turkey',
  ], topic: 'Famous for'),
  q('Which country has the Forbidden City?', 'China', [
    'Russia',
    'Japan',
    'Turkey',
  ], topic: 'Famous for'),
  q('Which country has the Pyramids of the Sun?', 'Mexico', [
    'Peru',
    'Brazil',
    'Egypt',
  ], topic: 'Famous for'),
  q('Which country has Table Mountain?', 'South Africa', [
    'Kenya',
    'Egypt',
    'Morocco',
  ], topic: 'Famous for'),
  q('Which country is famous for the sari?', 'India', [
    'Pakistan',
    'Bangladesh',
    'Sri Lanka',
  ], topic: 'Famous for'),
  q('Which country is famous for the kimono?', 'Japan', [
    'China',
    'Korea',
    'Vietnam',
  ], topic: 'Famous for'),
  q('Which country is famous for the tango?', 'Argentina', [
    'Brazil',
    'Spain',
    'Mexico',
  ], topic: 'Famous for'),
  q('Which country has the most people?', 'India', [
    'China',
    'USA',
    'Indonesia',
  ], topic: 'Countries'),
  q('Which country is the largest by area?', 'Russia', [
    'Canada',
    'China',
    'USA',
  ], topic: 'Countries'),
  q('Which country has the longest coastline?', 'Canada', [
    'Russia',
    'Australia',
    'Indonesia',
  ], topic: 'Countries'),
  q('What is the capital of Russia?', 'Moscow', [
    'St Petersburg',
    'Kazan',
    'Novosibirsk',
  ], topic: 'Capitals'),
  q('What is the capital of China?', 'Beijing', [
    'Shanghai',
    'Hong Kong',
    'Guangzhou',
  ], topic: 'Capitals'),
  q('What is the capital of South Korea?', 'Seoul', [
    'Busan',
    'Incheon',
    'Daegu',
  ], topic: 'Capitals'),
  q('What is the capital of Egypt?', 'Cairo', [
    'Alexandria',
    'Luxor',
    'Giza',
  ], topic: 'Capitals'),
  q('What is the capital of Turkey?', 'Ankara', [
    'Istanbul',
    'Izmir',
    'Antalya',
  ], topic: 'Capitals'),
];
