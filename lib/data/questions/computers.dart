import '../models.dart';
import 'helpers.dart';

/// Computers content, split by level.
///
/// Coding is about writing instructions. This subject is about the machines
/// themselves: what the parts do, how files and networks work, how to stay safe
/// and how to look after a device. Little is parts and careful habits. Middle
/// adds files, the internet and passwords. Big adds networks, data, security and
/// artificial intelligence.

// ---------------------------------------------------------------------------
// LITTLE (ages 3 to 5)
// ---------------------------------------------------------------------------

final List<Question> computersLittle = [
  q('What do we look at on a laptop?', 'The screen', [
    'The charger',
    'The hinge',
    'The sticker',
  ], topic: 'Parts'),
  q('What do we use to click?', 'The mouse', [
    'The speaker',
    'The fan',
    'The cable',
  ], topic: 'Parts'),
  q('What do we put in our ears to hear quietly?', 'Headphones', [
    'A mouse',
    'A printer',
    'A keyboard',
  ], topic: 'Parts'),
  q('Which part makes sound?', 'The speaker', [
    'The screen',
    'The mouse',
    'The cable',
  ], topic: 'Parts'),
  q('Which part prints on paper?', 'The printer', [
    'The screen',
    'The mouse',
    'The speaker',
  ], topic: 'Parts'),
  q('What do we use to take a photo?', 'A camera', [
    'A speaker',
    'A printer',
    'A charger',
  ], topic: 'Parts'),
  qi(
    'Which one is a laptop?',
    ('💻', 'Laptop'),
    [('📺', 'Television'), ('📻', 'Radio'), ('📷', 'Camera')],
    topic: 'Devices',
  ),
  qi(
    'Which one is a phone?',
    ('📱', 'Phone'),
    [('⌚', 'Watch'), ('🖨️', 'Printer'), ('🖥️', 'Desktop')],
    topic: 'Devices',
  ),
  qi(
    'Which one is a mouse?',
    ('🖱️', 'Mouse'),
    [('⌨️', 'Keyboard'), ('🖨️', 'Printer'), ('🔋', 'Battery')],
    topic: 'Parts',
  ),
  q('What do we do to make a device work?', 'Turn it on', [
    'Throw it away',
    'Put it in water',
    'Bury it',
  ], topic: 'Care'),
  q('What do we plug in to charge a tablet?', 'The charger', [
    'The speaker',
    'The mouse',
    'The paper',
  ], topic: 'Care'),
  q(
    'What should we do before touching a device with wet hands?',
    'Dry our hands',
    ['Wash it', 'Shake it', 'Squeeze it'],
    topic: 'Care',
  ),
  q('What do we press to choose something on a screen?', 'Tap it', [
    'Shout at it',
    'Blow on it',
    'Spin it',
  ], topic: 'Using a device'),
  q('What do we call a picture on a screen?', 'An image', [
    'A sound',
    'A smell',
    'A taste',
  ], topic: 'Using a device'),
  q('What do we do when the screen is too bright?', 'Make it dimmer', [
    'Look closer',
    'Cover it with water',
    'Shake the tablet',
  ], topic: 'Care'),
  q('Who should help you with a new game?', 'A grown-up', [
    'A stranger online',
    'A loud advert',
    'Nobody',
  ], topic: 'Safety'),
  q('What should you do if a message feels strange?', 'Tell a grown-up', [
    'Reply at once',
    'Send a photo',
    'Keep it secret',
  ], topic: 'Safety'),
  q(
    'Where should a device be kept when not in use?',
    'Somewhere safe and dry',
    ['In a puddle', 'On the floor', 'In the sand'],
    topic: 'Care',
  ),
  q('What do we do with a device when a grown-up says stop?', 'Put it down', [
    'Hide it',
    'Run away',
    'Shout',
  ], topic: 'Care'),
  q('Which part shows pictures?', 'The screen', [
    'A paper cup',
    'A wooden spoon',
    'A cloth bag',
  ], topic: 'Parts'),
  q('What do we call a machine that does jobs for us?', 'A computer', [
    'A banana',
    'A pillow',
    'A shoe',
  ], topic: 'Devices'),
  q('Which device can we carry in a pocket?', 'A phone', [
    'A television',
    'A desktop computer',
    'A printer',
  ], topic: 'Devices'),
  q('What do we use a remote control for?', 'Changing the channel', [
    'Brushing our teeth',
    'Tying our shoes',
    'Opening a door',
  ], topic: 'Devices'),
  q('What do we call the sound a device makes to warn us?', 'A beep', [
    'A colour',
    'A shape',
    'A smell',
  ], topic: 'Using a device'),
  q('What do we do with a photo we like?', 'Look at it', [
    'Break it',
    'Burn it',
    'Eat it',
  ], topic: 'Using a device'),
  q(
    'What should we always ask before using someone else\'s device?',
    'May I use it?',
    ['Give it to me', 'I am taking it', 'Nobody will know'],
    topic: 'Safety',
  ),
  q('What do we call the small picture that opens an app?', 'An icon', [
    'A page',
    'A cable',
    'A button',
  ], topic: 'Using a device'),
  q('What do we do to make a photo bigger?', 'Zoom in', [
    'Zoom out',
    'Delete it',
    'Shake it',
  ], topic: 'Using a device'),
  q('What do we do to make a photo smaller?', 'Zoom out', [
    'Zoom in',
    'Print it',
    'Sell it',
  ], topic: 'Using a device'),
  q('What is a battery for?', 'Giving power', [
    'Making paper',
    'Making sound only',
    'Making light only',
  ], topic: 'Parts'),
  q('Which one needs charging?', 'A tablet', [
    'A wooden block',
    'A paper book',
    'A metal spoon',
  ], topic: 'Care'),
  q('What do we use to type words?', 'The keys', [
    'The screen edge',
    'The speaker',
    'The camera',
  ], topic: 'Parts'),
  q('What do we call a machine that moves by itself?', 'A robot', [
    'A rock',
    'A tree',
    'A cloud',
  ], topic: 'Robots'),
  q('What should we never do with a device and water?', 'Mix them', [
    'Dry them',
    'Clean them',
    'Store them',
  ], topic: 'Care'),
  q('What do we do when a device is not working?', 'Ask a grown-up', [
    'Hit it hard',
    'Open it up',
    'Leave it in the rain',
  ], topic: 'Care'),
  q('What do we call the flat part we touch?', 'The touch screen', [
    'The charger',
    'The paper tray',
    'The fan',
  ], topic: 'Parts'),
  q('Which is best for a child before bed?', 'Put the device away', [
    'Watch for hours',
    'Play loudly',
    'Turn it up',
  ], topic: 'Care'),
  q('What do we say to a grown-up before going online?', 'May I go online?', [
    'I am going anyway',
    'Do not look',
    'It is a secret',
  ], topic: 'Safety'),
  q('What is a photo of yourself called?', 'A selfie', [
    'A letter',
    'A receipt',
    'A ticket',
  ], topic: 'Using a device'),
  q('What do we do with a device that feels hot?', 'Tell a grown-up', [
    'Cover it with a blanket',
    'Put it in water',
    'Keep playing',
  ], topic: 'Care'),
];

