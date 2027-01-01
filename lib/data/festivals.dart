import 'package:flutter/material.dart';

import 'models.dart';
import 'reading_model.dart';
import 'seasons.dart';

/// A festival pack: a short story, a friendly line and a few screen-free things
/// to do at home.
///
/// The pack is picked from today's date, so nothing is downloaded and nothing is
/// scheduled: open the app during Diwali and the Diwali pack is there. Dates are
/// written down for a few years because the lunar festivals move; a year that is
/// not listed simply shows no festival card, which is better than guessing.
///
/// The words are written by hand in English and Gujarati, like the poems and
/// stories. Hindi readers get the English words until a teacher writes Hindi
/// lines. A festival story is not part of the library, so it never changes the
/// "x of 60" count.
class Festival {
  const Festival({
    required this.id,
    required this.emoji,
    required this.englishName,
    required this.gujaratiName,
    required this.englishLine,
    required this.gujaratiLine,
    required this.color,
    required this.dates,
    required this.activities,
    required this.story,
  });

  /// Stable id, used for the saved activity ticks and the story id.
  final String id;
  final String emoji;
  final String englishName;
  final String gujaratiName;
  final String englishLine;
  final String gujaratiLine;

  /// The colour of the festival card.
  final Color color;

  /// The main day of the festival in each supported year.
  final List<DateTime> dates;

  /// Three screen-free things to do at home.
  final List<HomeActivity> activities;

  /// A four-line story read with the library reader.
  final Reading story;

  String name(AppLanguage language) =>
      language == AppLanguage.gujarati ? gujaratiName : englishName;

  String line(AppLanguage language) =>
      language == AppLanguage.gujarati ? gujaratiLine : englishLine;

  /// True when [date] is inside the festival window.
  ///
  /// The window runs three days before the main day and three days after it, so
  /// a child can find the pack while the sweets and lamps are still out.
  bool isNear(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    for (final main in dates) {
      final start = main.subtract(const Duration(days: 3));
      final end = main.add(const Duration(days: 3));
      if (!day.isBefore(start) && !day.isAfter(end)) return true;
    }
    return false;
  }
}

/// The festival whose window contains [date], or null when none is close.
///
/// When two festivals overlap the first one in the list wins, so the list is
/// kept in calendar order.
Festival? activeFestival([DateTime? date]) {
  final day = date ?? DateTime.now();
  for (final festival in allFestivals) {
    if (festival.isNear(day)) return festival;
  }
  return null;
}

/// Looks a festival up by its saved id, or null when it is unknown.
Festival? festivalById(String id) {
  for (final festival in allFestivals) {
    if (festival.id == id) return festival;
  }
  return null;
}

