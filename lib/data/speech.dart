import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'models.dart';
import 'progress.dart';
import 'strings.dart';

/// One voice installed on the phone.
///
/// Only offline voices are ever listed, so choosing one can never start a
/// download or need the internet. [quality] and [latency] are the phone's own
/// labels, used to put the clearest, quickest voice first.
class TtsVoice {
  const TtsVoice({
    required this.name,
    required this.locale,
    this.quality = 'normal',
    this.latency = 'normal',
  });

  final String name;
  final String locale;
  final String quality;
  final String latency;

  /// A grown-up-readable detail line for the picker.
  String get detail {
    final speed = latency == 'normal'
        ? ''
        : ' · ${latency[0].toUpperCase()}${latency.substring(1)} latency';
    return '$quality quality$speed';
  }
}

/// One shared text-to-speech voice for the whole app, so the language picked
/// in the grown-ups area is used everywhere.
///
/// Every friend has their own pitch and speed ([BuddyCharacterInfo.voicePitch]
/// and [BuddyCharacterInfo.voiceRate]), so children can tell who is talking
/// even with their eyes closed.
///
/// The voice follows the words being spoken. Gujarati text uses the phone's
/// Gujarati voice, English text uses the English voice, and numbers or emoji
/// use the chosen interface language. If the phone does not have that voice,
/// the app falls back to English instead of going silent.
class Speech {
  Speech._();

  static final Speech instance = Speech._();

  final FlutterTts _tts = FlutterTts();
  String? _voiceLocale;
  double? _pitch;
  double? _rate;

  /// The phone's offline voices for each locale, read once because asking the
  /// platform is slow on some phones.
  final Map<String, List<TtsVoice>> _voiceCache = {};

  /// The locale and voice name last given to the phone, so the same voice is
  /// not set again before every sentence.
  String? _appliedVoiceKey;

  /// The friend whose voice is playing right now, or null when nobody is
  /// talking. The full-body art listens to this to move the right mouth.
  ///
  /// Text-to-speech gives no phoneme data, so the mouth cannot match each
  /// syllable. It opens and closes while the words are heard, which reads as
  /// talking without pretending to be a true lip-sync.
  ///
  /// The value is cleared when the last friend leaves the screen, so a voice
  /// that never reports its end cannot leave a mouth moving on the next screen.
  final ValueNotifier<BuddyCharacter?> speakingAs = _SpeakingNotifier();

  /// The friend that was asked to speak, kept apart from [speakingAs] so a
  /// late "finished" from an older line cannot silence the new one.
  BuddyCharacter? _speaker;

  /// A safety net for a phone that never reports the end of a sentence. It is
  /// armed only once the phone says speech has really started, so a voice that
  /// never starts also never leaves a timer behind.
  Timer? _speakGuard;

  /// How long the current sentence should take at most, used by [_speakGuard].
  int _speakGuardMillis = 0;

  /// Gujarati, Devanagari and Latin letters, used to pick the right voice for
  /// a piece of content.
  static final RegExp _gujarati = RegExp(r'[\u0A80-\u0AFF]');
  static final RegExp _devanagari = RegExp(r'[\u0900-\u097F]');
  static final RegExp _latin = RegExp(r'[A-Za-z]');

  /// Voices this phone turned out not to have, so they are not asked for again.
  final Set<String> _missingVoices = <String>{};

  /// The line being spoken right now, or null when nothing is being read.
  Completer<void>? _currentLine;

  /// True once the phone says the current line has really started. A stop or
  /// cancel for the *previous* line can arrive late, so a line is only counted
  /// as finished after it has started; otherwise it would be cut short.
  bool _lineArmed = false;

  /// Bumped whenever line reading is cancelled, so a loop that is still
  /// waiting on a stopped line knows to give up instead of reading on.
  int _lineRun = 0;

  Future<void> configure() async {
    // The reader speaks one line at a time and highlights it as it goes, so it
    // needs to know when a line starts and ends. These handlers only do
    // something while [speakLines] is running.
    _tts.setStartHandler(_armLine);
    _tts.setCompletionHandler(() {
      _finishLine();
      _stopSpeaking();
    });
    _tts.setCancelHandler(() {
      _finishLine();
      _stopSpeaking();
    });
    _tts.setErrorHandler((_) {
      _finishLine(force: true);
      _stopSpeaking();
    });
    await _applyLanguage();
    await _applyVoice(BuddyCharacter.milo);
  }

