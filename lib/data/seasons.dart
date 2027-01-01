import 'package:flutter/material.dart';

import 'models.dart';
import 'questions/seasonal.dart';

/// The five seasons a child in India can name, and the little things to do at
/// home in each one.
///
/// The season is worked out from the phone's date, so nothing is downloaded and
/// nothing is scheduled: open the app in July and the monsoon ideas are there.
/// A season's ideas are screen-free, cost nothing, and can be done with a
/// grown-up. The words are written in both languages by hand, like the poems and
/// stories, because a good activity is not a literal translation of another.
enum Season {
  spring,
  summer,
  monsoon,
  autumn,
  winter;

  String get id => name;

  /// The season for a date. The months follow the Indian year: spring after
  /// winter, then the hot months, then the rains, then the cool festival weeks.
  static Season forDate(DateTime date) {
    switch (date.month) {
      case 3:
      case 4:
        return Season.spring;
      case 5:
      case 6:
        return Season.summer;
      case 7:
      case 8:
      case 9:
        return Season.monsoon;
      case 10:
      case 11:
        return Season.autumn;
      default:
        return Season.winter;
    }
  }

  /// Today's season on this phone.
  static Season get now => forDate(DateTime.now());
}

/// One screen-free thing to do at home.
class HomeActivity {
  const HomeActivity({
    required this.id,
    required this.emoji,
    required this.english,
    required this.gujarati,
  });

  /// Stable id, so a tick survives an update that reorders the list.
  final String id;
  final String emoji;
  final String english;
  final String gujarati;

  String text(AppLanguage language) =>
      language == AppLanguage.gujarati ? gujarati : english;
}

/// Everything about one season: its name, a friendly line and its ideas.
class SeasonInfo {
  const SeasonInfo({
    required this.season,
    required this.emoji,
    required this.englishName,
    required this.gujaratiName,
    required this.englishLine,
    required this.gujaratiLine,
    required this.color,
    required this.activities,
  });

  final Season season;
  final String emoji;
  final String englishName;
  final String gujaratiName;
  final String englishLine;
  final String gujaratiLine;

  /// The tile colour used for this season's card.
  final Color color;
  final List<HomeActivity> activities;

  String name(AppLanguage language) =>
      language == AppLanguage.gujarati ? gujaratiName : englishName;

  String line(AppLanguage language) =>
      language == AppLanguage.gujarati ? gujaratiLine : englishLine;

  /// The quiz questions for this season, always seven.
  List<Question> get questions => seasonalQuestions(season);

  /// A bonus-only subject, so a seasonal quiz never changes a subject's score.
  Subject get quizSubject => Subject(
    id: 'seasonal',
    name: englishName,
    emoji: emoji,
    color: color,
    character: BuddyCharacter.milo,
    build: (_) => questions,
    bonusOnly: true,
  );
}