/// Every festival pack, in calendar order.
final List<Festival> allFestivals = [
  Festival(
    id: 'sankranti',
    emoji: '🪁',
    englishName: 'Makar Sankranti',
    gujaratiName: 'મકર સંક્રાંતિ',
    englishLine: 'Kites in the sky and sesame sweets.',
    gujaratiLine: 'આકાશમાં પતંગ અને તલની મીઠાઈ.',
    color: const Color(0xFFE8833A),
    dates: [
      DateTime(2026, 1, 14),
      DateTime(2027, 1, 14),
      DateTime(2028, 1, 14),
    ],
    activities: const [
      HomeActivity(
        id: 'sankranti-kite',
        emoji: '🪁',
        english: 'Fly a kite with a grown-up on a roof or in a field.',
        gujarati: 'મોટા માણસ સાથે છત કે મેદાનમાં પતંગ ઉડાવો.',
      ),
      HomeActivity(
        id: 'sankranti-paper',
        emoji: '📄',
        english: 'Make a paper kite and draw a face on it.',
        gujarati: 'કાગળનો પતંગ બનાવો અને તેના પર ચહેરો દોરો.',
      ),
      HomeActivity(
        id: 'sankranti-count',
        emoji: '🔢',
        english: 'Count the kites you can see in the sky.',
        gujarati: 'આકાશમાં દેખાતા પતંગ ગણો.',
      ),
    ],
    story: _story(
      id: 'festival-sankranti',
      emoji: '🪁',
      titleEn: "Milo's Kite",
      titleGu: 'મિલોનો પતંગ',
      linesEn: [
        'Milo takes a red kite to the roof.',
        'The wind lifts it high.',
        '"Up, up!" barks Milo.',
        'The kite dances with ten others.',
      ],
      linesGu: [
        'મિલો છત પર લાલ પતંગ લઈ જાય છે.',
        'પવન તેને ઊંચે ઉડાડે છે.',
        '"ઉપર, ઉપર!" મિલો ભસે છે.',
        'પતંગ દસ બીજા પતંગ સાથે નાચે છે.',
      ],
      moralEn: 'A windy day is a flying day.',
      moralGu: 'પવનવાળો દિવસ ઉડવાનો દિવસ છે.',
    ),
  ),
  Festival(
    id: 'republicDay',
    emoji: '🇮🇳',
    englishName: 'Republic Day',
    gujaratiName: 'ગણતંત્ર દિવસ',
    englishLine: 'A day to remember our country and its promises.',
    gujaratiLine: 'આપણો દેશ અને તેના વચન યાદ કરવાનો દિવસ.',
    color: const Color(0xFF3A7BD5),
    dates: [
      DateTime(2026, 1, 26),
      DateTime(2027, 1, 26),
      DateTime(2028, 1, 26),
    ],
    activities: const [
      HomeActivity(
        id: 'republic-flag',
        emoji: '🇮🇳',
        english: 'Draw the flag and colour its three stripes.',
        gujarati: 'ધ્વજ દોરો અને તેની ત્રણ પટ્ટીઓ રંગો.',
      ),
      HomeActivity(
        id: 'republic-anthem',
        emoji: '🎵',
        english: 'Stand up and sing the national anthem together.',
        gujarati: 'ઊભા થઈને સાથે રાષ્ટ્રગીત ગાઓ.',
      ),
      HomeActivity(
        id: 'republic-three-things',
        emoji: '💚',
        english: 'Say three things you love about your country.',
        gujarati: 'તમારા દેશ વિશે ગમતી ત્રણ વસ્તુ કહો.',
      ),
    ],
    story: _story(
      id: 'festival-republicDay',
      emoji: '🇮🇳',
      titleEn: 'The Flag Goes Up',
      titleGu: 'ધ્વજ ઊંચો થાય છે',
      linesEn: [
        'The flag goes up on Republic Day.',
        'Pip stands tall and still.',
        'Three colours wave in the wind.',
        '"Our country," says Pip, "is ours to care for."',
      ],
      linesGu: [
        'ગણતંત્ર દિવસે ધ્વજ ઊંચો થાય છે.',
        'પિપ સીધો અને શાંત ઊભો રહે છે.',
        'ત્રણ રંગ પવનમાં લહેરાય છે.',
        '"આપણો દેશ," પિપ કહે છે, "આપણે સૌ તેની સંભાળ રાખીએ."',
      ],
      moralEn: 'A country is looked after by everyone in it.',
      moralGu: 'દેશની સંભાળ તેમાં રહેતા સૌ લોકો રાખે છે.',
    ),
  ),
  Festival(
    id: 'holi',
    emoji: '🎨',
    englishName: 'Holi',
    gujaratiName: 'હોળી',
    englishLine: 'Colours, water and lots of laughter.',
    gujaratiLine: 'રંગ, પાણી અને ઢગલો હાસ્ય.',
    color: const Color(0xFFB14FA8),
    dates: [DateTime(2026, 3, 4), DateTime(2027, 3, 22), DateTime(2028, 3, 11)],
    activities: const [
      HomeActivity(
        id: 'holi-colours',
        emoji: '🌸',
        english: 'Make colours from flower petals with a grown-up.',
        gujarati: 'મોટા માણસ સાથે ફૂલની પાંખડીમાંથી રંગ બનાવો.',
      ),
      HomeActivity(
        id: 'holi-dry-colour',
        emoji: '👕',
        english: 'Wear old clothes and play with dry colour.',
        gujarati: 'જૂનાં કપડાં પહેરો અને સૂકા રંગ સાથે રમો.',
      ),
      HomeActivity(
        id: 'holi-rainbow',
        emoji: '🌈',
        english: 'Draw a rainbow of your friends.',
        gujarati: 'તમારા મિત્રોનો મેઘધનુષ દોરો.',
      ),
    ],
    story: _story(
      id: 'festival-holi',
      emoji: '🎨',
      titleEn: "Bao's Colourful Day",
      titleGu: 'બાઓનો રંગીન દિવસ',
      linesEn: [
        'Bao wears old clothes for Holi.',
        'A friend puts a pink dot on his nose.',
        'Bao puts a yellow dot back.',
        'Everyone laughs in the colours.',
      ],
      linesGu: [
        'બાઓ હોળી માટે જૂનાં કપડાં પહેરે છે.',
        'એક મિત્ર તેના નાક પર ગુલાબી ટપકું લગાવે છે.',
        'બાઓ પાછું પીળું ટપકું લગાવે છે.',
        'બધા રંગોમાં હસે છે.',
      ],
      moralEn: 'Colours are more fun when shared.',
      moralGu: 'રંગ વહેંચવાથી વધુ મજેદાર લાગે છે.',
    ),
  ),
  Festival(
    id: 'eid',
    emoji: '🌙',
    englishName: 'Eid al-Fitr',
    gujaratiName: 'ઈદ',
    englishLine: 'A sweet morning after a month of fasting.',
    gujaratiLine: 'ઉપવાસના મહિના પછી મીઠી સવાર.',
    color: const Color(0xFF2A9D8F),
    dates: [
      DateTime(2026, 3, 20),
      DateTime(2027, 3, 10),
      DateTime(2028, 2, 27),
    ],
    activities: const [
      HomeActivity(
        id: 'eid-greeting',
        emoji: '🤝',
        english: 'Greet someone with "Eid Mubarak".',
        gujarati: 'કોઈને "ઈદ મુબારક" કહો.',
      ),
      HomeActivity(
        id: 'eid-sweet',
        emoji: '🍮',
        english: 'Help a grown-up make a sweet dish.',
        gujarati: 'મોટા માણસને મીઠી વાનગી બનાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'eid-share',
        emoji: '🍽️',
        english: 'Share a plate of sweets with a neighbour.',
        gujarati: 'પાડોશી સાથે મીઠાઈની થાળી વહેંચો.',
      ),
    ],
    story: _story(
      id: 'festival-eid',
      emoji: '🌙',
      titleEn: "Kiki's New Moon",
      titleGu: 'કીકીનો નવો ચંદ્ર',
      linesEn: [
        'Kiki looks for the new moon.',
        'A thin silver line appears in the sky.',
        '"Eid Mubarak!" she calls to her friends.',
        'The table is full of sweets.',
      ],
      linesGu: [
        'કીકી નવો ચંદ્ર શોધે છે.',
        'આકાશમાં ચાંદી જેવી પાતળી રેખા દેખાય છે.',
        '"ઈદ મુબારક!" તે મિત્રોને બોલાવે છે.',
        'મેજ મીઠાઈથી ભરેલું છે.',
      ],
      moralEn: 'A kind word makes a day sweeter.',
      moralGu: 'ભલું બોલવાથી દિવસ વધુ મીઠો થાય છે.',
    ),
  ),
  Festival(
    id: 'independenceDay',
    emoji: '🎈',
    englishName: 'Independence Day',
    gujaratiName: 'સ્વતંત્રતા દિવસ',
    englishLine: 'Flags, songs and a free country.',
    gujaratiLine: 'ધ્વજ, ગીત અને આઝાદ દેશ.',
    color: const Color(0xFF6A8E2F),
    dates: [
      DateTime(2026, 8, 15),
      DateTime(2027, 8, 15),
      DateTime(2028, 8, 15),
    ],
    activities: const [
      HomeActivity(
        id: 'independence-anthem',
        emoji: '🎵',
        english: 'Sing the national anthem with your family.',
        gujarati: 'પરિવાર સાથે રાષ્ટ્રગીત ગાઓ.',
      ),
      HomeActivity(
        id: 'independence-balloon',
        emoji: '🎈',
        english: 'Draw a balloon in saffron, white and green.',
        gujarati: 'કેસરી, સફેદ અને લીલા રંગમાં ફુગ્ગો દોરો.',
      ),
      HomeActivity(
        id: 'independence-fighter',
        emoji: '🕊️',
        english: 'Ask a grown-up about a freedom fighter.',
        gujarati: 'મોટા માણસને સ્વાતંત્ર્ય સેનાની વિશે પૂછો.',
      ),
    ],
    story: _story(
      id: 'festival-independenceDay',
      emoji: '🎈',
      titleEn: "Pip's Tricolour",
      titleGu: 'પિપનો ત્રિરંગો',
      linesEn: [
        'Pip paints a balloon in three colours.',
        'Saffron, white and green.',
        'He ties it to the gate.',
        '"Happy Independence Day!" he says.',
      ],
      linesGu: [
        'પિપ ત્રણ રંગમાં એક ફુગ્ગો રંગે છે.',
        'કેસરી, સફેદ અને લીલો.',
        'તે તેને દરવાજે બાંધે છે.',
        '"સ્વતંત્રતા દિવસની શુભેચ્છા!" તે કહે છે.',
      ],
      moralEn: 'Freedom is a gift we take care of.',
      moralGu: 'સ્વતંત્રતા એ ભેટ છે, જેની આપણે સંભાળ રાખીએ.',
    ),
  ),
  Festival(
    id: 'ganeshChaturthi',
    emoji: '🐘',
    englishName: 'Ganesh Chaturthi',
    gujaratiName: 'ગણેશ ચતુર્થી',
    englishLine: 'A kind elephant god and sweet modaks.',
    gujaratiLine: 'દયાળુ હાથી ભગવાન અને મીઠા મોદક.',
    color: const Color(0xFFD9772F),
    dates: [DateTime(2026, 9, 14), DateTime(2027, 9, 4), DateTime(2028, 8, 24)],
    activities: const [
      HomeActivity(
        id: 'ganesh-eyes',
        emoji: '👀',
        english: "Draw Ganesha's kind eyes.",
        gujarati: 'ગણેશજીની દયાળુ આંખો દોરો.',
      ),
      HomeActivity(
        id: 'ganesh-modak',
        emoji: '🍥',
        english: 'Help make modaks with a grown-up.',
        gujarati: 'મોટા માણસ સાથે મોદક બનાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'ganesh-dhol',
        emoji: '🥁',
        english: 'Listen to a dhol and clap the beat.',
        gujarati: 'ઢોલ સાંભળો અને તાલ પર તાળી પાડો.',
      ),
    ],
    story: _story(
      id: 'festival-ganeshChaturthi',
      emoji: '🐘',
      titleEn: 'Coco and the Little Modak',
      titleGu: 'કોકો અને નાનો મોદક',
      linesEn: [
        'Coco sees a plate of modaks.',
        'One small modak rolls away.',
        'Coco carries it back.',
        '"The last one is for sharing," says Coco.',
      ],
      linesGu: [
        'કોકો મોદકની થાળી જુએ છે.',
        'એક નાનો મોદક દડીને દૂર જાય છે.',
        'કોકો તેને પાછો લાવે છે.',
        '"છેલ્લો મોદક વહેંચવા માટે," કોકો કહે છે.',
      ],
      moralEn: 'Sweets taste best when shared.',
      moralGu: 'મીઠાઈ વહેંચવાથી સૌથી સારી લાગે છે.',
    ),
  ),
  Festival(
    id: 'navratri',
    emoji: '💃',
    englishName: 'Navratri',
    gujaratiName: 'નવરાત્રી',
    englishLine: 'Nine nights of dance and colour.',
    gujaratiLine: 'નાચ અને રંગની નવ રાત.',
    color: const Color(0xFF8B5CC7),
    dates: [
      DateTime(2026, 10, 11),
      DateTime(2027, 9, 30),
      DateTime(2028, 10, 19),
    ],
    activities: const [
      HomeActivity(
        id: 'navratri-step',
        emoji: '💃',
        english: 'Learn one garba step.',
        gujarati: 'એક ગરબાનું પગલું શીખો.',
      ),
      HomeActivity(
        id: 'navratri-nine',
        emoji: '🖐️',
        english: 'Count the nine nights on your fingers.',
        gujarati: 'આંગળીઓ પર નવ રાત ગણો.',
      ),
      HomeActivity(
        id: 'navratri-dandiya',
        emoji: '🥢',
        english: 'Draw a pair of dandiya sticks.',
        gujarati: 'દાંડિયાની જોડી દોરો.',
      ),
    ],
    story: _story(
      id: 'festival-navratri',
      emoji: '💃',
      titleEn: "Nila's Nine Nights",
      titleGu: 'નીલાની નવ રાત',
      linesEn: [
        'Nila hears a dhol on the first night.',
        'She learns one garba step.',
        'By the ninth night she spins and claps.',
        '"Nine nights, one big smile," says Nila.',
      ],
      linesGu: [
        'પહેલી રાતે નીલા ઢોલ સાંભળે છે.',
        'તે એક ગરબાનું પગલું શીખે છે.',
        'નવમી રાત સુધીમાં તે ફરે છે અને તાળી પાડે છે.',
        '"નવ રાત, એક મોટું સ્મિત," નીલા કહે છે.',
      ],
      moralEn: 'Practice turns a step into a dance.',
      moralGu: 'અભ્યાસ પગલાને નાચમાં બદલી નાખે છે.',
    ),
  ),
  Festival(
    id: 'diwali',
    emoji: '🪔',
    englishName: 'Diwali',
    gujaratiName: 'દિવાળી',
    englishLine: 'Lamps, sweets and a bright home.',
    gujaratiLine: 'દીવા, મીઠાઈ અને ઉજાસ ઘર.',
    color: const Color(0xFFC98A2E),
    dates: [
      DateTime(2026, 11, 8),
      DateTime(2027, 10, 29),
      DateTime(2028, 10, 17),
    ],
    activities: const [
      HomeActivity(
        id: 'diwali-diya',
        emoji: '🪔',
        english: 'Help light a diya with a grown-up.',
        gujarati: 'મોટા માણસ સાથે દીવો પ્રગટાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'diwali-rangoli',
        emoji: '🌺',
        english: 'Make a rangoli with petals or chalk.',
        gujarati: 'પાંખડી કે ચોકથી રંગોળી બનાવો.',
      ),
      HomeActivity(
        id: 'diwali-sweets',
        emoji: '🍬',
        english: 'Share sweets with a neighbour.',
        gujarati: 'પાડોશી સાથે મીઠાઈ વહેંચો.',
      ),
    ],
    story: _story(
      id: 'festival-diwali',
      emoji: '🪔',
      titleEn: "Lulu's Little Lamp",
      titleGu: 'લુલુનો નાનો દીવો',
      linesEn: [
        'Lulu lights one small diya.',
        'Its light reaches the whole room.',
        'She lights one more, then one more.',
        '"One lamp can start many," says Lulu.',
      ],
      linesGu: [
        'લુલુ એક નાનો દીવો પ્રગટાવે છે.',
        'તેનું અજવાળું આખા ઓરડામાં પહોંચે છે.',
        'તે બીજો, પછી બીજો દીવો પ્રગટાવે છે.',
        '"એક દીવો ઘણા દીવા શરૂ કરી શકે," લુલુ કહે છે.',
      ],
      moralEn: 'One small light can brighten a whole home.',
      moralGu: 'એક નાનું અજવાળું આખું ઘર ઉજાસ કરી શકે.',
    ),
  ),
  Festival(
    id: 'childrensDay',
    emoji: '🧒',
    englishName: "Children's Day",
    gujaratiName: 'બાળદિવસ',
    englishLine: 'A day for you and every child.',
    gujaratiLine: 'તમારા અને દરેક બાળક માટેનો દિવસ.',
    color: const Color(0xFF3FA7D6),
    dates: [
      DateTime(2026, 11, 14),
      DateTime(2027, 11, 14),
      DateTime(2028, 11, 14),
    ],
    activities: const [
      HomeActivity(
        id: 'childrens-game',
        emoji: '🎲',
        english: 'Pick your favourite game and play it.',
        gujarati: 'તમારી મનગમતી રમત પસંદ કરો અને રમો.',
      ),
      HomeActivity(
        id: 'childrens-draw',
        emoji: '🖍️',
        english: 'Draw yourself with a big smile.',
        gujarati: 'મોટા સ્મિત સાથે તમારું ચિત્ર દોરો.',
      ),
      HomeActivity(
        id: 'childrens-teach',
        emoji: '🧑‍🏫',
        english: 'Teach a friend something you know.',
        gujarati: 'તમે જાણો છો તે વસ્તુ કોઈ મિત્રને શીખવો.',
      ),
    ],
    story: _story(
      id: 'festival-childrensDay',
      emoji: '🧒',
      titleEn: "Milo's Best Day",
      titleGu: 'મિલોનો શ્રેષ્ઠ દિવસ',
      linesEn: [
        'Milo plays his favourite game.',
        'He draws a big happy sun.',
        'He teaches Bao to hop.',
        '"Every day is children\'s day," says Milo.',
      ],
      linesGu: [
        'મિલો તેની મનગમતી રમત રમે છે.',
        'તે એક મોટો ખુશ સૂરજ દોરે છે.',
        'તે બાઓને કૂદવાનું શીખવે છે.',
        '"દરેક દિવસ બાળકોનો દિવસ છે," મિલો કહે છે.',
      ],
      moralEn: 'Playing and teaching make a good day.',
      moralGu: 'રમવાથી અને શીખવવાથી દિવસ સારો બને છે.',
    ),
  ),
  Festival(
    id: 'christmas',
    emoji: '🎄',
    englishName: 'Christmas',
    gujaratiName: 'નાતાલ',
    englishLine: 'Stars, songs and a kind heart.',
    gujaratiLine: 'તારા, ગીત અને દયાળુ હૃદય.',
    color: const Color(0xFFC0392B),
    dates: [
      DateTime(2026, 12, 25),
      DateTime(2027, 12, 25),
      DateTime(2028, 12, 25),
    ],
    activities: const [
      HomeActivity(
        id: 'christmas-star',
        emoji: '⭐',
        english: 'Make a paper star and hang it up.',
        gujarati: 'કાગળનો તારો બનાવો અને લટકાવો.',
      ),
      HomeActivity(
        id: 'christmas-carol',
        emoji: '🎶',
        english: 'Sing a carol with your family.',
        gujarati: 'પરિવાર સાથે કેરોલ ગાઓ.',
      ),
      HomeActivity(
        id: 'christmas-gift',
        emoji: '🎁',
        english: 'Give someone a small gift you made.',
        gujarati: 'તમે બનાવેલી નાની ભેટ કોઈને આપો.',
      ),
    ],
    story: _story(
      id: 'festival-christmas',
      emoji: '🎄',
      titleEn: "Fern's Paper Star",
      titleGu: 'ફર્નનો કાગળનો તારો',
      linesEn: [
        'Fern folds a paper star.',
        'She hangs it on the window.',
        'Its light shines on the snow.',
        '"A star for everyone," she says.',
      ],
      linesGu: [
        'ફર્ન કાગળમાંથી તારો બનાવે છે.',
        'તે તેને બારી પર લટકાવે છે.',
        'તેનું અજવાળું બરફ પર ચમકે છે.',
        '"બધા માટે એક તારો," તે કહે છે.',
      ],
      moralEn: 'A small gift can make someone smile.',
      moralGu: 'નાની ભેટ કોઈના ચહેરા પર સ્મિત લાવી શકે.',
    ),
  ),
];

/// Builds one festival story, so the list above stays easy to read.
Reading _story({
  required String id,
  required String emoji,
  required String titleEn,
  required String titleGu,
  required List<String> linesEn,
  required List<String> linesGu,
  required String moralEn,
  required String moralGu,
}) {
  return Reading(
    id: id,
    kind: ReadingKind.story,
    // A festival story is for every age, so the reader shows the festival label
    // instead of an age pill.
    level: Level.little,
    emoji: emoji,
    titleEn: titleEn,
    titleGu: titleGu,
    linesEn: linesEn,
    linesGu: linesGu,
    moralEn: moralEn,
    moralGu: moralGu,
  );
}
