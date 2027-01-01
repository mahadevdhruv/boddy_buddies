import 'package:flutter/material.dart';

/// The three difficulty levels, easiest first.
/// Little is for ages 3 to 5, Middle for 6 to 7 and Big for 8 to 9.
///
/// The order of the values is the order the buttons appear on the home screen.
enum Level {
  little(label: 'Little', ages: '3 to 5', emoji: '🐣'),
  middle(label: 'Middle', ages: '6 to 7', emoji: '🦊'),
  big(label: 'Big', ages: '8 to 9', emoji: '🦉');

  const Level({required this.label, required this.ages, required this.emoji});

  final String label;
  final String ages;
  final String emoji;

  /// True for the hardest level, used by games to pick their top speed.
  bool get isHardest => this == Level.big;

  /// The next level up, or null when this is already the hardest one.
  Level? get next {
    final index = Level.values.indexOf(this);
    return index + 1 < Level.values.length ? Level.values[index + 1] : null;
  }

  /// Reads a saved level name, falling back to Little for old or unknown
  /// values so an update never leaves a child without a level.
  static Level fromName(String? name) {
    for (final level in Level.values) {
      if (level.name == name) return level;
    }
    return Level.little;
  }
}

/// The languages the app can speak and show.
/// English is the default; Gujarati and Hindi are the extra languages.
enum AppLanguage { english, gujarati, hindi }

extension AppLanguageInfo on AppLanguage {
  String get code => switch (this) {
    AppLanguage.english => 'en',
    AppLanguage.gujarati => 'gu',
    AppLanguage.hindi => 'hi',
  };

  /// Locale used for text-to-speech.
  String get ttsLocale => switch (this) {
    AppLanguage.english => 'en-US',
    AppLanguage.gujarati => 'gu-IN',
    AppLanguage.hindi => 'hi-IN',
  };

  String get label => switch (this) {
    AppLanguage.english => 'English',
    AppLanguage.gujarati => 'ગુજરાતી',
    AppLanguage.hindi => 'हिन्दी',
  };
}

/// The three looks a grown-up can pick for the whole app.
///
/// A theme only changes colours, depth and corner roundness. Every theme keeps
/// the same storybook layout, the same words and the same voice, so a child can
/// switch looks without the app feeling new. The palettes themselves live in
/// `lib/theme/app_theme.dart`.
enum AppTheme {
  meadow,
  night,
  sunset;

  /// The name saved on the phone, so adding a theme later never breaks old
  /// saved settings.
  String get id => name;

  /// Reads a saved theme, falling back to Meadow for old or unknown values.
  static AppTheme fromId(String? id) {
    for (final theme in AppTheme.values) {
      if (theme.id == id) return theme;
    }
    return AppTheme.meadow;
  }
}

/// The friendly guides in the app.
/// Milo the puppy is the main guide. Lulu leads Maths, Bao English, Pip
/// Science, Rosie Coding, Tiko Reasoning, Ollie General Knowledge,
/// Kiki Music, Zuri Geography, Fern Environment, Nila Culture, Coco History
/// and Pixel Computers.
enum BuddyCharacter {
  milo,
  lulu,
  bao,
  pip,
  rosie,
  tiko,
  ollie,
  kiki,
  zuri,
  fern,
  nila,
  coco,
  pixel,
}

extension BuddyCharacterInfo on BuddyCharacter {
  String get name => switch (this) {
    BuddyCharacter.milo => 'Milo',
    BuddyCharacter.lulu => 'Lulu',
    BuddyCharacter.bao => 'Bao',
    BuddyCharacter.pip => 'Pip',
    BuddyCharacter.rosie => 'Rosie',
    BuddyCharacter.tiko => 'Tiko',
    BuddyCharacter.ollie => 'Ollie',
    BuddyCharacter.kiki => 'Kiki',
    BuddyCharacter.zuri => 'Zuri',
    BuddyCharacter.fern => 'Fern',
    BuddyCharacter.nila => 'Nila',
    BuddyCharacter.coco => 'Coco',
    BuddyCharacter.pixel => 'Pixel',
  };