  /// Marks [buddy] as the one talking. The mouth is closed again when the
  /// phone reports the end, or by [_speakGuard] if it never does.
  void _startSpeaking(BuddyCharacter buddy, String text) {
    _speaker = buddy;
    if (speakingAs.value != buddy) speakingAs.value = buddy;
    _speakGuard?.cancel();
    _speakGuard = null;
    _speakGuardMillis = (text.length * 90 + 700).clamp(900, 15000);
  }

  /// Starts the safety timer once the phone says the sentence has begun.
  ///
  /// The engine always reports the start before the end, so this is the right
  /// moment to start counting; a test or a silent phone that never starts
  /// leaves no timer behind.
  void _armSpeakingGuard() {
    final buddy = _speaker;
    if (buddy == null || _speakGuard != null) return;
    _speakGuard = Timer(Duration(milliseconds: _speakGuardMillis), () {
      if (_speaker == buddy) _stopSpeaking();
    });
  }

  void _stopSpeaking() {
    _speakGuard?.cancel();
    _speakGuard = null;
    _speaker = null;
    if (speakingAs.value != null) speakingAs.value = null;
  }

  void _armLine() {
    if (_currentLine != null) _lineArmed = true;
    _armSpeakingGuard();
  }

  /// Releases the line that is waiting, unless it has not started yet and this
  /// is only a late callback from an older line ([force] overrides that).
  void _finishLine({bool force = false}) {
    if (!_lineArmed && !force) return;
    _lineArmed = false;
    final waiting = _currentLine;
    _currentLine = null;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  /// Stops any line reading and makes its loop exit.
  void _cancelLines() {
    _lineRun++;
    _finishLine(force: true);
  }

  Future<void> _applyLanguage() async {
    final wanted = S.language.ttsLocale;
    if (_voiceLocale == wanted) return;
    await _setLocale(wanted);
  }

  /// Picks [wanted] when the phone has that voice, else English.
  ///
  /// A missing voice is remembered, so a phone without Gujarati does not ask
  /// the platform again for every question.
  Future<void> _setLocale(String wanted) async {
    _voiceLocale = wanted;
    var applied = 'en-US';
    if (!_missingVoices.contains(wanted)) {
      try {
        final available = await _tts.isLanguageAvailable(wanted);
        final ok = available == true || available == 1 || available == 'true';
        if (ok) {
          applied = wanted;
        } else {
          _missingVoices.add(wanted);
        }
      } catch (_) {
        _missingVoices.add(wanted);
      }
    }
    // A missing voice should never stop the app.
    await _tts.setLanguage(applied);
  }

  /// The voice that matches the script of [text].
  ///
  /// Gujarati content speaks in Gujarati even when the rest of the app is
  /// English. A line with Latin letters is treated as English, so an
  /// untranslated fallback is never read with a Gujarati voice. Numbers,
  /// times and emoji have no letters, so they use the chosen language.
  String _contentLocale(String text) {
    if (_gujarati.hasMatch(text)) return 'gu-IN';
    if (_devanagari.hasMatch(text)) return 'hi-IN';
    if (!_latin.hasMatch(text)) return S.language.ttsLocale;
    return 'en-US';
  }

  /// Every offline voice the phone has for [locale], best first.
  ///
  /// A voice that needs the network is skipped, because the app promises to
  /// work without the internet. The result is cached per locale; pass
  /// [refresh] after the grown-up may have installed a new voice.
  Future<List<TtsVoice>> _offlineVoices(
    String locale, {
    bool refresh = false,
  }) async {
    if (refresh) _voiceCache.remove(locale);
    final cached = _voiceCache[locale];
    if (cached != null) return cached;

    final voices = <TtsVoice>[];
    try {
      final raw = await _tts.getVoices;
      if (raw is List) {
        for (final entry in raw) {
          if (entry is! Map) continue;
          if (entry['network_required']?.toString() != '0') continue;
          final name = entry['name'];
          final voiceLocale = entry['locale'];
          if (name is! String || name.isEmpty) continue;
          if (voiceLocale is! String || voiceLocale.isEmpty) continue;
          if (!_sameLanguage(voiceLocale, locale)) continue;
          voices.add(
            TtsVoice(
              name: name,
              locale: voiceLocale,
              quality: entry['quality']?.toString() ?? 'normal',
              latency: entry['latency']?.toString() ?? 'normal',
            ),
          );
        }
      }
    } catch (_) {
      // A phone without a readable voice list keeps its own default voice.
    }
    voices.sort((a, b) {
      final quality = _qualityRank(b.quality) - _qualityRank(a.quality);
      if (quality != 0) return quality;
      final latency = _latencyRank(b.latency) - _latencyRank(a.latency);
      if (latency != 0) return latency;
      return a.name.compareTo(b.name);
    });
    _voiceCache[locale] = voices;
    return voices;
  }

  static bool _sameLanguage(String voiceLocale, String wanted) {
    final voice = voiceLocale.replaceAll('_', '-').split('-').first;
    final language = wanted.replaceAll('_', '-').split('-').first;
    return voice.toLowerCase() == language.toLowerCase();
  }

  static int _qualityRank(String quality) => switch (quality.toLowerCase()) {
    'very high' => 5,
    'high' => 4,
    'normal' => 3,
    'low' => 2,
    'very low' => 1,
    _ => 0,
  };

  static int _latencyRank(String latency) => switch (latency.toLowerCase()) {
    'very low' => 5,
    'low' => 4,
    'normal' => 3,
    'high' => 2,
    'very high' => 1,
    _ => 0,
  };

  /// Gives [buddy] a real voice when the phone has several for [locale].
  ///
  /// A grown-up's saved choice wins. Otherwise the friends share the offline
  /// voices out by [BuddyCharacterInfo.voiceSlot], so Milo, Lulu, Bao and Pip
  /// sound different without any extreme pitch shifting. A phone with one
  /// voice simply keeps its own, and a missing saved voice falls back to the
  /// shared choice instead of going silent.
  Future<void> _applyVoiceName(String locale, BuddyCharacter buddy) async {
    final saved = Progress.instance.voiceFor(locale);
    if (saved == Progress.phoneVoiceValue) {
      if (_appliedVoiceKey == 'phone|$locale') return;
      _appliedVoiceKey = 'phone|$locale';
      try {
        await _tts.clearVoice();
        await _tts.setLanguage(locale);
      } catch (_) {
        _appliedVoiceKey = null;
      }
      return;
    }

    final voices = await _offlineVoices(locale);
    if (voices.isEmpty) return;

    TtsVoice? chosen;
    if (saved != null) {
      for (final voice in voices) {
        if (voice.name == saved) {
          chosen = voice;
          break;
        }
      }
    }
    chosen ??= voices[buddy.voiceSlot % voices.length];

    final key = '$locale|${chosen.name}';
    if (_appliedVoiceKey == key) return;
    try {
      await _tts.setVoice({'name': chosen.name, 'locale': chosen.locale});
      _appliedVoiceKey = key;
    } catch (_) {
      _appliedVoiceKey = null;
    }
  }

  /// Sets the character's voice, pitch and speed, only when something changed.
  ///
  /// The grown-up "slower voice" setting is multiplied into the rate here, so
  /// every friend slows down together and keeps their own character.
  Future<void> _applyVoice(BuddyCharacter buddy, {String? locale}) async {
    await _applyVoiceName(
      locale ?? _voiceLocale ?? S.language.ttsLocale,
      buddy,
    );
    final pitch = buddy.voicePitch;
    final rate = buddy.voiceRate * Progress.instance.speechRateFactor;
    if (_pitch != pitch) {
      _pitch = pitch;
      await _tts.setPitch(pitch);
    }
    if (_rate != rate) {
      _rate = rate;
      await _tts.setSpeechRate(rate);
    }
  }

  /// Speaks interface text in the chosen language with the home guide's voice.
  Future<void> speak(String text) => speakAs(Progress.instance.homeBuddy, text);

  /// Speaks [text] with one friend's own voice.
  Future<void> speakAs(BuddyCharacter buddy, String text) async {
    _cancelLines();
    await _tts.stop();
    if (!Progress.instance.voiceOn) return;
    await _applyLanguage();
    await _applyVoice(buddy);
    _startSpeaking(buddy, text);
    await _tts.speak(text);
  }

  /// Speaks a question, answer or game word in the language it is written in.
  Future<void> speakContent(String text, {BuddyCharacter? as}) async {
    _cancelLines();
    await _tts.stop();
    if (!Progress.instance.voiceOn) return;
    final locale = _contentLocale(text);
    if (_voiceLocale != locale) await _setLocale(locale);
    final voice = as ?? BuddyCharacter.milo;
    await _applyVoice(voice);
    _startSpeaking(voice, text);
    await _tts.speak(text);
  }

  /// Reads [lines] out loud, one line after another, calling [onLine] just
  /// before each line starts so the reader can highlight it.
  ///
  /// [startAt] lets a child begin from any line they tapped. [onDone] runs when
  /// the last line has been read; it does not run if reading is stopped.
  ///
  /// Every line is spoken in the voice that matches its own script, so an
  /// English poem uses the English voice and a Gujarati poem uses the Gujarati
  /// voice. A newer call, or [stop], cancels the rest of the list.
  Future<void> speakLines(
    List<String> lines, {
    int startAt = 0,
    BuddyCharacter? as,
    void Function(int index)? onLine,
    VoidCallback? onDone,
  }) async {
    _cancelLines();
    final run = _lineRun;
    await _tts.stop();
    if (!Progress.instance.voiceOn) {
      onDone?.call();
      return;
    }
    final voice = as ?? Progress.instance.homeBuddy;
    final first = startAt < 0
        ? 0
        : (startAt > lines.length ? lines.length : startAt);
    for (var i = first; i < lines.length; i++) {
      if (run != _lineRun) return;
      final line = lines[i].trim();
      if (line.isEmpty) continue;
      onLine?.call(i);
      final locale = _contentLocale(line);
      if (_voiceLocale != locale) await _setLocale(locale);
      await _applyVoice(voice);
      if (run != _lineRun) return;
      final waiting = Completer<void>();
      _currentLine = waiting;
      _lineArmed = false;
      _startSpeaking(voice, line);
      await _tts.speak(line);
      try {
        // A very long line should never leave the reader stuck forever.
        await waiting.future.timeout(const Duration(seconds: 45));
      } on TimeoutException {
        return;
      }
    }
    if (run == _lineRun) onDone?.call();
  }

  Future<void> stop() async {
    _cancelLines();
    await _tts.stop();
    _stopSpeaking();
  }

  /// The offline voices the phone has for [language], best first.
  ///
  /// The grown-ups picker uses this list. It is safe to call before anything
  /// has been spoken, and an empty list means the phone offers no choice.
  Future<List<TtsVoice>> offlineVoices(
    AppLanguage language, {
    bool refresh = false,
  }) => _offlineVoices(language.ttsLocale, refresh: refresh);

  /// Reads a short sample with the voice saved for [language], so a grown-up
  /// can hear a choice before leaving the picker.
  Future<void> previewVoice(AppLanguage language) async {
    _cancelLines();
    await _tts.stop();
    if (!Progress.instance.voiceOn) return;
    await _setLocale(language.ttsLocale);
    // The saved choice may have changed a moment ago.
    _appliedVoiceKey = null;
    final buddy = Progress.instance.homeBuddy;
    await _applyVoice(buddy, locale: language.ttsLocale);
    final sample = Strings(language).storytellerSample;
    _startSpeaking(buddy, sample);
    await _tts.speak(sample);
  }

  /// True when the phone has a voice for [language]. The grown-ups area uses
  /// this to tell them how to install a missing voice pack.
  Future<bool> hasVoiceFor(AppLanguage language) async {
    try {
      final available = await _tts.isLanguageAvailable(language.ttsLocale);
      return available == true || available == 1 || available == 'true';
    } catch (_) {
      return false;
    }
  }
}

/// A [ValueNotifier] that forgets the speaker once nothing is listening.
///
/// Screens come and go while a sentence is still being spoken. When the last
/// full-body friend is disposed, no mouth needs animating any more, so the
/// state is reset instead of waiting for a completion callback that a silent
/// phone (or a test) may never send.
class _SpeakingNotifier extends ValueNotifier<BuddyCharacter?> {
  _SpeakingNotifier() : super(null);

  int _listeners = 0;

  @override
  void addListener(VoidCallback listener) {
    _listeners++;
    super.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    if (_listeners > 0) _listeners--;
    super.removeListener(listener);
    if (_listeners == 0 && value != null) value = null;
  }
}
