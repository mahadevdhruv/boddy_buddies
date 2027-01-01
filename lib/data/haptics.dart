import 'package:flutter/services.dart';

import 'progress.dart';

/// Gentle buzzes for right answers and celebrations.
///
/// This uses the phone's own motor through [HapticFeedback], so there is no
/// new package and no permission. Phones without a motor simply do nothing,
/// which is why the Settings tab also has a "try it" button.
class Haptics {
  Haptics._();

  /// A short, warm buzz for a correct answer.
  static Future<void> correct() async {
    if (!Progress.instance.hapticsActive) return;
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // A phone without a motor is not an error.
    }
  }

  /// A tiny click for choosing something.
  static Future<void> tap() async {
    if (!Progress.instance.hapticsActive) return;
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {
      // A phone without a motor is not an error.
    }
  }

  /// Buzzes once even when vibration is switched off, so the "try it" button
  /// in the Settings tab still shows what the switch does.
  static Future<void> sample() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // A phone without a motor is not an error.
    }
  }

  /// A longer celebration for finishing a session or a game.
  static Future<void> success() async {
    if (!Progress.instance.hapticsActive) return;
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {
      // A phone without a motor is not an error.
    }
  }
}