  String get animal => switch (this) {
    BuddyCharacter.milo => 'puppy',
    BuddyCharacter.lulu => 'bunny',
    BuddyCharacter.bao => 'panda',
    BuddyCharacter.pip => 'penguin',
    BuddyCharacter.rosie => 'robot',
    BuddyCharacter.tiko => 'turtle',
    BuddyCharacter.ollie => 'owl',
    BuddyCharacter.kiki => 'monkey',
    BuddyCharacter.zuri => 'zebra',
    BuddyCharacter.fern => 'deer',
    BuddyCharacter.nila => 'peacock',
    BuddyCharacter.coco => 'camel',
    BuddyCharacter.pixel => 'cat',
  };

  /// How high the voice sounds. Every friend keeps the same voice everywhere,
  /// so children can recognise who is talking with their eyes closed.
  ///
  /// The range is deliberately narrow. Pushing the phone's voice far from its
  /// own pitch is what made the old voices sound squeaky and computerised; the
  /// friends are told apart by their own voice ([voiceSlot]) and speed instead.
  double get voicePitch => switch (this) {
    BuddyCharacter.milo => 1.05,
    BuddyCharacter.lulu => 1.15,
    BuddyCharacter.bao => 0.95,
    BuddyCharacter.pip => 1.12,
    BuddyCharacter.rosie => 1.0,
    BuddyCharacter.tiko => 0.9,
    BuddyCharacter.ollie => 0.92,
    BuddyCharacter.kiki => 1.15,
    BuddyCharacter.zuri => 1.02,
    BuddyCharacter.fern => 1.08,
    BuddyCharacter.nila => 1.13,
    BuddyCharacter.coco => 0.88,
    BuddyCharacter.pixel => 1.14,
  };

  /// Which of the phone's offline voices this friend prefers when the phone
  /// has more than one for the language. 0 is the first (usually the clearest)
  /// voice, 1 the next, and so on.
  ///
  /// A phone with a single voice simply ignores this: every friend then keeps
  /// their own gentle pitch and speed, exactly as before.
  int get voiceSlot => switch (this) {
    BuddyCharacter.milo => 0,
    BuddyCharacter.lulu => 1,
    BuddyCharacter.bao => 2,
    BuddyCharacter.pip => 3,
    BuddyCharacter.rosie => 0,
    BuddyCharacter.tiko => 1,
    BuddyCharacter.ollie => 2,
    BuddyCharacter.kiki => 3,
    BuddyCharacter.zuri => 0,
    BuddyCharacter.fern => 1,
    BuddyCharacter.nila => 2,
    BuddyCharacter.coco => 3,
    BuddyCharacter.pixel => 0,
  };

  /// How fast the voice talks. Tiko thinks slowly, Kiki is always excited.
  double get voiceRate => switch (this) {
    BuddyCharacter.milo => 0.42,
    BuddyCharacter.lulu => 0.45,
    BuddyCharacter.bao => 0.38,
    BuddyCharacter.pip => 0.44,
    BuddyCharacter.rosie => 0.4,
    BuddyCharacter.tiko => 0.34,
    BuddyCharacter.ollie => 0.36,
    BuddyCharacter.kiki => 0.46,
    BuddyCharacter.zuri => 0.42,
    BuddyCharacter.fern => 0.4,
    BuddyCharacter.nila => 0.43,
    BuddyCharacter.coco => 0.35,
    BuddyCharacter.pixel => 0.46,
  };
}

/// Outfits Milo can wear. They are earned with stars, never bought, so
/// collecting is its own reward.
enum MiloOutfit { none, cap, scarf, crown, glasses, bowTie, partyHat }

extension MiloOutfitInfo on MiloOutfit {
  /// Stars needed across the whole app before Milo can wear this.
  int get requiredStars => switch (this) {
    MiloOutfit.none => 0,
    MiloOutfit.cap => 15,
    MiloOutfit.scarf => 35,
    MiloOutfit.crown => 60,
    MiloOutfit.glasses => 80,
    MiloOutfit.bowTie => 110,
    MiloOutfit.partyHat => 150,
  };