const List<SeasonInfo> allSeasons = [
  SeasonInfo(
    season: Season.spring,
    emoji: '🌱',
    englishName: 'Spring',
    gujaratiName: 'વસંત',
    englishLine: 'New leaves and flowers are waking up.',
    gujaratiLine: 'નવાં પાન અને ફૂલ જાગી રહ્યાં છે.',
    color: Color(0xFF6A8E2F),
    activities: [
      HomeActivity(
        id: 'spring-seed',
        emoji: '🌱',
        english: 'Plant a seed in a cup and put it by the window.',
        gujarati: 'એક કપમાં બીજ વાવો અને બારી પાસે મૂકો.',
      ),
      HomeActivity(
        id: 'spring-birds',
        emoji: '🐦',
        english: 'Listen for birds in the morning and copy their sound.',
        gujarati: 'સવારે પક્ષીઓનો અવાજ સાંભળો અને તેમની જેમ બોલો.',
      ),
      HomeActivity(
        id: 'spring-flowers',
        emoji: '🌸',
        english: 'Count the flowers you can see on your way home.',
        gujarati: 'ઘરે જતાં રસ્તામાં દેખાતાં ફૂલ ગણો.',
      ),
      HomeActivity(
        id: 'spring-three-colours',
        emoji: '🎨',
        english: 'Draw a picture using only three colours.',
        gujarati: 'ફક્ત ત્રણ રંગથી એક ચિત્ર દોરો.',
      ),
      HomeActivity(
        id: 'spring-socks',
        emoji: '🧺',
        english: 'Help fold the washing and match the pairs of socks.',
        gujarati: 'કપડાં ગણવામાં મદદ કરો અને મોજાંની જોડી મેળવો.',
      ),
      HomeActivity(
        id: 'spring-ant',
        emoji: '🐜',
        english: 'Watch an ant for one minute and see where it goes.',
        gujarati: 'એક કીડીને એક મિનિટ જુઓ અને જુઓ તે ક્યાં જાય છે.',
      ),
    ],
  ),
  SeasonInfo(
    season: Season.summer,
    emoji: '☀️',
    englishName: 'Summer',
    gujaratiName: 'ઉનાળો',
    englishLine: 'Long, bright days and a cool drink in the shade.',
    gujaratiLine: 'લાંબા તેજસ્વી દિવસો અને છાંયડામાં ઠંડું પીણું.',
    color: Color(0xFFE8833A),
    activities: [
      HomeActivity(
        id: 'summer-drink',
        emoji: '🥤',
        english: 'Make a cool drink with a grown-up and stir it yourself.',
        gujarati: 'મોટા માણસ સાથે ઠંડું પીણું બનાવો અને જાતે હલાવો.',
      ),
      HomeActivity(
        id: 'summer-shade',
        emoji: '🧢',
        english: 'Wear a cap and find the shadiest tree on your street.',
        gujarati: 'ટોપી પહેરો અને તમારી શેરીનું સૌથી છાંયડાવાળું ઝાડ શોધો.',
      ),
      HomeActivity(
        id: 'summer-water-plant',
        emoji: '💧',
        english: 'Water a plant in the evening and watch the soil drink it.',
        gujarati: 'સાંજે છોડને પાણી પીવડાવો અને માટી પાણી પીતી જુઓ.',
      ),
      HomeActivity(
        id: 'summer-i-spy',
        emoji: '🕶️',
        english: 'Play "I spy" with colours in the room.',
        gujarati: 'ઓરડામાં રંગો સાથે "હું જોઉં છું" રમો.',
      ),
      HomeActivity(
        id: 'summer-story-toy',
        emoji: '📚',
        english: 'Pick a book and tell the story to a toy.',
        gujarati: 'એક પુસ્તક લો અને રમકડાને વાર્તા કહો.',
      ),
      HomeActivity(
        id: 'summer-stars',
        emoji: '🌙',
        english: 'Count the stars you can see before bedtime.',
        gujarati: 'સૂવાના સમય પહેલાં દેખાતા તારા ગણો.',
      ),
    ],
  ),
  SeasonInfo(
    season: Season.monsoon,
    emoji: '🌧️',
    englishName: 'Monsoon',
    gujaratiName: 'ચોમાસું',
    englishLine: 'Rain on the roof and frogs in the evening.',
    gujaratiLine: 'છત પર વરસાદ અને સાંજે દેડકાં.',
    color: Color(0xFF3A7BD5),
    activities: [
      HomeActivity(
        id: 'monsoon-window',
        emoji: '☔',
        english: 'Watch the rain from a dry window and count the drops.',
        gujarati: 'સૂકી બારીમાંથી વરસાદ જુઓ અને ટીપાં ગણો.',
      ),
      HomeActivity(
        id: 'monsoon-frogs',
        emoji: '🐸',
        english: 'Listen for frogs in the evening and copy their call.',
        gujarati: 'સાંજે દેડકાંનો અવાજ સાંભળો અને તેમની જેમ બોલો.',
      ),
      HomeActivity(
        id: 'monsoon-puddle',
        emoji: '🥾',
        english: 'Jump in one puddle with your boots on.',
        gujarati: 'બૂટ પહેરીને એક ખાબોચિયામાં કૂદો.',
      ),
      HomeActivity(
        id: 'monsoon-rainbow',
        emoji: '🎨',
        english: 'Draw a rainbow and name its colours.',
        gujarati: 'મેઘધનુષ દોરો અને તેના રંગોના નામ કહો.',
      ),
      HomeActivity(
        id: 'monsoon-soup',
        emoji: '🍲',
        english: 'Help a grown-up make a warm soup.',
        gujarati: 'મોટા માણસને ગરમ સૂપ બનાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'monsoon-snail',
        emoji: '🐌',
        english: 'Look for a snail on a leaf after the rain.',
        gujarati: 'વરસાદ પછી પાન પર ગોકળગાય શોધો.',
      ),
    ],
  ),
  SeasonInfo(
    season: Season.autumn,
    emoji: '🍂',
    englishName: 'Autumn',
    gujaratiName: 'શરદ',
    englishLine: 'Cool evenings, lamps and festival lights.',
    gujaratiLine: 'ઠંડી સાંજ, દીવા અને તહેવારની લાઇટો.',
    color: Color(0xFF8B5CC7),
    activities: [
      HomeActivity(
        id: 'autumn-diya',
        emoji: '🪔',
        english: 'Help light a diya with a grown-up.',
        gujarati: 'મોટા માણસ સાથે દીવો પ્રગટાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'autumn-leaves',
        emoji: '🍂',
        english: 'Collect three different leaves and sort them by size.',
        gujarati: 'ત્રણ જુદાં પાન ભેગાં કરો અને કદ પ્રમાણે ગોઠવો.',
      ),
      HomeActivity(
        id: 'autumn-clap',
        emoji: '🥁',
        english: 'Clap a rhythm and ask someone to copy it.',
        gujarati: 'એક તાલ તાળી પાડો અને કોઈને તેની નકલ કરવા કહો.',
      ),
      HomeActivity(
        id: 'autumn-card',
        emoji: '🎁',
        english: 'Make a card for someone you love.',
        gujarati: 'તમને ગમતા કોઈને માટે કાર્ડ બનાવો.',
      ),
      HomeActivity(
        id: 'autumn-birds',
        emoji: '🌾',
        english: 'Count the birds sitting on a wire.',
        gujarati: 'તાર પર બેઠેલાં પક્ષીઓ ગણો.',
      ),
      HomeActivity(
        id: 'autumn-lantern-story',
        emoji: '🕯️',
        english: 'Tell a story about a lantern.',
        gujarati: 'એક લાલટેન વિશે વાર્તા કહો.',
      ),
    ],
  ),
  SeasonInfo(
    season: Season.winter,
    emoji: '🧣',
    englishName: 'Winter',
    gujaratiName: 'શિયાળો',
    englishLine: 'Warm clothes, warm drinks and a sunny corner.',
    gujaratiLine: 'ગરમ કપડાં, ગરમ પીણાં અને તડકાવાળો ખૂણો.',
    color: Color(0xFF2A9D8F),
    activities: [
      HomeActivity(
        id: 'winter-scarf',
        emoji: '🧣',
        english: 'Put on a scarf and count how many layers you wear.',
        gujarati: 'સ્કાર્ફ પહેરો અને તમે કેટલા સ્તર પહેર્યાં તે ગણો.',
      ),
      HomeActivity(
        id: 'winter-sun',
        emoji: '☀️',
        english: 'Sit in the sun for five minutes and find the warm spot.',
        gujarati: 'પાંચ મિનિટ તડકામાં બેસો અને ગરમ જગ્યા શોધો.',
      ),
      HomeActivity(
        id: 'winter-stir',
        emoji: '🥣',
        english: 'Help stir the porridge or the soup.',
        gujarati: 'ખીચડી કે સૂપ હલાવવામાં મદદ કરો.',
      ),
      HomeActivity(
        id: 'winter-tracks',
        emoji: '🐾',
        english: 'Look for animal tracks in the mud or sand.',
        gujarati: 'કાદવ કે રેતીમાં પ્રાણીઓના પગલાં શોધો.',
      ),
      HomeActivity(
        id: 'winter-song',
        emoji: '🎶',
        english: 'Sing a song softly and clap the beat.',
        gujarati: 'ધીમેથી ગીત ગાઓ અને તાલ પર તાળી પાડો.',
      ),
      HomeActivity(
        id: 'winter-matching',
        emoji: '🧤',
        english: 'Play a matching game with gloves and hats.',
        gujarati: 'મોજાં અને ટોપી સાથે જોડી મેળવવાની રમત રમો.',
      ),
    ],
  ),
];

/// The ideas for a season, in the order they should be shown.
SeasonInfo seasonInfo(Season season) =>
    allSeasons.firstWhere((info) => info.season == season);
