import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'models.dart';
import 'progress.dart';
import 'speech.dart';
import 'strings.dart';

/// The short lines a grown-up can record in their own voice.
///
/// The ids are stable because they are saved as `voice_clip_<id>` in
/// shared_preferences. Adding a line here is all that is needed: the Settings
/// tab builds its rows from [all].
abstract final class VoiceClipId {
  static const String greeting = 'greeting';
  static const String correct = 'correct';
  static const String tryAgain = 'try_again';
  static const String wellDone = 'well_done';

  static const List<String> all = [greeting, correct, tryAgain, wellDone];
}

/// One saved recording: the language it was spoken in and its file name.
class VoiceClipValue {
  const VoiceClipValue({required this.language, required this.file});

  final String language;
  final String file;
}

/// Reads, saves, plays and deletes the grown-up's voice recordings.
///
/// Recordings are an optional layer on top of the phone's text-to-speech. A
/// missing file, a recording made in another language, or a phone that cannot
/// play it all fall back to TTS, so the app is never silent and the written
/// words never leave the screen.
class VoiceClips {
  VoiceClips._();

  static final VoiceClips instance = VoiceClips._();

  /// Created on first use, so a phone that never plays a recording never opens
  /// an audio session. It also keeps unit tests free of the audio plugin.
  AudioPlayer? _player;

  AudioPlayer get _audio => _player ??= AudioPlayer();

  /// The value saved for one clip: `"<language>|<file name>"`.
  static String encode(String language, String file) => '$language|$file';

  /// Reads a saved value, or null when it is missing or malformed.
  static VoiceClipValue? decode(String? raw) {
    if (raw == null) return null;
    final split = raw.indexOf('|');
    if (split <= 0 || split >= raw.length - 1) return null;
    return VoiceClipValue(
      language: raw.substring(0, split),
      file: raw.substring(split + 1),
    );
  }

  /// The file a clip with this id is stored as. The extension matches the
  /// recorder's AAC encoder.
  static String fileName(String id) => '$id.m4a';

  /// The folder that holds every recording, created on first use.
  Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    final dir = Directory(
      '${documents.path}${Platform.pathSeparator}voice_clips',
    );
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// The full path of a recording file.
  Future<String> filePath(String file) async {
    final dir = await _folder();
    return '${dir.path}${Platform.pathSeparator}$file';
  }

  /// Where a new recording is written before it replaces the old one, so a
  /// failed take never destroys a good recording.
  Future<String> tempPath(String id) async {
    final dir = await _folder();
    return '${dir.path}${Platform.pathSeparator}$id.new.m4a';
  }

  /// Moves a finished take into place and remembers it, replacing any older
  /// recording for the same line.
  ///
  /// Returns true when the new recording is saved. A false result leaves the
  /// old recording (if any) untouched, so the child still hears a voice.
  Future<bool> commit(String id, String tempPath) async {
    final old = decode(Progress.instance.voiceClip(id));
    final dest = File(await filePath(fileName(id)));
    try {
      if (await dest.exists()) await dest.delete();
      await File(tempPath).rename(dest.path);
    } catch (_) {
      try {
        await File(tempPath).copy(dest.path);
        await File(tempPath).delete();
      } catch (_) {
        return false;
      }
    }
    // A restored backup can point at a file with another name. Remove it so a
    // deleted clip never leaves an orphan behind.
    if (old != null && old.file != fileName(id)) {
      try {
        final previous = File(await filePath(old.file));
        if (await previous.exists()) await previous.delete();
      } catch (_) {
        // The saved value is what matters; a stray file is harmless.
      }
    }
    await save(id, fileName(id));
    return true;
  }

  /// The file that can be played for this clip right now, or null.
  ///
  /// A recording is only used when it was made in the language the app is
  /// showing and its file still exists. That keeps a restore onto a new phone,
  /// or a later language change, from playing the wrong words.
  Future<String?> usableFile(String id) async {
    final saved = decode(Progress.instance.voiceClip(id));
    if (saved == null || saved.language != S.language.code) return null;
    try {
      final file = File(await filePath(saved.file));
      if (await file.exists()) return saved.file;
    } catch (_) {
      // A missing folder or an unreadable file must never stop the app.
    }
    return null;
  }

  /// True when a usable recording exists for this clip.
  Future<bool> isRecorded(String id) async => (await usableFile(id)) != null;

  /// Plays the recording. Returns false when there is nothing to play.
  Future<bool> play(String id) async {
    final file = await usableFile(id);
    if (file == null) return false;
    try {
      await Speech.instance.stop();
      final player = _audio;
      await player.stop();
      await player.play(DeviceFileSource(await filePath(file)));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Plays the recording and waits for it to finish, so two spoken lines can
  /// follow one another without talking over each other.
  ///
  /// A six-second guard means a phone that never reports "finished" can never
  /// hold the screen hostage.
  Future<bool> playAndWait(String id) async {
    if (!await play(id)) return false;
    try {
      await _audio.onPlayerComplete.first.timeout(const Duration(seconds: 6));
    } catch (_) {
      // The guard fired or the player was stopped. Either way, carry on.
    }
    return true;
  }

  /// Plays the grown-up's recording for [id], or speaks [fallback] with the
  /// phone's voice when there is none. Returns true when the recording played.
  Future<bool> say(
    String id, {
    required String fallback,
    BuddyCharacter? as,
  }) async {
    if (await play(id)) return true;
    if (as == null) {
      await Speech.instance.speak(fallback);
    } else {
      await Speech.instance.speakAs(as, fallback);
    }
    return false;
  }

  /// Saves a freshly recorded file for this clip, replacing any older one.
  Future<void> save(String id, String file) async {
    await Progress.instance.setVoiceClip(id, encode(S.language.code, file));
  }

  /// Removes the recording and its file, so the phone's voice takes over.
  Future<void> delete(String id) async {
    final saved = decode(Progress.instance.voiceClip(id));
    await Progress.instance.setVoiceClip(id, null);
    if (saved == null) return;
    try {
      final file = File(await filePath(saved.file));
      if (await file.exists()) await file.delete();
    } catch (_) {
      // The saved value is already gone, which is what matters.
    }
  }

  /// Stops a playing recording.
  Future<void> stop() async {
    final player = _player;
    if (player == null) return;
    try {
      await player.stop();
    } catch (_) {
      // Nothing playing is not an error.
    }
  }
}

/// A thin wrapper around the `record` package.
///
/// The wrapper keeps the plugin out of the Settings widget, so the dialog only
/// deals with "did it start" and "what file came back".
class VoiceClipRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  /// Asks for the microphone the first time and starts recording.
  ///
  /// Returns false when the grown-up has not allowed the microphone.
  Future<bool> start(String path) async {
    if (!await _recorder.hasPermission()) return false;
    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc, numChannels: 1),
      path: path,
    );
    return true;
  }

  /// Stops and returns the finished file, or null when nothing was recorded.
  Future<String?> stop() => _recorder.stop();

  /// Throws away a recording that is being abandoned.
  Future<void> cancel() => _recorder.cancel();

  Future<void> dispose() => _recorder.dispose();
}