// ---------------------------------------------------------------------------
// MIDDLE (ages 6 to 7)
// ---------------------------------------------------------------------------

final List<Question> computersMiddle = [
  q('What is hardware?', 'The parts you can touch', [
    'The programs inside',
    'The internet',
    'The password',
  ], topic: 'Parts'),
  q('What is software?', 'The programs a device runs', [
    'The screen and keys',
    'The charger',
    'The desk',
  ], topic: 'Software'),
  q('Which of these sends information into a computer?', 'A mouse', [
    'A speaker',
    'A printer',
    'A screen',
  ], topic: 'Parts'),
  q('Which of these shows or plays results?', 'A speaker', [
    'A keyboard',
    'A mouse',
    'A microphone',
  ], topic: 'Parts'),
  q('What does a microphone do?', 'Takes in sound', [
    'Prints on paper',
    'Shows pictures',
    'Stores files',
  ], topic: 'Parts'),
  q('What is a file?', 'A saved piece of work', [
    'A kind of cable',
    'A kind of screen',
    'A kind of battery',
  ], topic: 'Files'),
  q('What is a folder for?', 'Keeping files together', [
    'Cooling the computer',
    'Making sound',
    'Charging the battery',
  ], topic: 'Files'),
  q('Why do we save our work?', 'So we can open it later', [
    'To make it heavier',
    'To make it louder',
    'To hide it forever',
  ], topic: 'Files'),
  q('What is a file name for?', 'Knowing what is inside', [
    'Making it bigger',
    'Making it faster',
    'Making it quieter',
  ], topic: 'Files'),
  q('What is the internet?', 'A network of connected computers', [
    'A kind of printer',
    'A kind of battery',
    'A kind of screen',
  ], topic: 'Internet'),
  q('What is a website?', 'Pages you can open online', [
    'A kind of mouse',
    'A kind of cable',
    'A kind of speaker',
  ], topic: 'Internet'),
  q('What is a password for?', 'Keeping an account safe', [
    'Making the screen bright',
    'Charging the device',
    'Printing faster',
  ], topic: 'Safety'),
  q('Which password is the safest?', 'A long mix of letters and numbers', [
    'Your name',
    '1234',
    'The word password',
  ], topic: 'Safety'),
  q('What should you do with your password?', 'Keep it private', [
    'Share it with friends',
    'Write it on the wall',
    'Post it online',
  ], topic: 'Safety'),
  q('What is an email address used for?', 'Sending messages online', [
    'Cleaning the screen',
    'Charging the device',
    'Making the fan spin',
  ], topic: 'Internet'),
  q('What is a download?', 'Copying something to your device', [
    'Deleting something forever',
    'Printing something twice',
    'Turning the screen off',
  ], topic: 'Internet'),
  q('What is an upload?', 'Sending a file to the internet', [
    'Taking a file off a device',
    'Breaking a file',
    'Printing a file',
  ], topic: 'Internet'),
  q('What does "offline" mean?', 'Not connected to the internet', [
    'Connected very fast',
    'Turned up loud',
    'Fully charged',
  ], topic: 'Internet'),
  q('What does "online" mean?', 'Connected to the internet', [
    'Switched off',
    'Out of battery',
    'Made of paper',
  ], topic: 'Internet'),
  q('What is a search engine for?', 'Finding things online', [
    'Making the fan quieter',
    'Charging the battery',
    'Cleaning the keyboard',
  ], topic: 'Internet'),
  q(
    'What should you do before clicking a link you do not know?',
    'Ask a grown-up',
    ['Click it quickly', 'Share it with everyone', 'Type your password'],
    topic: 'Safety',
  ),
  q('What is spam?', 'Unwanted messages', [
    'A kind of food',
    'A kind of printer',
    'A kind of screen',
  ], topic: 'Safety'),
  q('What is a screenshot?', 'A picture of the screen', [
    'A kind of keyboard',
    'A kind of speaker',
    'A kind of cable',
  ], topic: 'Using a device'),
  q('What does "copy and paste" do?', 'Makes a second copy', [
    'Deletes the file',
    'Charges the device',
    'Turns off the screen',
  ], topic: 'Files'),
  q('What does the undo button do?', 'Takes back the last change', [
    'Makes the text bigger',
    'Turns up the sound',
    'Saves the file twice',
  ], topic: 'Files'),
  q('What does the delete key do?', 'Removes what you typed', [
    'Adds a new page',
    'Saves the file',
    'Prints the page',
  ], topic: 'Files'),
  q('What does the space bar do?', 'Adds a gap between words', [
    'Deletes a word',
    'Saves the file',
    'Turns off the screen',
  ], topic: 'Files'),
  q('What does the shift key do?', 'Makes a capital letter', [
    'Makes the text smaller',
    'Turns off the device',
    'Opens the internet',
  ], topic: 'Files'),
  q('What is a cursor?', 'The marker showing where you are', [
    'A kind of printer',
    'A kind of speaker',
    'A kind of battery',
  ], topic: 'Using a device'),
  q('What is a virus on a computer?', 'A harmful program', [
    'A kind of screen',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Safety'),
  q('How do we avoid computer viruses?', 'Only open trusted files', [
    'Open every attachment',
    'Turn off the screen',
    'Share your password',
  ], topic: 'Safety'),
  q('What is an antivirus program for?', 'Finding harmful software', [
    'Making the screen brighter',
    'Charging the battery',
    'Printing photos',
  ], topic: 'Safety'),
  q('What does a router do?', 'Shares the internet connection', [
    'Prints on paper',
    'Makes the sound louder',
    'Stores your photos',
  ], topic: 'Internet'),
  q('What is Wi-Fi?', 'A wireless internet connection', [
    'A kind of printer',
    'A kind of battery',
    'A kind of screen',
  ], topic: 'Internet'),
  q('What is a tablet?', 'A flat touch-screen computer', [
    'A kind of printer',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Devices'),
  q('What is a laptop?', 'A computer that folds shut', [
    'A computer for a desk only',
    'A kind of printer',
    'A kind of speaker',
  ], topic: 'Devices'),
  q('What is a desktop computer?', 'One that stays on a desk', [
    'One you carry in a pocket',
    'One you wear on your wrist',
    'One that folds like a book',
  ], topic: 'Devices'),
  q('What is a smart watch?', 'A watch that runs apps', [
    'A watch with no hands',
    'A watch made of paper',
    'A watch for cooking',
  ], topic: 'Devices'),
  q('What is a backup?', 'A spare copy of your files', [
    'A kind of printer',
    'A kind of screen',
    'A kind of cable',
  ], topic: 'Files'),
  q('Why is a backup useful?', 'It keeps your work safe', [
    'It makes the screen bigger',
    'It makes the sound louder',
    'It charges the battery',
  ], topic: 'Files'),
];

// ---------------------------------------------------------------------------
// BIG (ages 8 to 9)
// ---------------------------------------------------------------------------

final List<Question> computersBig = [
  q('What is a CPU?', 'The part that runs instructions', [
    'The part that stores files',
    'The part that shows pictures',
    'The part that holds the battery',
  ], topic: 'Inside a computer'),
  q('What is RAM?', 'Short-term working memory', [
    'Long-term storage',
    'A kind of screen',
    'A kind of printer',
  ], topic: 'Inside a computer'),
  q('What is a hard drive for?', 'Storing files for the long term', [
    'Showing pictures on screen',
    'Taking in sound',
    'Cooling the processor',
  ], topic: 'Inside a computer'),
  q('Which one stores the most data?', 'A hard drive', [
    'A keyboard',
    'A mouse',
    'A speaker',
  ], topic: 'Inside a computer'),
  q('What is an operating system?', 'Software that runs the device', [
    'A kind of screen',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Software'),
  q('Which one is an operating system?', 'Android', [
    'A keyboard',
    'A printer',
    'A monitor',
  ], topic: 'Software'),
  q('What does "boot" mean?', 'Starting up the computer', [
    'Shutting it down forever',
    'Deleting all files',
    'Printing a page',
  ], topic: 'Software'),
  q('What is a network?', 'Computers joined together', [
    'A single computer alone',
    'A kind of printer',
    'A kind of battery',
  ], topic: 'Networks'),
  q('What is a server?', 'A computer that serves others', [
    'A kind of screen',
    'A kind of mouse',
    'A kind of cable',
  ], topic: 'Networks'),
  q('What is an IP address?', 'A number that identifies a device', [
    'A kind of password',
    'A kind of file name',
    'A kind of printer',
  ], topic: 'Networks'),
  q('What is a domain name?', 'A website\'s name', [
    'A device\'s battery level',
    'A kind of cable',
    'A file size',
  ], topic: 'Networks'),
  q('What does HTTP do?', 'Carries web pages', [
    'Charges the battery',
    'Prints documents',
    'Stores photos',
  ], topic: 'Networks'),
  q('What is encryption?', 'Scrambling data so others cannot read it', [
    'Making data larger',
    'Deleting data',
    'Printing data',
  ], topic: 'Security'),
  q('What is two-factor authentication?', 'Two proofs before you sign in', [
    'Two passwords written down',
    'Two screens on one desk',
    'Two people sharing a file',
  ], topic: 'Security'),
  q('What is phishing?', 'A trick to steal your details', [
    'A way to catch fish online',
    'A kind of printer',
    'A kind of backup',
  ], topic: 'Security'),
  q('What is malware?', 'Software made to cause harm', [
    'Software that helps you learn',
    'A kind of screen',
    'A kind of cable',
  ], topic: 'Security'),
  q('What is a firewall for?', 'Blocking harmful traffic', [
    'Cooling the processor',
    'Making the sound louder',
    'Charging the battery',
  ], topic: 'Security'),
  q('What is a digital footprint?', 'The trail you leave online', [
    'A mark on the screen',
    'A kind of shoe',
    'A kind of cable',
  ], topic: 'Safety'),
  q('Why does a digital footprint matter?', 'It can last a long time', [
    'It makes the device heavier',
    'It uses more battery',
    'It slows the printer',
  ], topic: 'Safety'),
  q('What is personal data?', 'Information about you', [
    'A kind of printer',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Safety'),
  q('Which is personal data?', 'Your home address', [
    'The weather today',
    'The number of days in a week',
    'The colour of the sky',
  ], topic: 'Safety'),
  q(
    'What should you do before sharing a photo of a friend?',
    'Ask their permission',
    ['Post it quickly', 'Add their address', 'Send it to strangers'],
    topic: 'Safety',
  ),
  q('What is copyright?', 'The right to control your work', [
    'The right to copy anything',
    'A kind of printer',
    'A kind of cable',
  ], topic: 'Safety'),
  q('What does "open source" mean?', 'Code anyone may study and share', [
    'Code that costs the most',
    'Code that is secret',
    'Code that cannot run',
  ], topic: 'Software'),
  q('What is an update?', 'A newer version of software', [
    'A kind of cable',
    'A kind of screen',
    'A kind of battery',
  ], topic: 'Software'),
  q('Why do we install updates?', 'They fix problems and add safety', [
    'They make the screen dirty',
    'They use no power',
    'They delete your files',
  ], topic: 'Software'),
  q('What is cloud storage?', 'Files kept on internet servers', [
    'Files kept in the sky',
    'Files kept on paper',
    'Files kept in a printer',
  ], topic: 'Files'),
  q(
    'What is the advantage of cloud storage?',
    'You can reach files from other devices',
    [
      'It never needs the internet',
      'It cannot be deleted',
      'It makes files smaller',
    ],
    topic: 'Files',
  ),
  q('What is data compression?', 'Making a file smaller', [
    'Making a file louder',
    'Making a file older',
    'Making a file heavier',
  ], topic: 'Files'),
  q('What is a file extension?', 'The letters after the dot in a name', [
    'A kind of cable',
    'A kind of screen',
    'A kind of battery',
  ], topic: 'Files'),
  q('What does an algorithm describe?', 'Steps in order', [
    'A kind of screen',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Software'),
  q('What is artificial intelligence?', 'Machines that learn from data', [
    'A robot made of paper',
    'A kind of printer',
    'A kind of battery',
  ], topic: 'Artificial intelligence'),
  q('What does a machine learning model need to learn?', 'Lots of examples', [
    'Only one example',
    'No examples at all',
    'A new screen',
  ], topic: 'Artificial intelligence'),
  q('What is a chatbot?', 'A program that talks with people', [
    'A kind of printer',
    'A kind of cable',
    'A kind of battery',
  ], topic: 'Artificial intelligence'),
  q(
    'What should you remember about a chatbot\'s answers?',
    'They can be wrong',
    [
      'They are always right',
      'They are always secret',
      'They are always printed',
    ],
    topic: 'Artificial intelligence',
  ),
  q('What is a sensor in a phone?', 'A part that detects something', [
    'A part that prints paper',
    'A part that holds the battery',
    'A part that makes the case',
  ], topic: 'Inside a computer'),
  q('Which sensor tells a phone which way it is turned?', 'The accelerometer', [
    'The speaker',
    'The printer',
    'The charger',
  ], topic: 'Inside a computer'),
  q('What is a graphics card for?', 'Drawing images on screen', [
    'Storing files',
    'Taking in sound',
    'Charging the battery',
  ], topic: 'Inside a computer'),
  q('What is e-waste?', 'Thrown-away electronics', [
    'A kind of email',
    'A kind of printer paper',
    'A kind of cable',
  ], topic: 'Care'),
  q(
    'Why should e-waste be recycled properly?',
    'It can harm people and nature',
    ['It is very tasty', 'It makes good toys', 'It grows in gardens'],
    topic: 'Care',
  ),
];
