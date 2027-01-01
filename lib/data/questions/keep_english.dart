/// The answers that are symbols, not words, and must stay in English whatever
/// the app language.
///
/// A letter, the two letters that make one sound, or the name of a music note
/// is not translated — it *is* the answer. The translation files are machine
/// made, so a short English token once became an ordinary word: "Do" turned
/// into "કરો" (the verb "do it") and "करना" (to do), "ch" into "चौधरी" (a
/// surname), "th" into "વાં" and "मी", and "I" into "मैं" (the pronoun). A
/// child was asked to pick a music note and shown the word "KARO".
///
/// These tokens are protected in `contentTextFor` instead of being trusted to
/// the lookup table, and `test/keep_english_test.dart` keeps the two in step.
///
/// Only whole answers belong here. Ordinary short words such as "Hen", "Even"
/// or "Maps" are translated properly; they are not symbols.
final Set<String> keepInEnglish = {
  // Single letters, capital and small, so "which letter comes after A?" keeps
  // showing letters instead of words.
  for (var code = 0x41; code <= 0x5A; code++) String.fromCharCode(code),
  for (var code = 0x61; code <= 0x7A; code++) String.fromCharCode(code),

  // Two letters that make one sound, used by the phonics questions.
  'ch',
  'sh',
  'th',
  'wh',

  // The names of the music notes.
  'Do',
  'Re',
  'Mi',
  'Fa',
  'So',
  'La',
  'Ti',
};

/// True when [english] must be left exactly as written.
bool isKeptInEnglish(String english) => keepInEnglish.contains(english);
