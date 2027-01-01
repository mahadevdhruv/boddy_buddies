import 'package:audioplayers/audioplayers.dart';

import 'progress.dart';

/// Three short, warm sounds made for the app and stored in `assets/sounds`.
///
/// They are tiny WAV files, so they play instantly and work fully offline.
/// Every call is best effort: a phone that cannot play sound still gets the
/// whole app, and tests run without the audio plugin.
///
/// A grown-up can turn sound effects off in the Settings tab. The check lives
/// here, so every existing call site respects the switch with no extra code.
class Sounds {
  Sounds._();

  static final Sounds instance = Sounds._();

  final AudioPlayer _player = AudioPlayer();

  Future<void> _play(String asset) async {
    if (!Progress.instance.soundsActive) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(asset), volume: 0.6);
    } catch (_) {
      // No audio plugin (for example in a test) is not an error.
    }
  }

  /// A rising three-note chime for correct answers and celebrations.
  Future<void> cheer() => _play('sounds/cheer.wav');

  /// Two soft falling notes for a gentle retry. Never harsh.
  Future<void> oops() => _play('sounds/oops.wav');

  /// A short blip for taps, stickers and caught fruit.
  Future<void> pop() => _play('sounds/pop.wav');

  /// Plays one sound even when sound effects are switched off, so the "try
  /// it" button in the Settings tab still demonstrates what the switch does.
  Future<void> sample() async {
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/pop.wav'), volume: 0.6);
    } catch (_) {
      // No audio plugin (for example in a test) is not an error.
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {
      // Nothing to stop.
    }
  }
}
