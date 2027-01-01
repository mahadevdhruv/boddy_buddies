import 'package:flutter/foundation.dart';

import '../data/models.dart';

/// How one age group sees a lesson.
///
/// A three-year-old and an eight-year-old use the same app, so the lesson
/// screen grows with the child: Little gets fewer, bigger answer cards and no
/// numbers to read, Middle gets the familiar seven-step lesson, and Big gets
/// smaller cards, the question number, the topic name and a short line of
/// working once the answer has been revealed.
///
/// Screens ask for a style instead of testing the level themselves, so the
/// rules live in one place and a new level only needs one new entry here.
@immutable
class LevelStyle {
  const LevelStyle({
    required this.level,
    required this.promptSize,
    required this.visualSize,
    required this.answerSize,
    required this.emojiSize,
    required this.answerCardWidth,
    required this.answerCardWidthWide,
    required this.optionSpacing,
    required this.answerPadding,
    required this.podiumHeight,
    required this.buddySize,
    required this.progressLightHeight,
    required this.radiusBoost,
    required this.maxAnswerCards,
    required this.showProgressText,
    required this.showStreakCelebration,
    required this.showTopicLine,
    required this.showAnswerExplanation,
  });

  final Level level;

  /// The question itself.
  final double promptSize;

  /// The big emoji line under a counting question.
  final double visualSize;

  /// The word or number on an answer card.
  final double answerSize;

  /// The picture on an answer card.
  final double emojiSize;

  /// Answer card width on a phone, and on a tablet (600 px or wider).
  final double answerCardWidth;
  final double answerCardWidthWide;

  /// Gap between answer cards.
  final double optionSpacing;

  /// The room above and below the picture on an answer card.
  final double answerPadding;

  /// The little grassy mound the guide stands on, and the guide's size.
  final double podiumHeight;
  final double buddySize;

  /// Height of the seven progress lights.
  final double progressLightHeight;

  /// Added to the theme's corner roundness: softer for Little, crisper for Big.
  final double radiusBoost;

  /// How many answer cards a child sees at once. The correct answer is always
  /// kept; only extra wrong choices are dropped.
  final int maxAnswerCards;

  /// "Question 3 of 7". Little counts in lights instead of numbers.
  final bool showProgressText;

  /// The streak dance. Little still hears about the bonus star, without the
  /// bouncing emoji.
  final bool showStreakCelebration;

  /// The short topic name above the question, for example "Times tables".
  final bool showTopicLine;

  /// The line of working shown after the answer has been revealed.
  final bool showAnswerExplanation;

  /// The same lesson, tightened so it fits one screen.
  ///
  /// [height] is the room below the app bar and [textScale] the phone's text
  /// size. A lesson is seven questions on one page: the guide, the pictures and
  /// the answer cards shrink together on a short phone, or when a child reads
  /// with large text, instead of the second row of cards hiding under the
  /// feedback bar. A comfortable phone gets the style unchanged.
  LevelStyle fitted({required double height, required double textScale}) {
    // Large text takes more room than the numbers say, so it is counted here.
    final room = height / (textScale < 1 ? 1 : textScale);
    // 640 dp below the bar is a roomy phone. Anything less is tightened by the
    // same proportion, down to a floor that still leaves tappable cards.
    final factor = (room / 640).clamp(0.58, 1.0);
    if (factor >= 0.999) return this;
    return LevelStyle(
      level: level,
      promptSize: (promptSize * factor).clamp(15, promptSize),
      visualSize: (visualSize * factor).clamp(20, visualSize),
      answerSize: (answerSize * factor).clamp(14, answerSize),
      emojiSize: (emojiSize * factor).clamp(22, emojiSize),
      answerCardWidth: answerCardWidth,
      answerCardWidthWide: answerCardWidthWide,
      optionSpacing: (optionSpacing * factor).clamp(6, optionSpacing),
      answerPadding: (answerPadding * factor).clamp(7, answerPadding),
      podiumHeight: (podiumHeight * factor).clamp(44, podiumHeight),
      buddySize: (buddySize * factor).clamp(40, buddySize),
      progressLightHeight: progressLightHeight,
      radiusBoost: radiusBoost,
      maxAnswerCards: maxAnswerCards,
      showProgressText: showProgressText,
      showStreakCelebration: showStreakCelebration,
      showTopicLine: showTopicLine,
      showAnswerExplanation: showAnswerExplanation,
    );
  }

  static LevelStyle of(Level level) => switch (level) {
    Level.little => const LevelStyle(
      level: Level.little,
      promptSize: 24,
      visualSize: 40,
      answerSize: 26,
      emojiSize: 50,
      answerCardWidth: 158,
      answerCardWidthWide: 210,
      optionSpacing: 16,
      answerPadding: 16,
      podiumHeight: 120,
      buddySize: 96,
      progressLightHeight: 12,
      radiusBoost: 6,
      maxAnswerCards: 3,
      showProgressText: false,
      showStreakCelebration: false,
      showTopicLine: false,
      showAnswerExplanation: false,
    ),
    Level.middle => const LevelStyle(
      level: Level.middle,
      promptSize: 22,
      visualSize: 36,
      answerSize: 22,
      emojiSize: 44,
      answerCardWidth: 150,
      answerCardWidthWide: 200,
      optionSpacing: 14,
      answerPadding: 14,
      podiumHeight: 114,
      buddySize: 90,
      progressLightHeight: 9,
      radiusBoost: 0,
      maxAnswerCards: 4,
      showProgressText: true,
      showStreakCelebration: true,
      showTopicLine: false,
      showAnswerExplanation: false,
    ),
    Level.big => const LevelStyle(
      level: Level.big,
      promptSize: 20,
      visualSize: 32,
      answerSize: 20,
      emojiSize: 38,
      answerCardWidth: 140,
      answerCardWidthWide: 185,
      optionSpacing: 12,
      answerPadding: 12,
      podiumHeight: 102,
      buddySize: 78,
      progressLightHeight: 8,
      radiusBoost: -4,
      maxAnswerCards: 4,
      showProgressText: true,
      showStreakCelebration: true,
      showTopicLine: true,
      showAnswerExplanation: true,
    ),
  };
}
