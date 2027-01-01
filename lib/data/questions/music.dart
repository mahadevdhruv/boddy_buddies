import '../models.dart';
import 'helpers.dart';

/// Music content, split by level.
///
/// Little is naming instruments and loud, soft, high, low, fast and slow.
/// Middle adds families, tempo, dynamics and Indian instruments. Big adds
/// notation, composers and classical music.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> musicLittle = [
  q('Which instrument has keys?', 'A piano', [
    'A drum',
    'A flute',
    'A guitar',
  ], topic: 'Instruments'),
  q('Which instrument has strings?', 'A guitar', [
    'A drum',
    'A flute',
    'A trumpet',
  ], topic: 'Instruments'),
  q('Which instrument do you hit?', 'A drum', [
    'A flute',
    'A guitar',
    'A violin',
  ], topic: 'Instruments'),
  q('Which instrument do you blow?', 'A flute', [
    'A drum',
    'A guitar',
    'A piano',
  ], topic: 'Instruments'),
  q('Which instrument is the loudest?', 'A drum', [
    'A flute',
    'A triangle',
    'A whistle',
  ], topic: 'Loud and soft'),
  q('What do we call a group of singers?', 'A choir', [
    'A band of drums',
    'A team of players',
    'A group of dancers',
  ], topic: 'Singing'),
  q('What do we do when we hear music?', 'Listen', [
    'Eat',
    'Sleep',
    'Run',
  ], topic: 'Listening'),
  qi(
    'Which one is a music note?',
    ('🎵', 'Music note'),
    [('🍎', 'Apple'), ('🚗', 'Car'), ('🐶', 'Dog')],
    topic: 'Notes',
  ),
  qi(
    'Which one is a drum?',
    ('🥁', 'Drum'),
    [('🎸', 'Guitar'), ('🎹', 'Piano'), ('🎻', 'Violin')],
    topic: 'Instruments',
  ),
  qi(
    'Which one is a guitar?',
    ('🎸', 'Guitar'),
    [('🥁', 'Drum'), ('🎺', 'Trumpet'), ('🎻', 'Violin')],
    topic: 'Instruments',
  ),
  qi(
    'Which one is a piano?',
    ('🎹', 'Piano'),
    [('🥁', 'Drum'), ('🎺', 'Trumpet'), ('🎤', 'Microphone')],
    topic: 'Instruments',
  ),
  qi(
    'Which one is a violin?',
    ('🎻', 'Violin'),
    [('🥁', 'Drum'), ('🎸', 'Guitar'), ('🎹', 'Piano')],
    topic: 'Instruments',
  ),
  qi(
    'Which one is a trumpet?',
    ('🎺', 'Trumpet'),
    [('🥁', 'Drum'), ('🎹', 'Piano'), ('🎻', 'Violin')],
    topic: 'Instruments',
  ),
  qi(
    'Which one is a microphone?',
    ('🎤', 'Microphone'),
    [('🥁', 'Drum'), ('🎹', 'Piano'), ('🎸', 'Guitar')],
    topic: 'Singing',
  ),
  q('What do we call a person who sings?', 'A singer', [
    'A painter',
    'A driver',
    'A baker',
  ], topic: 'People'),
  q('What do we call a person who plays music?', 'A musician', [
    'A farmer',
    'A pilot',
    'A doctor',
  ], topic: 'People'),
  q('Which animal moves slowly, like slow music?', 'A turtle', [
    'A rabbit',
    'A horse',
    'A bird',
  ], topic: 'Fast and slow'),
  q('A whisper is what?', 'Soft', [
    'Loud',
    'Fast',
    'High',
  ], topic: 'Loud and soft'),
  q('A shout is what?', 'Loud', [
    'Soft',
    'Slow',
    'Low',
  ], topic: 'Loud and soft'),
  q("A bird's tweet is what?", 'High', [
    'Low',
    'Loud',
    'Slow',
  ], topic: 'High and low'),
  q('A big drum sounds what?', 'Low', [
    'High',
    'Soft',
    'Fast',
  ], topic: 'High and low'),
  q('What do we do with our hands to make a beat?', 'Clap', [
    'Sleep',
    'Eat',
    'Hide',
  ], topic: 'Rhythm'),
  q('Which one is a song?', 'Twinkle, twinkle, little star', [
    'A chair',
    'A colour',
    'A number',
  ], topic: 'Songs'),
  q('Which is a musical instrument?', 'A flute', [
    'A spoon',
    'A chair',
    'A book',
  ], topic: 'Instruments'),
  q('Which one is not an instrument?', 'A spoon', [
    'A drum',
    'A flute',
    'A guitar',
  ], topic: 'Instruments'),
  q('What do we use to sing?', 'Our voice', [
    'Our feet',
    'Our hair',
    'Our shoes',
  ], topic: 'Singing'),
  q('What is a beat?', 'A steady pulse', [
    'A colour',
    'A shape',
    'A smell',
  ], topic: 'Rhythm'),
  q('What is a rhythm?', 'A pattern of sounds', [
    'A kind of instrument',
    'A colour',
    'A shape',
  ], topic: 'Rhythm'),
  q('Do we sing with our mouth or our feet?', 'Our mouth', [
    'Our feet',
    'Our hands',
    'Our hair',
  ], topic: 'Singing'),
  q('Which one is a nursery rhyme?', 'Baa Baa Black Sheep', [
    'A chair',
    'A number',
    'A colour',
  ], topic: 'Songs'),
  q('Which one makes music?', 'A radio', [
    'A pillow',
    'A cup',
    'A shoe',
  ], topic: 'Listening'),
  q('What do we do at a concert?', 'Listen to music', [
    'Sleep',
    'Cook',
    'Swim',
  ], topic: 'Listening'),
  q('Which is a music note name?', 'Do', [
    'Blue',
    'Table',
    'Run',
  ], topic: 'Notes'),
  q('Which note comes after do?', 'Re', ['Mi', 'Fa', 'So'], topic: 'Notes'),
  q('Which is louder?', 'A drum', [
    'A triangle',
    'A flute',
    'A whisper',
  ], topic: 'Loud and soft'),
  q('Which is a keyboard instrument?', 'A piano', [
    'A drum',
    'A flute',
    'A violin',
  ], topic: 'Instruments'),
  q('Which instrument is played with a bow?', 'A violin', [
    'A drum',
    'A flute',
    'A trumpet',
  ], topic: 'Instruments'),
  q('Which is a wind instrument?', 'A flute', [
    'A drum',
    'A guitar',
    'A piano',
  ], topic: 'Instruments'),
  q('Which is a percussion instrument?', 'A drum', [
    'A flute',
    'A guitar',
    'A violin',
  ], topic: 'Instruments'),
  q('What do we call a group of people playing music together?', 'A band', [
    'A queue',
    'A pile',
    'A row',
  ], topic: 'People'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> musicMiddle = [
  q('How many strings does a standard guitar have?', '6', [
    '4',
    '5',
    '8',
  ], topic: 'Instruments'),
  q('How many keys does a piano have?', '88', [
    '44',
    '66',
    '100',
  ], topic: 'Instruments'),
  q('Which family does a flute belong to?', 'Woodwind', [
    'Brass',
    'Strings',
    'Percussion',
  ], topic: 'Instrument families'),
  q('Which family does a trumpet belong to?', 'Brass', [
    'Woodwind',
    'Strings',
    'Percussion',
  ], topic: 'Instrument families'),
  q('Which family does a drum belong to?', 'Percussion', [
    'Brass',
    'Woodwind',
    'Strings',
  ], topic: 'Instrument families'),
  q('Which family does a violin belong to?', 'Strings', [
    'Brass',
    'Woodwind',
    'Percussion',
  ], topic: 'Instrument families'),
  q('Which is a string instrument?', 'A cello', [
    'A flute',
    'A trumpet',
    'A drum',
  ], topic: 'Instrument families'),
  q('Which is a brass instrument?', 'A trombone', [
    'A violin',
    'A flute',
    'A drum',
  ], topic: 'Instrument families'),
  q('Which is a woodwind instrument?', 'A clarinet', [
    'A cello',
    'A trumpet',
    'A drum',
  ], topic: 'Instrument families'),
  q('Which Indian instrument has strings?', 'The sitar', [
    'The tabla',
    'The bansuri',
    'The dhol',
  ], topic: 'Indian music'),
  q('Which Indian instrument is a drum?', 'The tabla', [
    'The sitar',
    'The bansuri',
    'The sarod',
  ], topic: 'Indian music'),
  q('Which Indian instrument is a flute?', 'The bansuri', [
    'The sitar',
    'The tabla',
    'The sarangi',
  ], topic: 'Indian music'),
  q('Which Indian instrument has keys and bellows?', 'The harmonium', [
    'The tabla',
    'The sitar',
    'The flute',
  ], topic: 'Indian music'),
  q('What is a group of musicians called?', 'A band', [
    'A team',
    'A crew',
    'A crowd',
  ], topic: 'People'),
  q('What is the speed of music called?', 'Tempo', [
    'Pitch',
    'Dynamics',
    'Rhythm',
  ], topic: 'Elements'),
  q('What is loudness and softness called?', 'Dynamics', [
    'Tempo',
    'Pitch',
    'Rhythm',
  ], topic: 'Elements'),
  q('What is how high or low a sound is called?', 'Pitch', [
    'Tempo',
    'Dynamics',
    'Rhythm',
  ], topic: 'Elements'),
  q('How many beats are in a four four bar?', '4', [
    '2',
    '3',
    '6',
  ], topic: 'Rhythm'),
  q('What do we call a tune you can hum?', 'A melody', [
    'A harmony',
    'A rest',
    'A clef',
  ], topic: 'Elements'),
  q('What is harmony?', 'Notes played together', [
    'One note played alone',
    'A kind of drum',
    'A silence',
  ], topic: 'Elements'),
  q('What is the pattern of beats called?', 'Rhythm', [
    'Pitch',
    'Tempo',
    'Dynamics',
  ], topic: 'Elements'),
  q('What is a rest in music?', 'A silence', [
    'A loud note',
    'A fast note',
    'A high note',
  ], topic: 'Notation'),
  q('What does forte mean?', 'Loud', [
    'Soft',
    'Fast',
    'Slow',
  ], topic: 'Dynamics'),
  q('What does piano mean in music?', 'Soft', [
    'Loud',
    'Fast',
    'Slow',
  ], topic: 'Dynamics'),
  q('What does allegro mean?', 'Fast', [
    'Slow',
    'Loud',
    'Soft',
  ], topic: 'Tempo'),
  q('What does adagio mean?', 'Slow', ['Fast', 'Loud', 'Soft'], topic: 'Tempo'),
  q('How many lines are in a music staff?', '5', [
    '4',
    '6',
    '7',
  ], topic: 'Notation'),
  q('What is the symbol at the start of a staff called?', 'A clef', [
    'A rest',
    'A note',
    'A bar',
  ], topic: 'Notation'),
  q('How many beats is a semibreve worth?', '4', [
    '1',
    '2',
    '3',
  ], topic: 'Notation'),
  q('How many beats is a quarter note worth in 4/4 time?', '1', [
    '2',
    '3',
    '4',
  ], topic: 'Notation'),
  q('Which instrument has pedals and strings inside?', 'A piano', [
    'A flute',
    'A drum',
    'A trumpet',
  ], topic: 'Instruments'),
  q('Which instrument do you shake?', 'A maraca', [
    'A flute',
    'A violin',
    'A trumpet',
  ], topic: 'Instruments'),
  q('Which is the largest string instrument?', 'The double bass', [
    'The violin',
    'The viola',
    'The cello',
  ], topic: 'Instruments'),
  q('Which is the smallest woodwind instrument?', 'The piccolo', [
    'The flute',
    'The clarinet',
    'The oboe',
  ], topic: 'Instruments'),
  q('Who writes music?', 'A composer', [
    'A singer',
    'A dancer',
    'A painter',
  ], topic: 'People'),
  q('What are the words of a song called?', 'Lyrics', [
    'Notes',
    'Chords',
    'Beats',
  ], topic: 'Songs'),
  q('What is an orchestra?', 'A large group of musicians', [
    'A single singer',
    'A kind of drum',
    'A kind of dance',
  ], topic: 'People'),
  q('Which instrument usually leads the orchestra?', 'The violin', [
    'The drum',
    'The flute',
    'The trumpet',
  ], topic: 'People'),
  q('Which drum is played in Gujarat folk music?', 'The dhol', [
    'The sitar',
    'The bansuri',
    'The harmonium',
  ], topic: 'Indian music'),
  q('What is the national song of India called?', 'Vande Mataram', [
    'Jana Gana Mana',
    'Jai Hind',
    'Sare Jahan Se Achha',
  ], topic: 'Indian music'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> musicBig = [
  q('What does crescendo mean?', 'Getting louder', [
    'Getting softer',
    'Getting faster',
    'Getting slower',
  ], topic: 'Dynamics'),
  q('What does diminuendo mean?', 'Getting softer', [
    'Getting louder',
    'Getting faster',
    'Getting slower',
  ], topic: 'Dynamics'),
  q('What is a chord?', 'Three or more notes together', [
    'One long note',
    'A kind of drum',
    'A silence',
  ], topic: 'Harmony'),
  q('What is an octave?', 'Eight notes apart', [
    'Two notes apart',
    'Four notes apart',
    'Twelve notes apart',
  ], topic: 'Pitch'),
  q('How many semitones are in an octave?', '12', [
    '7',
    '8',
    '10',
  ], topic: 'Pitch'),
  q('What does a sharp do?', 'Raises a note by a semitone', [
    'Lowers a note by a semitone',
    'Makes it louder',
    'Makes it longer',
  ], topic: 'Notation'),
  q('What does a flat do?', 'Lowers a note by a semitone', [
    'Raises a note by a semitone',
    'Makes it softer',
    'Makes it shorter',
  ], topic: 'Notation'),
  q('What is the relative minor of C major?', 'A minor', [
    'D minor',
    'E minor',
    'G minor',
  ], topic: 'Theory'),
  q('How many sharps are in the key of G major?', '1', [
    '0',
    '2',
    '3',
  ], topic: 'Theory'),
  q('What does a time signature tell you?', 'Beats in each bar', [
    'How loud to play',
    'How fast to play',
    'Which instrument to use',
  ], topic: 'Theory'),
  q('What does three four mean?', 'Three beats in each bar', [
    'Four beats in each bar',
    'Three instruments play',
    'Play for three minutes',
  ], topic: 'Theory'),
  q('What is syncopation?', 'Accenting the off beat', [
    'Playing very softly',
    'Playing very fast',
    'Playing all notes at once',
  ], topic: 'Rhythm'),
  q('What is a scale?', 'Notes in order', [
    'A kind of drum',
    'A group of singers',
    'A loud chord',
  ], topic: 'Theory'),
  q('What is a key signature?', 'Sharps or flats at the start', [
    'The singer name',
    'The speed of the song',
    'The loudness of the song',
  ], topic: 'Theory'),
  q('What is a sonata?', 'A piece for instruments', [
    'A song for one voice only',
    'A kind of dance',
    'A kind of drum',
  ], topic: 'Forms'),
  q('What is a symphony?', 'A large work for orchestra', [
    'A short song for children',
    'A kind of drum',
    'A single note',
  ], topic: 'Forms'),
  q('Who composed the Fifth Symphony?', 'Beethoven', [
    'Mozart',
    'Bach',
    'Vivaldi',
  ], topic: 'Composers'),
  q('Who composed The Four Seasons?', 'Vivaldi', [
    'Beethoven',
    'Mozart',
    'Chopin',
  ], topic: 'Composers'),
  q('Who was the great musician in Akbar court?', 'Tansen', [
    'Bismillah Khan',
    'Ravi Shankar',
    'Tyagaraja',
  ], topic: 'Indian music'),
  q('Which Indian classical tradition comes from the south?', 'Carnatic', [
    'Hindustani',
    'Folk',
    'Sufi',
  ], topic: 'Indian music'),
  q('Which is a Hindustani instrument?', 'The sitar', [
    'The veena',
    'The mridangam',
    'The ghatam',
  ], topic: 'Indian music'),
  q('What is a raga?', 'A melodic framework', [
    'A rhythmic cycle',
    'A kind of drum',
    'A loud chord',
  ], topic: 'Indian music'),
  q('What is a tala?', 'A rhythmic cycle', [
    'A melodic framework',
    'A kind of flute',
    'A kind of song',
  ], topic: 'Indian music'),
  q('Which instrument provides a drone in Indian music?', 'The tanpura', [
    'The tabla',
    'The dhol',
    'The bansuri',
  ], topic: 'Indian music'),
  q('How many strings does a violin have?', '4', [
    '3',
    '5',
    '6',
  ], topic: 'Instruments'),
  q('Which instrument uses a reed?', 'A clarinet', [
    'A flute',
    'A trumpet',
    'A violin',
  ], topic: 'Instruments'),
  q('Which instrument is played with mallets?', 'A xylophone', [
    'A violin',
    'A flute',
    'A trumpet',
  ], topic: 'Instruments'),
  q('What is the highest female voice called?', 'Soprano', [
    'Alto',
    'Tenor',
    'Bass',
  ], topic: 'Voices'),
  q('What is the lowest male voice called?', 'Bass', [
    'Tenor',
    'Alto',
    'Soprano',
  ], topic: 'Voices'),
  q('What is an ensemble?', 'A group playing together', [
    'A single singer',
    'A kind of drum',
    'A silence',
  ], topic: 'People'),
  q('What does a conductor do?', 'Leads the orchestra', [
    'Plays every instrument',
    'Writes the words',
    'Builds the instruments',
  ], topic: 'People'),
  q('What is a metronome for?', 'Keeping a steady beat', [
    'Making the sound louder',
    'Recording the voice',
    'Changing the words',
  ], topic: 'Rhythm'),
  q('What is a microphone for?', 'Capturing sound', [
    'Making light',
    'Making heat',
    'Storing files',
  ], topic: 'Sound'),
  q('What does an amplifier do?', 'Makes sound louder', [
    'Makes sound softer',
    'Makes sound higher',
    'Makes sound slower',
  ], topic: 'Sound'),
  q('What is frequency measured in?', 'Hertz', [
    'Metres',
    'Litres',
    'Degrees',
  ], topic: 'Sound'),
  q('What does a higher frequency sound like?', 'A higher pitch', [
    'A lower pitch',
    'A quieter sound',
    'A longer sound',
  ], topic: 'Sound'),
  q('What is the speed of sound in air?', 'About 343 metres per second', [
    'About 3 metres per second',
    'About 3,000 metres per second',
    'About 300,000 metres per second',
  ], topic: 'Sound'),
  q('What is silence in music called?', 'A rest', [
    'A chord',
    'A scale',
    'A clef',
  ], topic: 'Notation'),
  q('What is a piece with a repeated main section called?', 'A rondo', [
    'A sonata',
    'A scale',
    'A chord',
  ], topic: 'Forms'),
  q('What is improvisation?', 'Making music up as you play', [
    'Copying a song exactly',
    'Writing down every note',
    'Playing very softly',
  ], topic: 'Forms'),
];
