import 'models.dart';
import 'reading_model.dart';

/// A short story episode that belongs to one island on Milo's World.
///
/// Every island already opens a subject session. Its episode is a second, gentler
/// door: five lines read aloud by the friend who leads that island, with the
/// same line-by-line reader as the library. The words are written by hand in
/// English and Gujarati, like the poems and stories, because a good story is not
/// a literal translation of another.
///
/// An episode is not part of the library, so it never changes the "x of 60"
/// count. Its id is saved in the same list of finished readings, which means a
/// child who reads it again keeps the tick.
class IslandEpisode {
  const IslandEpisode({required this.islandId, required this.reading});

  /// The id of the island in `stickers.dart`.
  final String islandId;
  final Reading reading;
}

/// The episode for one island, or null when that island has none yet.
IslandEpisode? episodeForIsland(String islandId) {
  for (final episode in allIslandEpisodes) {
    if (episode.islandId == islandId) return episode;
  }
  return null;
}

/// The id saved on the phone for an island's episode.
String islandEpisodeId(String islandId) => 'island-$islandId';

/// One episode per island, in the same order as the map.
final List<IslandEpisode> allIslandEpisodes = [
  _episode(
    islandId: 'mathsMeadow',
    emoji: '🌼',
    titleEn: 'Lulu Counts the Flowers',
    titleGu: 'લુલુ ફૂલ ગણે છે',
    linesEn: [
      'Lulu hops into Maths Meadow.',
      '"One, two, three flowers," she says.',
      'A butterfly lands on number four.',
      '"Four flowers and one butterfly," says Lulu.',
      'Five little things to count. What fun!',
    ],
    linesGu: [
      'લુલુ ગણિતના મેદાનમાં કૂદી પડે છે.',
      '"એક, બે, ત્રણ ફૂલ," તે કહે છે.',
      'એક પતંગિયું ચોથા ફૂલ પર બેસે છે.',
      '"ચાર ફૂલ અને એક પતંગિયું," લુલુ કહે છે.',
      'ગણવા માટે પાંચ નાની વસ્તુઓ. કેવી મજા!',
    ],
    moralEn: 'Counting is everywhere.',
    moralGu: 'ગણતરી બધે જ છે.',
  ),
  _episode(
    islandId: 'storyBay',
    emoji: '📚',
    titleEn: "Bao's Lost Page",
    titleGu: 'બાઓનું ખોવાયેલું પાનું',
    linesEn: [
      'Bao opens a big book at Story Bay.',
      'The wind takes one page away.',
      'Pip finds it near the waves.',
      'Bao reads the page and laughs.',
      'The story is whole again.',
    ],
    linesGu: [
      'બાઓ વાર્તાની ખાડીમાં એક મોટું પુસ્તક ખોલે છે.',
      'પવન એક પાનું ઉડાડી લે છે.',
      'પિપ તેને મોજાં પાસે શોધી કાઢે છે.',
      'બાઓ પાનું વાંચે છે અને હસી પડે છે.',
      'વાર્તા ફરી પૂરી થઈ ગઈ.',
    ],
    moralEn: 'Friends help a story end well.',
    moralGu: 'મિત્રો વાર્તાનો અંત સારો કરવામાં મદદ કરે છે.',
  ),
  _episode(
    islandId: 'weatherPeak',
    emoji: '🌦️',
    titleEn: 'Pip and the Rain Cloud',
    titleGu: 'પિપ અને વરસાદનું વાદળ',
    linesEn: [
      'Pip climbs Weather Peak with a little bag.',
      'A grey cloud follows him.',
      'Drip, drip, drop comes the rain.',
      'Pip opens his bag: one small umbrella.',
      'The cloud smiles and moves on.',
    ],
    linesGu: [
      'પિપ નાની થેલી લઈને હવામાનના શિખર પર ચઢે છે.',
      'એક ભૂખરું વાદળ તેની પાછળ આવે છે.',
      'ટપ ટપ ટપ વરસાદ પડે છે.',
      'પિપ થેલી ખોલે છે: એક નાની છત્રી.',
      'વાદળ હસીને આગળ વધી જાય છે.',
    ],
    moralEn: 'Be ready and the rain is fun.',
    moralGu: 'તૈયાર રહો તો વરસાદ પણ મજેદાર લાગે.',
  ),
  _episode(
    islandId: 'puzzleCove',
    emoji: '🧩',
    titleEn: "Tiko's Shell Puzzle",
    titleGu: 'ટીકોનો શંખ કોયડો',
    linesEn: [
      'Tiko finds three shells at Puzzle Cove.',
      'One is round, one is long, one is spiky.',
      'He puts them in a row.',
      '"Round, long, spiky," says Tiko.',
      'The next shell is round again. He knows the pattern!',
    ],
    linesGu: [
      'ટીકો કોયડાની ખાડીમાં ત્રણ શંખ શોધે છે.',
      'એક ગોળ, એક લાંબો, એક કાંટાળો.',
      'તે તેમને એક લાઇનમાં ગોઠવે છે.',
      '"ગોળ, લાંબો, કાંટાળો," ટીકો કહે છે.',
      'આગળનો શંખ ફરી ગોળ છે. તે પેટર્ન જાણી ગયો!',
    ],
    moralEn: 'A pattern helps you guess what comes next.',
    moralGu: 'પેટર્ન આગળ શું આવશે તે જાણવામાં મદદ કરે છે.',
  ),
  _episode(
    islandId: 'knowledgeGrove',
    emoji: '🦉',
    titleEn: "Ollie's Night Question",
    titleGu: 'ઓલીનો રાતનો પ્રશ્ન',
    linesEn: [
      'Ollie sits in Knowledge Grove at night.',
      'A small voice asks, "Why is the moon bright?"',
      'Ollie says, "It borrows light from the sun."',
      '"And why do stars twinkle?" the voice asks.',
      '"Because air moves," says Ollie. "Now you know two things."',
    ],
    linesGu: [
      'ઓલી રાત્રે જ્ઞાનવાટિકામાં બેસે છે.',
      'એક નાનો અવાજ પૂછે છે, "ચંદ્ર કેમ ચમકે છે?"',
      'ઓલી કહે છે, "તે સૂર્યનું અજવાળું ઉધાર લે છે."',
      '"તો તારા કેમ ટમટમે છે?" અવાજ પૂછે છે.',
      '"કારણ કે હવા ફરે છે," ઓલી કહે છે. "હવે તમે બે વાત જાણો છો."',
    ],
    moralEn: 'A good question is the start of learning.',
    moralGu: 'સારો પ્રશ્ન શીખવાની શરૂઆત છે.',
  ),
  _episode(
    islandId: 'robotRidge',
    emoji: '⚙️',
    titleEn: "Rosie's First Loop",
    titleGu: 'રોઝીનો પહેલો લૂપ',
    linesEn: [
      'Rosie climbs Robot Ridge with a box of bolts.',
      'She puts one bolt in each of three holes.',
      'Then she does it again.',
      '"One, two, three. One, two, three."',
      'Rosie has learned a loop!',
    ],
    linesGu: [
      'રોઝી બોલ્ટની પેટી લઈને રોબોટની ટેકરી પર ચઢે છે.',
      'તે ત્રણ છિદ્રોમાં એક એક બોલ્ટ નાખે છે.',
      'પછી તે ફરી એ જ કરે છે.',
      '"એક, બે, ત્રણ. એક, બે, ત્રણ."',
      'રોઝીએ લૂપ શીખી લીધો!',
    ],
    moralEn: 'Doing a step again and again is a loop.',
    moralGu: 'એક જ પગલું વારંવાર કરવું તે લૂપ છે.',
  ),
  _episode(
    islandId: 'musicShore',
    emoji: '🎶',
    titleEn: "Kiki's Drum",
    titleGu: 'કીકીનો ઢોલ',
    linesEn: [
      'Kiki finds a drum at Music Shore.',
      'Boom, boom, tap! She plays a beat.',
      'Fern claps the same beat back.',
      'Bao adds a clap in the middle.',
      'Now the whole shore is singing.',
    ],
    linesGu: [
      'કીકીને સંગીતના કિનારે એક ઢોલ મળે છે.',
      'બૂમ, બૂમ, ટપ! તે એક તાલ વગાડે છે.',
      'ફર્ન એ જ તાલ તાળી પાડીને પાછો વગાડે છે.',
      'બાઓ વચ્ચે એક તાળી ઉમેરે છે.',
      'હવે આખો કિનારો ગાય છે.',
    ],
    moralEn: 'A beat is more fun when friends join in.',
    moralGu: 'મિત્રો જોડાય તો તાલ વધુ મજેદાર લાગે.',
  ),
  _episode(
    islandId: 'explorerIsle',
    emoji: '🧭',
    titleEn: "Zuri's Compass",
    titleGu: 'ઝુરીનું હોકાયંત્ર',
    linesEn: [
      'Zuri sails to Explorer Isle with a compass.',
      'The needle points north.',
      'She walks north and finds a tall tree.',
      'Under the tree is a box of maps.',
      '"North first," says Zuri, "then the fun begins."',
    ],
    linesGu: [
      'ઝુરી હોકાયંત્ર લઈને શોધકના ટાપુ પર જાય છે.',
      'કાંટો ઉત્તર દિશા દેખાડે છે.',
      'તે ઉત્તર તરફ ચાલે છે અને એક ઊંચું ઝાડ શોધે છે.',
      'ઝાડ નીચે નકશાની પેટી છે.',
      '"પહેલાં ઉત્તર," ઝુરી કહે છે, "પછી મજા શરૂ."',
    ],
    moralEn: 'A compass shows the way, not the adventure.',
    moralGu: 'હોકાયંત્ર રસ્તો દેખાડે છે, સાહસ નહીં.',
  ),
  _episode(
    islandId: 'greenGrove',
    emoji: '🌳',
    titleEn: "Fern's Sapling",
    titleGu: 'ફર્નનું રોપું',
    linesEn: [
      'Fern plants a tiny sapling in Green Grove.',
      'She waters it every morning.',
      'One day a leaf opens.',
      'Another day a bird sits on it.',
      '"Grow big," says Fern, "I will wait."',
    ],
    linesGu: [
      'ફર્ન હરિયાળી વાટિકામાં એક નાનું રોપું વાવે છે.',
      'તે રોજ સવારે તેને પાણી પીવડાવે છે.',
      'એક દિવસ એક પાન ખૂલે છે.',
      'બીજા દિવસે એક પક્ષી તેના પર બેસે છે.',
      '"મોટું થા," ફર્ન કહે છે, "હું રાહ જોઈશ."',
    ],
    moralEn: 'Small things grow with care and time.',
    moralGu: 'નાની વસ્તુઓ સંભાળ અને સમયથી મોટી થાય છે.',
  ),
  _episode(
    islandId: 'spaceStation',
    emoji: '🚀',
    titleEn: "Pip's Star Count",
    titleGu: 'પિપ તારા ગણે છે',
    linesEn: [
      'Pip floats in the Space Station.',
      'He counts stars through the window.',
      '"Ten stars, twenty stars, so many stars!"',
      'He draws each one in his notebook.',
      'Then he sleeps among the stars.',
    ],
    linesGu: [
      'પિપ અવકાશ સ્ટેશનમાં તરે છે.',
      'તે બારીમાંથી તારા ગણે છે.',
      '"દસ તારા, વીસ તારા, કેટલા બધા તારા!"',
      'તે દરેકને તેની નોંધપોથીમાં દોરે છે.',
      'પછી તે તારાઓ વચ્ચે સૂઈ જાય છે.',
    ],
    moralEn: 'The sky is full of numbers.',
    moralGu: 'આકાશ આંકડાઓથી ભરેલું છે.',
  ),
  _episode(
    islandId: 'celebrationCove',
    emoji: '🎭',
    titleEn: "Nila's Festival Drum",
    titleGu: 'નીલાનો તહેવારનો ઢોલ',
    linesEn: [
      'Nila hears a drum at Celebration Cove.',
      'People are dancing in bright clothes.',
      'She learns one step: tap, turn, clap.',
      'Soon everyone copies her.',
      '"Every festival has a dance," says Nila.',
    ],
    linesGu: [
      'નીલા ઉત્સવની ખાડીમાં ઢોલ સાંભળે છે.',
      'લોકો રંગીન કપડાંમાં નાચે છે.',
      'તે એક પગલું શીખે છે: ટપ, ફરો, તાળી.',
      'થોડી વારમાં બધા તેની નકલ કરે છે.',
      '"દરેક તહેવારમાં એક નાચ હોય છે," નીલા કહે છે.',
    ],
    moralEn: 'Dancing together makes a festival bigger.',
    moralGu: 'સાથે નાચવાથી તહેવાર વધુ મોટો લાગે છે.',
  ),
  _episode(
    islandId: 'treasureIsle',
    emoji: '💎',
    titleEn: "Zuri's Map",
    titleGu: 'ઝુરીનો નકશો',
    linesEn: [
      'Zuri finds an old map on Treasure Isle.',
      'It shows a path past three rocks.',
      'She walks ten steps and turns left.',
      'A shiny shell sits in the sand.',
      '"The treasure is the trip," says Zuri.',
    ],
    linesGu: [
      'ઝુરીને ખજાનાના ટાપુ પર જૂનો નકશો મળે છે.',
      'તેમાં ત્રણ ખડક પછીનો રસ્તો દેખાય છે.',
      'તે દસ ડગલાં ચાલે છે અને ડાબે વળે છે.',
      'રેતીમાં એક ચમકતો શંખ પડ્યો છે.',
      '"ખજાનો તો આ મુસાફરી છે," ઝુરી કહે છે.',
    ],
    moralEn: 'The best treasure is the journey.',
    moralGu: 'સૌથી સારો ખજાનો મુસાફરી જ છે.',
  ),
  _episode(
    islandId: 'timeCliffs',
    emoji: '🏺',
    titleEn: "Coco's Old Pot",
    titleGu: 'કોકોનું જૂનું વાસણ',
    linesEn: [
      'Coco finds an old pot at Time Cliffs.',
      'A tiny mark is on its side.',
      '"Someone made this long ago," says Coco.',
      'He fills it with water for a plant.',
      'The old pot has a new job.',
    ],
    linesGu: [
      'કોકોને સમયની ટેકરીઓ પર એક જૂનું માટીનું વાસણ મળે છે.',
      'તેની બાજુ પર એક નાની નિશાની છે.',
      '"આ કોઈએ ઘણા સમય પહેલાં બનાવ્યું હતું," કોકો કહે છે.',
      'તેમાં છોડ માટે પાણી ભરે છે.',
      'જૂના વાસણને નવું કામ મળી ગયું.',
    ],
    moralEn: 'Old things can still be useful.',
    moralGu: 'જૂની વસ્તુ પણ કામની હોઈ શકે.',
  ),
  _episode(
    islandId: 'circuitCity',
    emoji: '💻',
    titleEn: "Pixel's Power Button",
    titleGu: 'પિક્સેલનું પાવર બટન',
    linesEn: [
      'Pixel visits Circuit City.',
      'Every machine has a button.',
      'One button starts the lights.',
      'Another button starts the music.',
      '"A button tells the machine what to do," says Pixel.',
    ],
    linesGu: [
      'પિક્સેલ સર્કિટ શહેરમાં જાય છે.',
      'દરેક મશીનમાં એક બટન હોય છે.',
      'એક બટન લાઇટ ચાલુ કરે છે.',
      'બીજું બટન સંગીત ચાલુ કરે છે.',
      '"બટન મશીનને કહે છે કે શું કરવું," પિક્સેલ કહે છે.',
    ],
    moralEn: 'A tap can start something big.',
    moralGu: 'એક ટેપ મોટી વસ્તુ શરૂ કરી શકે.',
  ),
];

/// Builds one episode's reading, so the list above stays easy to read.
IslandEpisode _episode({
  required String islandId,
  required String emoji,
  required String titleEn,
  required String titleGu,
  required List<String> linesEn,
  required List<String> linesGu,
  required String moralEn,
  required String moralGu,
}) {
  return IslandEpisode(
    islandId: islandId,
    reading: Reading(
      id: islandEpisodeId(islandId),
      kind: ReadingKind.story,
      // The reader shows the child's own level, so this is only a fallback for
      // the story quiz, which island episodes do not have.
      level: Level.little,
      emoji: emoji,
      titleEn: titleEn,
      titleGu: titleGu,
      linesEn: linesEn,
      linesGu: linesGu,
      moralEn: moralEn,
      moralGu: moralGu,
    ),
  );
}
