import '../models.dart';
import 'helpers.dart';

/// Coding content, split by level.
///
/// No computer is needed. Little is directions, sequences and what a computer
/// is. Middle adds loops, conditions, variables and binary. Big adds
/// algorithms, data structures and staying safe online.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> codingLittle = [
  q('What do we call the steps a computer follows?', 'A program', [
    'A song',
    'A picture',
    'A story',
  ], topic: 'Computers'),
  q('Which device has a screen and a keyboard?', 'A computer', [
    'A ball',
    'A cup',
    'A chair',
  ], topic: 'Computers'),
  qi(
    'Which one is a robot?',
    ('🤖', 'Robot'),
    [('🍎', 'Apple'), ('🐶', 'Dog'), ('🚗', 'Car')],
    topic: 'Robots',
  ),
  q('What do we press to type letters?', 'The keyboard', [
    'The screen',
    'The mouse',
    'The speaker',
  ], topic: 'Computers'),
  q('What do we use to move the pointer?', 'The mouse', [
    'The keyboard',
    'The screen',
    'The printer',
  ], topic: 'Computers'),
  q('What do we call a mistake in a program?', 'A bug', [
    'A star',
    'A loop',
    'A block',
  ], topic: 'Debugging'),
  qi(
    'What comes next?',
    ('⬆️', 'Up'),
    [('⬇️', 'Down'), ('➡️', 'Right')],
    visual: '⬆️ ⬇️ ⬆️ ⬇️',
    topic: 'Patterns',
  ),
  q('What is an instruction for a computer?', 'A step it follows', [
    'A colour',
    'A sound',
    'A picture',
  ], topic: 'Computers'),
  q('What is the brain of a computer called?', 'The processor', [
    'The screen',
    'The mouse',
    'The keyboard',
  ], topic: 'Computers'),
  q('What do we do first with a computer?', 'Turn it on', [
    'Turn it off',
    'Wash it',
    'Paint it',
  ], topic: 'Computers'),
  q('What do we do when a program stops working?', 'Fix it', [
    'Eat it',
    'Hide it',
    'Break it',
  ], topic: 'Debugging'),
  q('What do we call the shapes we snap together to code?', 'Blocks', [
    'Cups',
    'Shoes',
    'Books',
  ], topic: 'Coding'),
  q('Which way does a robot move to go ahead?', 'Forward', [
    'Backward',
    'Sideways',
    'Up',
  ], topic: 'Directions'),
  q('What is the opposite of forward?', 'Backward', [
    'Up',
    'Left',
    'Right',
  ], topic: 'Directions'),
  q('What is the opposite of left?', 'Right', [
    'Up',
    'Down',
    'Forward',
  ], topic: 'Directions'),
  q('The robot faces up and turns right. What does it face?', 'Right', [
    'Left',
    'Down',
    'Up',
  ], topic: 'Directions'),
  q('Which one is in order?', '1, 2, 3', [
    '3, 1, 2',
    '2, 3, 1',
    '1, 3, 2',
  ], topic: 'Sequences'),
  qi(
    'What comes next?',
    ('🍎', 'Apple'),
    [('🍌', 'Banana'), ('🍇', 'Grapes')],
    visual: '🍎 🍌 🍎 🍌',
    topic: 'Patterns',
  ),
  q('What does a computer need to work?', 'Power', [
    'Water',
    'Sand',
    'Paint',
  ], topic: 'Computers'),
  q('Which one is a screen?', 'A monitor', [
    'A mouse',
    'A keyboard',
    'A cable',
  ], topic: 'Computers'),
  q('What is a list of steps called?', 'An algorithm', [
    'A song',
    'A colour',
    'A picture',
  ], topic: 'Coding'),
  q('What do we call steps that happen in order?', 'A sequence', [
    'A loop',
    'A bug',
    'A block',
  ], topic: 'Coding'),
  q('What is it called when a step repeats?', 'A loop', [
    'A bug',
    'A screen',
    'A mouse',
  ], topic: 'Coding'),
  qi(
    'Which one is a light?',
    ('🔴', 'Red light'),
    [('💻', 'Laptop'), ('📱', 'Phone')],
    topic: 'Robots',
  ),
  qi(
    'Which one is a computer?',
    ('💻', 'Laptop'),
    [('🍎', 'Apple'), ('🐶', 'Dog'), ('🚗', 'Car')],
    topic: 'Computers',
  ),
  qi(
    'Which one is a game controller?',
    ('🎮', 'Game controller'),
    [('🍎', 'Apple'), ('🐱', 'Cat'), ('🪑', 'Chair')],
    topic: 'Computers',
  ),
  q('What should we do before a big task?', 'Make a plan', [
    'Give up',
    'Run away',
    'Hide',
  ], topic: 'Coding'),
  qi(
    'Which way does the arrow point?',
    ('⬆️', 'Up'),
    [('⬇️', 'Down'), ('➡️', 'Right'), ('⬅️', 'Left')],
    visual: '⬆️',
    topic: 'Directions',
  ),
  qi(
    'Which way does the arrow point?',
    ('➡️', 'Right'),
    [('⬆️', 'Up'), ('⬇️', 'Down'), ('⬅️', 'Left')],
    visual: '➡️',
    topic: 'Directions',
  ),
  qi(
    'Which way does the arrow point?',
    ('⬇️', 'Down'),
    [('⬆️', 'Up'), ('➡️', 'Right'), ('⬅️', 'Left')],
    visual: '⬇️',
    topic: 'Directions',
  ),
  qi(
    'Which way does the arrow point?',
    ('⬅️', 'Left'),
    [('⬆️', 'Up'), ('➡️', 'Right'), ('⬇️', 'Down')],
    visual: '⬅️',
    topic: 'Directions',
  ),
  q('What is a command?', 'An order for the computer', [
    'A colour',
    'A song',
    'A picture',
  ], topic: 'Coding'),
  q('What is a bug?', 'A mistake in code', [
    'A fly',
    'A star',
    'A button',
  ], topic: 'Debugging'),
  q('What repeats steps?', 'A loop', [
    'A bug',
    'A screen',
    'A keyboard',
  ], topic: 'Coding'),
  q('Which word chooses between two things?', 'If', [
    'Always',
    'Never',
    'Loop',
  ], topic: 'Coding'),
  q('What can a robot do?', 'Follow instructions', [
    'Grow food',
    'Dream',
    'Get thirsty',
  ], topic: 'Robots'),
  q('What is a pattern?', 'Something that repeats', [
    'Something random',
    'A mistake',
    'A colour',
  ], topic: 'Patterns'),
  qi(
    'Which one starts a game?',
    ('▶️', 'Play button'),
    [('⏹️', 'Stop button'), ('⏸️', 'Pause button')],
    topic: 'Computers',
  ),
  qi(
    'Which one stops a game?',
    ('⏹️', 'Stop button'),
    [('▶️', 'Play button'), ('⏸️', 'Pause button')],
    topic: 'Computers',
  ),
  q('What do we do after writing a program?', 'Test it', [
    'Eat it',
    'Hide it',
    'Forget it',
  ], topic: 'Coding'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> codingMiddle = [
  q('What is an algorithm?', 'A list of steps', [
    'A kind of screen',
    'A colour',
    'A game',
  ], topic: 'Coding'),
  q('What is a loop used for?', 'Repeating steps', [
    'Drawing a picture',
    'Turning off the screen',
    'Saving a file',
  ], topic: 'Coding'),
  q('Which word is a condition?', 'If', [
    'Loop',
    'Print',
    'Start',
  ], topic: 'Coding'),
  q('What does if do?', 'Chooses between actions', [
    'Repeats forever',
    'Turns off the screen',
    'Saves a file',
  ], topic: 'Coding'),
  q('What is a variable?', 'A box that stores a value', [
    'A kind of screen',
    'A mistake',
    'A colour',
  ], topic: 'Coding'),
  q('What is debugging?', 'Finding and fixing mistakes', [
    'Writing a story',
    'Drawing a picture',
    'Turning on the screen',
  ], topic: 'Debugging'),
  q('What does a bug do?', 'Makes the program wrong', [
    'Makes it faster',
    'Makes it colourful',
    'Makes it louder',
  ], topic: 'Debugging'),
  q('What is a sequence?', 'Steps in order', [
    'A random list',
    'A mistake',
    'A colour',
  ], topic: 'Coding'),
  q('Where does a program begin?', 'At the start', [
    'In the middle',
    'At the end',
    'Anywhere',
  ], topic: 'Coding'),
  q('What is code?', 'Instructions for a computer', [
    'A song',
    'A picture',
    'A story',
  ], topic: 'Coding'),
  q('Which one is an input device?', 'A keyboard', [
    'A screen',
    'A speaker',
    'A printer',
  ], topic: 'Computers'),
  q('Which one is an output device?', 'A screen', [
    'A keyboard',
    'A mouse',
    'A microphone',
  ], topic: 'Computers'),
  q('What is a sensor?', 'A device that detects things', [
    'A kind of screen',
    'A kind of game',
    'A kind of cable',
  ], topic: 'Robots'),
  q('What does a robot use to see?', 'A camera', [
    'A speaker',
    'A wheel',
    'A battery',
  ], topic: 'Robots'),
  q('What does a robot use to move?', 'A motor', [
    'A camera',
    'A speaker',
    'A screen',
  ], topic: 'Robots'),
  q(
    'The robot faces up and turns a quarter turn right. What does it face?',
    'Right',
    ['Left', 'Down', 'Up'],
    topic: 'Directions',
  ),
  q('The robot faces right and turns left twice. What does it face?', 'Left', [
    'Right',
    'Up',
    'Down',
  ], topic: 'Directions'),
  q('What is pseudocode?', 'Steps written in plain words', [
    'A kind of screen',
    'A colour',
    'A game',
  ], topic: 'Coding'),
  q('What is a function?', 'A named block of steps', [
    'A kind of screen',
    'A mistake',
    'A colour',
  ], topic: 'Coding'),
  q('What is a sprite?', 'A character on the screen', [
    'A kind of cable',
    'A mistake',
    'A keyboard',
  ], topic: 'Coding'),
  q('What is an event?', 'Something that happens', [
    'A kind of screen',
    'A colour',
    'A cable',
  ], topic: 'Coding'),
  q('What does a start block do?', 'Begins the program', [
    'Ends the program',
    'Deletes the program',
    'Copies the program',
  ], topic: 'Coding'),
  q('Which block repeats steps?', 'A loop', [
    'A start block',
    'A colour block',
    'A sound block',
  ], topic: 'Coding'),
  q('How many times does repeat 3 run?', '3 times', [
    '1 time',
    '2 times',
    '4 times',
  ], topic: 'Coding'),
  q('What is binary?', 'Numbers made of 0 and 1', [
    'Numbers made of 1 to 9',
    'Letters only',
    'Colours only',
  ], topic: 'Binary'),
  q('Which one is a binary number?', '1010', [
    '1234',
    '9876',
    '5555',
  ], topic: 'Binary'),
  q('What does a computer store data as?', 'Zeros and ones', [
    'Colours and shapes',
    'Letters and words',
    'Sounds and smells',
  ], topic: 'Binary'),
  q('What is a bit?', 'A zero or a one', [
    'Eight bytes',
    'A kind of screen',
    'A kind of cable',
  ], topic: 'Binary'),
  q('What is eight bits called?', 'A byte', [
    'A bit',
    'A pixel',
    'A file',
  ], topic: 'Binary'),
  q('What does a sorting algorithm do?', 'Puts things in order', [
    'Draws a picture',
    'Plays a song',
    'Turns off the screen',
  ], topic: 'Coding'),
  q('What does a search algorithm do?', 'Looks for something', [
    'Draws a picture',
    'Plays a song',
    'Saves a file',
  ], topic: 'Coding'),
  q('What is a comment in code?', 'A note for people reading the code', [
    'A bug',
    'A loop',
    'A screen',
  ], topic: 'Coding'),
  q('How do we fix a bug?', 'Correct the code', [
    'Turn off the screen',
    'Delete the keyboard',
    'Paint the computer',
  ], topic: 'Debugging'),
  q('What should we do before writing code?', 'Plan the steps', [
    'Guess',
    'Give up',
    'Hide the computer',
  ], topic: 'Coding'),
  q('What is a robot?', 'A machine that follows instructions', [
    'A kind of plant',
    'A kind of food',
    'A kind of weather',
  ], topic: 'Robots'),
  q('Which one is not a computer?', 'A pencil', [
    'A laptop',
    'A phone',
    'A tablet',
  ], topic: 'Computers'),
  q('What is a keyboard used for?', 'Typing', [
    'Printing',
    'Listening',
    'Cooling',
  ], topic: 'Computers'),
  q('What is a screen used for?', 'Showing things', [
    'Typing',
    'Printing',
    'Cooling',
  ], topic: 'Computers'),
  q('What is an app?', 'A program on a device', [
    'A kind of cable',
    'A kind of battery',
    'A kind of screen',
  ], topic: 'Computers'),
  q('What is the last step of making a program?', 'Testing it', [
    'Deleting it',
    'Hiding it',
    'Painting it',
  ], topic: 'Coding'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> codingBig = [
  q('What is a variable?', 'A named store for a value', [
    'A fixed number',
    'A kind of loop',
    'A kind of error',
  ], topic: 'Coding'),
  q('What is a constant?', 'A value that does not change', [
    'A value that always changes',
    'A kind of loop',
    'A kind of screen',
  ], topic: 'Coding'),
  q('What is a loop with a condition called?', 'A while loop', [
    'A for loop',
    'A function',
    'A variable',
  ], topic: 'Coding'),
  q('What does a for loop do?', 'Repeats a set number of times', [
    'Runs once',
    'Never runs',
    'Runs forever',
  ], topic: 'Coding'),
  q('What is a conditional statement?', 'If and else', [
    'A loop',
    'A variable',
    'A comment',
  ], topic: 'Coding'),
  q('What is a boolean?', 'True or false', [
    'A number',
    'A word',
    'A picture',
  ], topic: 'Coding'),
  q('What is an integer?', 'A whole number', [
    'A decimal number',
    'A word',
    'A colour',
  ], topic: 'Coding'),
  q('What is a string?', 'Text', [
    'A number',
    'A loop',
    'A picture',
  ], topic: 'Coding'),
  q('What does a compiler do?', 'Turns code into machine code', [
    'Draws pictures',
    'Plays music',
    'Cleans the screen',
  ], topic: 'Coding'),
  q('What does algorithm efficiency mean?', 'How fast it runs', [
    'How pretty it looks',
    'How long the code is',
    'How many colours it uses',
  ], topic: 'Coding'),
  q('What is a bug?', 'An error in code', [
    'A kind of insect',
    'A kind of screen',
    'A kind of cable',
  ], topic: 'Debugging'),
  q('What is debugging?', 'Finding and fixing errors', [
    'Writing new code',
    'Deleting the program',
    'Turning off the computer',
  ], topic: 'Debugging'),
  q('What is a function parameter?', 'A value passed into a function', [
    'A kind of loop',
    'A kind of error',
    'A kind of screen',
  ], topic: 'Coding'),
  q('What does a function return?', 'A value', [
    'A colour',
    'A screen',
    'A cable',
  ], topic: 'Coding'),
  q('What is an array?', 'A list of items', [
    'A single number',
    'A kind of screen',
    'A kind of error',
  ], topic: 'Data'),
  q('What is the index of the first item in a list?', '0', [
    '1',
    '2',
    '-1',
  ], topic: 'Data'),
  q('What is a nested loop?', 'A loop inside a loop', [
    'A loop that never runs',
    'A loop with no end',
    'A loop with no start',
  ], topic: 'Coding'),
  q('What does break do inside a loop?', 'Stops the loop', [
    'Restarts the loop',
    'Pauses the screen',
    'Deletes the loop',
  ], topic: 'Coding'),
  q('What is recursion?', 'A function calling itself', [
    'A loop that never ends',
    'A kind of variable',
    'A kind of error',
  ], topic: 'Coding'),
  q('What is binary 101 in decimal?', '5', ['3', '4', '6'], topic: 'Binary'),
  q('What is binary 10 in decimal?', '2', ['1', '3', '4'], topic: 'Binary'),
  q('What is decimal 5 in binary?', '101', [
    '100',
    '110',
    '111',
  ], topic: 'Binary'),
  q('How many bits are in a byte?', '8', ['4', '16', '32'], topic: 'Binary'),
  q('In computing, how many bytes are in a kilobyte?', '1024', [
    '100',
    '1000',
    '2048',
  ], topic: 'Binary'),
  q('Which sorting method swaps neighbouring items?', 'Bubble sort', [
    'Binary search',
    'Linear search',
    'Recursion',
  ], topic: 'Algorithms'),
  q('Which search needs the list to be sorted?', 'Binary search', [
    'Linear search',
    'Bubble sort',
    'Recursion',
  ], topic: 'Algorithms'),
  q('Which structure is last in, first out?', 'A stack', [
    'A queue',
    'An array',
    'A string',
  ], topic: 'Data'),
  q('Which structure is first in, first out?', 'A queue', [
    'A stack',
    'An array',
    'A string',
  ], topic: 'Data'),
  q('What is a database?', 'An organised collection of data', [
    'A kind of screen',
    'A kind of cable',
    'A kind of error',
  ], topic: 'Data'),
  q('What is a server?', 'A computer that provides data', [
    'A kind of cable',
    'A kind of screen',
    'A kind of error',
  ], topic: 'Data'),
  q('What is the internet?', 'A network of computers', [
    'A single computer',
    'A kind of screen',
    'A kind of cable',
  ], topic: 'Data'),
  q('What is a password for?', 'Keeping an account safe', [
    'Making the screen bright',
    'Making the computer faster',
    'Saving battery',
  ], topic: 'Online safety'),
  q('What is personal information?', 'Details about you', [
    'The weather',
    'A colour',
    'A kind of screen',
  ], topic: 'Online safety'),
  q(
    'What should you do if a stranger asks for your address online?',
    'Tell a grown-up',
    ['Send it quickly', 'Post it publicly', 'Ignore it forever'],
    topic: 'Online safety',
  ),
  q('What is a pixel?', 'A tiny dot on a screen', [
    'A kind of cable',
    'A kind of loop',
    'A kind of error',
  ], topic: 'Computers'),
  q('What is a logic error?', 'The code runs but the answer is wrong', [
    'The code will not run at all',
    'A spelling mistake in a comment',
    'A missing cable',
  ], topic: 'Debugging'),
  q('What is a syntax error?', 'A grammar mistake in code', [
    'A wrong answer',
    'A slow program',
    'A missing screen',
  ], topic: 'Debugging'),
  q('What does a sensor do?', 'Collects information', [
    'Draws pictures',
    'Plays music',
    'Stores files',
  ], topic: 'Robots'),
  q('What is artificial intelligence?', 'Machines that learn', [
    'Machines that never work',
    'Machines that only print',
    'Machines that only count',
  ], topic: 'Computers'),
  q('What is an algorithm?', 'A step-by-step method', [
    'A kind of screen',
    'A kind of error',
    'A kind of cable',
  ], topic: 'Coding'),
];
