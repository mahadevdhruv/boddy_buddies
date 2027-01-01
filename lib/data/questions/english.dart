import '../models.dart';
import 'helpers.dart';

/// English content, split by level.
///
/// Little is letters, sounds, opposites and naming words. Middle adds spelling
/// patterns, plurals and simple grammar. Big adds word types, tenses,
/// prefixes and comprehension.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> englishLittle = [
  q('Which letter comes after A?', 'B', ['C', 'D', 'E'], topic: 'Alphabet'),
  q('Which letter comes before D?', 'C', ['B', 'E', 'F'], topic: 'Alphabet'),
  q('Which letter is a vowel?', 'A', ['B', 'C', 'D'], topic: 'Letters'),
  q('Which word starts with the letter B?', 'Ball', [
    'Cat',
    'Sun',
    'Egg',
  ], topic: 'Beginning sounds'),
  q('Which word starts with the letter S?', 'Sun', [
    'Ball',
    'Dog',
    'Ant',
  ], topic: 'Beginning sounds'),
  q('What is the opposite of big?', 'Small', [
    'Tall',
    'Wide',
    'Long',
  ], topic: 'Opposites'),
  q('What is the opposite of hot?', 'Cold', [
    'Warm',
    'Wet',
    'Soft',
  ], topic: 'Opposites'),
  q('What is the opposite of up?', 'Down', [
    'Top',
    'High',
    'Over',
  ], topic: 'Opposites'),
  q('What is the opposite of day?', 'Night', [
    'Sun',
    'Noon',
    'Light',
  ], topic: 'Opposites'),
  q('What is the opposite of happy?', 'Sad', [
    'Glad',
    'Kind',
    'Funny',
  ], topic: 'Opposites'),
  q('What is the opposite of fast?', 'Slow', [
    'Quick',
    'Loud',
    'Hard',
  ], topic: 'Opposites'),
  qi(
    'Which one is red?',
    ('🍎', 'Red apple'),
    [('🍌', 'Yellow banana'), ('🥦', 'Green broccoli')],
    topic: 'Colours',
  ),
  q('Which animal can bark?', 'Dog', [
    'Cat',
    'Cow',
    'Duck',
  ], topic: 'Naming words'),
  q('What is the plural of cat?', 'Cats', [
    'Cates',
    'Caties',
    'Cat',
  ], topic: 'Plurals'),
  q('What is the plural of dog?', 'Dogs', [
    'Doges',
    'Dogies',
    'Dog',
  ], topic: 'Plurals'),
  q('Which word rhymes with cat?', 'Hat', [
    'Dog',
    'Sun',
    'Cup',
  ], topic: 'Rhyming'),
  q('Which word rhymes with ball?', 'Wall', [
    'Tree',
    'Fish',
    'Pen',
  ], topic: 'Rhyming'),
  q('Which letter does the word apple start with?', 'A', [
    'E',
    'I',
    'O',
  ], topic: 'Beginning sounds'),
  q('Which letter does the word sun start with?', 'S', [
    'C',
    'M',
    'N',
  ], topic: 'Beginning sounds'),
  q('Which letter does the word moon start with?', 'M', [
    'N',
    'W',
    'S',
  ], topic: 'Beginning sounds'),
  q('How many letters are in the word cat?', '3', [
    '2',
    '4',
    '5',
  ], topic: 'Spelling'),
  q('Which one is a capital letter?', 'A', ['b', 'c', 'd'], topic: 'Letters'),
  q('Which one is a small letter?', 'b', ['A', 'B', 'C'], topic: 'Letters'),
  q('What do we do with a book?', 'Read it', [
    'Eat it',
    'Throw it',
    'Wear it',
  ], topic: 'Action words'),
  q('Which one is a naming word?', 'Table', [
    'Run',
    'Jump',
    'Quickly',
  ], topic: 'Naming words'),
  q('Which one is an action word?', 'Jump', [
    'Table',
    'Blue',
    'Cat',
  ], topic: 'Action words'),
  q('Which one is a colour word?', 'Blue', [
    'Run',
    'Table',
    'Sing',
  ], topic: 'Colours'),
  q('Which word starts with M?', 'Moon', [
    'Sun',
    'Tree',
    'Ant',
  ], topic: 'Beginning sounds'),
  q('Which word ends with the letter n?', 'Sun', [
    'Cat',
    'Dog',
    'Cup',
  ], topic: 'Ending sounds'),
  q('Which word ends with the letter t?', 'Cat', [
    'Sun',
    'Dog',
    'Cup',
  ], topic: 'Ending sounds'),
  q('Which word is a greeting?', 'Hello', [
    'Table',
    'Blue',
    'Jump',
  ], topic: 'Greetings'),
  q('Which word is polite?', 'Please', [
    'Run',
    'Blue',
    'Table',
  ], topic: 'Politeness'),
  q('Which one is a body part?', 'Hand', [
    'Cup',
    'Tree',
    'Shoe',
  ], topic: 'Naming words'),
  q('Which one is a fruit?', 'Banana', [
    'Carrot',
    'Potato',
    'Onion',
  ], topic: 'Naming words'),
  q('Which one is a shape word?', 'Circle', [
    'Run',
    'Happy',
    'Sing',
  ], topic: 'Naming words'),
  q('What is the opposite of open?', 'Close', [
    'Push',
    'Pull',
    'Lift',
  ], topic: 'Opposites'),
  q('What is the opposite of wet?', 'Dry', [
    'Cold',
    'Soft',
    'Warm',
  ], topic: 'Opposites'),
  q('What is the opposite of in?', 'Out', [
    'On',
    'Up',
    'Over',
  ], topic: 'Opposites'),
  q('What is the opposite of young?', 'Old', [
    'New',
    'Small',
    'Tall',
  ], topic: 'Opposites'),
  q('Which word rhymes with sun?', 'Fun', [
    'Cat',
    'Dog',
    'Pen',
  ], topic: 'Rhyming'),
].map((question) => question.keepEnglish).toList();

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> englishMiddle = [
  q('Which word is spelled correctly?', 'because', [
    'becuase',
    'becose',
    'becaus',
  ], topic: 'Spelling'),
  q('Which word is spelled correctly?', 'friend', [
    'freind',
    'frend',
    'frien',
  ], topic: 'Spelling'),
  q('What is the plural of box?', 'boxes', [
    'boxs',
    'boxies',
    'box',
  ], topic: 'Plurals'),
  q('What is the plural of baby?', 'babies', [
    'babys',
    'babyies',
    'baby',
  ], topic: 'Plurals'),
  q('What is the plural of mouse?', 'mice', [
    'mouses',
    'mices',
    'mouse',
  ], topic: 'Plurals'),
  q('What is the past tense of jump?', 'jumped', [
    'jumping',
    'jumps',
    'jump',
  ], topic: 'Past tense'),
  q('What is the past tense of run?', 'ran', [
    'runned',
    'running',
    'runs',
  ], topic: 'Past tense'),
  q('Which word is an adjective?', 'happy', [
    'run',
    'table',
    'quickly',
  ], topic: 'Word types'),
  q('Which word is a verb?', 'sing', [
    'blue',
    'chair',
    'happy',
  ], topic: 'Word types'),
  q('Which word is a noun?', 'chair', [
    'run',
    'blue',
    'quickly',
  ], topic: 'Word types'),
  q('Which sentence is correct?', 'She is happy.', [
    'She are happy.',
    'She am happy.',
    'She be happy.',
  ], topic: 'Sentences'),
  q('Which word is a proper noun?', 'India', [
    'dog',
    'ball',
    'tree',
  ], topic: 'Nouns'),
  q('Which punctuation mark ends a question?', '?', [
    '.',
    '!',
    ',',
  ], topic: 'Punctuation'),
  q('Which punctuation mark ends a statement?', '.', [
    '?',
    '!',
    ',',
  ], topic: 'Punctuation'),
  q('Which word rhymes with light?', 'night', [
    'late',
    'lamp',
    'leaf',
  ], topic: 'Rhyming'),
  q('Which word rhymes with cake?', 'lake', [
    'cat',
    'cook',
    'cup',
  ], topic: 'Rhyming'),
  q('Which two letters make the sound at the start of chair?', 'ch', [
    'sh',
    'th',
    'wh',
  ], topic: 'Phonics'),
  q('Which word has the sh sound?', 'ship', [
    'cat',
    'dog',
    'pen',
  ], topic: 'Phonics'),
  q('Which word has a long a sound?', 'cake', [
    'cat',
    'cap',
    'man',
  ], topic: 'Phonics'),
  q('Which word has a short i sound?', 'sit', [
    'site',
    'kite',
    'bike',
  ], topic: 'Phonics'),
  q('What is the opposite of brave?', 'scared', [
    'bold',
    'strong',
    'happy',
  ], topic: 'Opposites'),
  q('What is the opposite of empty?', 'full', [
    'open',
    'wide',
    'heavy',
  ], topic: 'Opposites'),
  q('What is the opposite of difficult?', 'easy', [
    'hard',
    'long',
    'slow',
  ], topic: 'Opposites'),
  q('Which word means the same as happy?', 'glad', [
    'sad',
    'angry',
    'tired',
  ], topic: 'Synonyms'),
  q('Which word means the same as big?', 'large', [
    'small',
    'tiny',
    'short',
  ], topic: 'Synonyms'),
  q('Which one is a complete sentence?', 'The dog runs.', [
    'Runs fast dog',
    'Dog the runs',
    'Running dog fast',
  ], topic: 'Sentences'),
  q('I ___ to school every day.', 'go', [
    'goes',
    'going',
    'gone',
  ], topic: 'Verbs'),
  q('She ___ a red hat.', 'has', ['have', 'haves', 'having'], topic: 'Verbs'),
  q('They ___ playing outside.', 'are', ['is', 'am', 'be'], topic: 'Verbs'),
  q('The cat is ___ the table.', 'on', [
    'in',
    'at',
    'of',
  ], topic: 'Prepositions'),
  q('The bird flies ___ the sky.', 'in', [
    'on',
    'at',
    'of',
  ], topic: 'Prepositions'),
  q('Which word means the same as small?', 'tiny', [
    'huge',
    'tall',
    'wide',
  ], topic: 'Synonyms'),
  q('What is the opposite of always?', 'never', [
    'often',
    'sometimes',
    'usually',
  ], topic: 'Opposites'),
  q('How many syllables are in butterfly?', '3', [
    '1',
    '2',
    '4',
  ], topic: 'Syllables'),
  q('How many syllables are in apple?', '2', [
    '1',
    '3',
    '4',
  ], topic: 'Syllables'),
  q('Which word comes first in alphabetical order?', 'apple', [
    'ball',
    'cat',
    'dog',
  ], topic: 'Alphabet'),
  q('Which word comes last in alphabetical order?', 'zebra', [
    'ant',
    'cat',
    'dog',
  ], topic: 'Alphabet'),
  q('What does enormous mean?', 'Very big', [
    'Very small',
    'Very fast',
    'Very cold',
  ], topic: 'Vocabulary'),
  q('What does quick mean?', 'Fast', [
    'Slow',
    'Loud',
    'Soft',
  ], topic: 'Vocabulary'),
  q('Which sentence uses capital letters correctly?', 'I live in India.', [
    'i live in india.',
    'I live in india.',
    'i Live In India.',
  ], topic: 'Punctuation'),
].map((question) => question.keepEnglish).toList();

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> englishBig = [
  q('Which word is an adverb?', 'quickly', [
    'happy',
    'chair',
    'run',
  ], topic: 'Word types'),
  q('Which word is a pronoun?', 'she', [
    'table',
    'blue',
    'run',
  ], topic: 'Word types'),
  q('Which word is a conjunction?', 'and', [
    'under',
    'quickly',
    'happy',
  ], topic: 'Word types'),
  q('Which word is a preposition?', 'under', [
    'and',
    'she',
    'run',
  ], topic: 'Word types'),
  q('What is the plural of child?', 'children', [
    'childs',
    'childes',
    'childrens',
  ], topic: 'Plurals'),
  q('What is the plural of tooth?', 'teeth', [
    'tooths',
    'toothes',
    'teeths',
  ], topic: 'Plurals'),
  q('What is the past tense of teach?', 'taught', [
    'teached',
    'teaching',
    'teachs',
  ], topic: 'Past tense'),
  q('What is the past tense of buy?', 'bought', [
    'buyed',
    'buying',
    'buys',
  ], topic: 'Past tense'),
  q('I have ___ my homework.', 'done', ['did', 'do', 'doing'], topic: 'Verbs'),
  q('She ___ to the market yesterday.', 'went', [
    'go',
    'goes',
    'going',
  ], topic: 'Past tense'),
  q('Which sentence uses their correctly?', 'They lost their ball.', [
    'They lost there ball.',
    'They lost they are ball.',
    'They lost theyre ball.',
  ], topic: 'Homophones'),
  q('Which one is a compound word?', 'sunflower', [
    'sunny',
    'flowery',
    'garden',
  ], topic: 'Word building'),
  q('What is the contraction of do not?', "don't", [
    "doesn't",
    "didn't",
    "won't",
  ], topic: 'Contractions'),
  q("What does don't mean?", 'do not', [
    'did not',
    'does not',
    'will not',
  ], topic: 'Contractions'),
  q('Which word means the same as begin?', 'start', [
    'stop',
    'end',
    'finish',
  ], topic: 'Synonyms'),
  q('What is the opposite of ancient?', 'modern', [
    'old',
    'past',
    'early',
  ], topic: 'Opposites'),
  q('Which word means the same as courageous?', 'brave', [
    'afraid',
    'weak',
    'quiet',
  ], topic: 'Synonyms'),
  q('What is the opposite of generous?', 'selfish', [
    'kind',
    'giving',
    'helpful',
  ], topic: 'Opposites'),
  q('What does fragile mean?', 'Breaks easily', [
    'Very heavy',
    'Very loud',
    'Very fast',
  ], topic: 'Vocabulary'),
  q('What does curious mean?', 'Wants to know', [
    'Very tired',
    'Very angry',
    'Very shy',
  ], topic: 'Vocabulary'),
  q('Which word is spelled correctly?', 'necessary', [
    'neccessary',
    'necesary',
    'necessery',
  ], topic: 'Spelling'),
  q('Which word is spelled correctly?', 'beautiful', [
    'beutiful',
    'beatiful',
    'beutifull',
  ], topic: 'Spelling'),
  q('Which word is spelled correctly?', 'receive', [
    'recieve',
    'receve',
    'recive',
  ], topic: 'Spelling'),
  q('Which word has a silent letter?', 'knife', [
    'cat',
    'dog',
    'sun',
  ], topic: 'Spelling'),
  q('Which word has a prefix?', 'unhappy', [
    'happy',
    'happily',
    'happiness',
  ], topic: 'Word building'),
  q('Which word has a suffix?', 'kindness', [
    'kind',
    'unkind',
    'table',
  ], topic: 'Word building'),
  q('What does the prefix un mean?', 'Not', [
    'Again',
    'Before',
    'Very',
  ], topic: 'Word building'),
  q('What does the suffix less mean?', 'Without', [
    'Full of',
    'Again',
    'Before',
  ], topic: 'Word building'),
  q('Which word means the same as happy?', 'delighted', [
    'sad',
    'angry',
    'bored',
  ], topic: 'Synonyms'),
  q('Which sentence is in the past tense?', 'We played outside.', [
    'We play outside.',
    'We are playing.',
    'We will play.',
  ], topic: 'Tenses'),
  q('Which sentence is a question?', 'Where is my bag?', [
    'I found my bag.',
    'My bag is here.',
    'What a big bag!',
  ], topic: 'Sentences'),
  q('What is the subject of: The tall boy ran fast?', 'The tall boy', [
    'ran',
    'fast',
    'The tall boy ran',
  ], topic: 'Sentences'),
  q('What is the verb in: Birds sing sweetly?', 'sing', [
    'Birds',
    'sweetly',
    'Birds sing',
  ], topic: 'Sentences'),
  q('Neither Tom ___ Sam was late.', 'nor', [
    'or',
    'and',
    'but',
  ], topic: 'Conjunctions'),
  q('If it rains, we ___ stay home.', 'will', [
    'was',
    'were',
    'been',
  ], topic: 'Verbs'),
  q('What do we call a person who writes books?', 'author', [
    'builder',
    'driver',
    'farmer',
  ], topic: 'Vocabulary'),
  q('What do we call a place where books are kept?', 'library', [
    'bakery',
    'factory',
    'station',
  ], topic: 'Vocabulary'),
  q('What does exhausted mean?', 'Very tired', [
    'Very happy',
    'Very hungry',
    'Very tall',
  ], topic: 'Vocabulary'),
  q('Which sentence is in the correct order?', 'I ate an apple.', [
    'An apple ate I.',
    'Ate I an apple.',
    'Apple an I ate.',
  ], topic: 'Sentences'),
  q('Which sentence has the correct punctuation?', 'Wow, that is great!', [
    'wow that is great',
    'Wow that is great?',
    'wow, that is great.',
  ], topic: 'Punctuation'),
].map((question) => question.keepEnglish).toList();