  String get id => name;
}

/// One answer button. [emoji] is optional and shown large above the label.
class Option {
  const Option(this.label, {this.emoji});

  final String label;
  final String? emoji;
}

/// One question. Either pick from [options] (answer = index of correct option),
/// or tap the body outline (set [bodyTarget] to the correct region id).
class Question {
  const Question({
    required this.prompt,
    required this.answer,
    this.options = const [],
    this.visual,
    this.bodyTarget,
    this.topic,
    this.explanation,
    this.hint,
    this.englishOnly = false,
    this.picturesOnly = false,
  });

  final String prompt;
  final List<Option> options;
  final int answer;
  final String? visual; // extra big emoji line, e.g. counting pictures
  final String? bodyTarget; // non-null means "tap the body outline"

  /// Short label used by the grown-ups dashboard to group missed questions,
  /// for example "Adding numbers". When null the prompt is used instead.
  final String? topic;

  /// One short line that shows the working, for example "3 + 4 = 7".
  ///
  /// Only the Big level shows it, and only after the answer has been revealed,
  /// so it never gives the answer away. It is optional: most questions teach by
  /// asking again instead. Keep it free of words where possible (a sum speaks
  /// every language), otherwise add it to the translation table.
  final String? explanation;

  /// A hand-written nudge shown after a first gentle miss.
  ///
  /// Most questions do not need one: `lib/data/hints.dart` builds a hint from
  /// the answer itself (its first letter, or a nearby number). Write one here
  /// only when the automatic hint would be confusing. Keep it a clue, never the
  /// answer. It is translated through the same table as the question.
  final String? hint;

  /// True for the English subject, where the words themselves are what the
  /// child is learning: letters, sounds, spelling, rhyming and punctuation.
  /// Those questions stay in English in every language, because a translated
  /// spelling word would no longer be a spelling question.
  final bool englishOnly;

  /// True when the answer cards show only the picture, not the word.
  ///
  /// Used by Picture Play, so a child who cannot read yet can answer by
  /// looking. The word stays on [Option.label] for TalkBack, the answer index
  /// and the grown-ups dashboard; it is simply not drawn on the card. A hint
  /// for one of these questions never names a letter.
  final bool picturesOnly;

  bool get isBody => bodyTarget != null;

  /// What the dashboard calls this question.
  String get topicLabel => topic ?? prompt;

  /// The same question, marked to stay in English.
  Question get keepEnglish => englishOnly
      ? this
      : Question(
          prompt: prompt,
          options: options,
          answer: answer,
          visual: visual,
          bodyTarget: bodyTarget,
          topic: topic,
          explanation: explanation,
          hint: hint,
          englishOnly: true,
          picturesOnly: picturesOnly,
        );
}

/// A school subject shown on the home screen.
/// [build] returns the questions for one session at the chosen [Level]
/// (Maths is random, so every session there is different).
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.character,
    required this.build,
    this.bonusOnly = false,
    this.starSubjectId,
    this.paperWorksheets = true,
  });

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final BuddyCharacter character;
  final List<Question> Function(Level level) build;

  /// True for the mixed Challenge round: its stars are saved as bonus stars,
  /// so they never change any one subject's score.
  final bool bonusOnly;

  /// The subject whose score this one adds to. Null means "its own id".
  ///
  /// Times tables is a part of Maths: it is a separate list of questions, but
  /// its stars, misses and play time are saved under `maths`, so a child sees
  /// one Maths score and the dashboard keeps one row per school subject.
  final String? starSubjectId;

  /// True when the grown-ups area can print a paper worksheet for this
  /// subject.
  ///
  /// Picture Play answers are pictures, and the PDF font cannot draw emoji, so
  /// that subject has no printable sheet. Every other subject keeps one.
  final bool paperWorksheets;

  /// The id used for stars, misses, play time and the subject's colour.
  String get scoreId => starSubjectId ?? id;
}
