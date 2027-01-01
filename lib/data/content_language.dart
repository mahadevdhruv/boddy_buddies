import 'models.dart';
import 'progress.dart';
import 'questions/keep_english.dart';
import 'questions/translations_gu.dart';
import 'questions/translations_hi.dart';

/// Question and answer text in the chosen language.
///
/// Interface text (buttons, titles, feedback) lives in `strings.dart`. This file
/// is only for the learning content: question prompts, answer labels and the
/// short topic names used by the grown-ups dashboard.
///
/// The English text is the key. A language file maps each English string to its
/// translation, so a question never has to be rewritten when a new language is
/// added. Anything missing from the map simply stays in English instead of
/// showing a blank.
String contentText(String english) =>
    contentTextFor(Progress.instance.language, english);

String contentTextFor(AppLanguage language, String english) {
  if (language == AppLanguage.english) return english;

  // A letter, a pair of letters that make one sound, or a music note name is
  // the answer itself. Translating it turns "Do" into the verb "do it" and
  // "ch" into a surname, so these stay exactly as written.
  if (isKeptInEnglish(english)) return english;

  // Times tables write their topic as "Table of 7". The number cannot live in
  // the lookup table, so it is built here for the grown-ups dashboard.
  final tableTopic = RegExp(r'^Table of (\d+)$').firstMatch(english);
  if (tableTopic != null) {
    final n = tableTopic.group(1)!;
    return switch (language) {
      AppLanguage.gujarati => '$n નો પાડો',
      AppLanguage.hindi => '$n का पहाड़ा',
      AppLanguage.english => english,
    };
  }

  final table = switch (language) {
    AppLanguage.gujarati => guContent,
    AppLanguage.hindi => hiContent,
    AppLanguage.english => const <String, String>{},
  };
  return table[english] ?? english;
}

/// A question's prompt and answers in the chosen language.
extension LocalizedQuestion on Question {
  /// The prompt in the chosen language.
  ///
  /// The English subject keeps its own words, because those questions are
  /// about English letters, sounds, spelling and rhymes, and a translated
  /// spelling word would no longer be a spelling question.
  String get promptText => englishOnly ? prompt : contentText(prompt);

  /// One answer label in the chosen language.
  String optionText(Option option) =>
      englishOnly ? option.label : contentText(option.label);

  /// The short topic name shown to the Big level and used by the dashboard.
  String get topicText => englishOnly ? topicLabel : contentText(topicLabel);

  /// The working line shown after a reveal, when the question has one.
  String? get explanationText {
    final line = explanation;
    if (line == null || line.isEmpty) return null;
    return englishOnly ? line : contentText(line);
  }
}

/// Maths makes some questions with a number inside the sentence. Those cannot
/// live in a lookup table, so their three versions are written here.
String _generated(String english, String gujarati, String hindi) =>
    switch (Progress.instance.language) {
      AppLanguage.english => english,
      AppLanguage.gujarati => gujarati,
      AppLanguage.hindi => hindi,
    };

String mathsAfter(int n) => _generated(
  'What number comes after $n?',
  '$n પછી કઈ સંખ્યા આવે છે?',
  '$n के बाद कौन-सी संख्या आती है?',
);

String mathsBefore(int n) => _generated(
  'What number comes before $n?',
  '$n પહેલાં કઈ સંખ્યા આવે છે?',
  '$n से पहले कौन-सी संख्या आती है?',
);

String mathsNext(String sequence) => _generated(
  'What comes next? $sequence',
  'આગળ શું આવે? $sequence',
  'आगे क्या आएगा? $sequence',
);

String mathsDouble(int n) => _generated(
  'What is double $n?',
  '$n નું બમણું કેટલું?',
  '$n का दुगना कितना है?',
);

String mathsHalf(int n) => _generated(
  'What is half of $n?',
  '$n નો અડધો ભાગ કેટલો?',
  '$n का आधा कितना है?',
);

String mathsRoundTen(int n) => _generated(
  'What is $n rounded to the nearest ten?',
  '$n ને નજીકના દસ સુધી ગોળ કરો તો કેટલું?',
  '$n को नज़दीकी दहाई तक गोल करने पर कितना होगा?',
);

/// One line of a times table, spoken and shown: "2 times 3 equals 6".
///
/// The words, not the "×" sign, are used so the phone's voice reads the line
/// naturally in every language.
String tableLine(int table, int step) => _generated(
  '$table times $step equals ${table * step}',
  '$table ગુણ્યા $step બરાબર ${table * step}',
  '$table गुणा $step बराबर ${table * step}',
);

/// A times-table quiz prompt: "What is 2 times 3?"
String tableQuizPrompt(int table, int step) => _generated(
  'What is $table times $step?',
  '$table ગુણ્યા $step કેટલા થાય?',
  '$table गुणा $step कितना होता है?',
);

/// The dashboard's short topic name for one table.
String tableTopic(int table) => 'Table of $table';
