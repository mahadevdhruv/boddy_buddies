import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/voice_clips.dart';

/// The saved shape of a grown-up's recording, and the rule that a clip made in
/// one language is never played while the app shows another.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
    await Progress.instance.setLanguage(AppLanguage.english);
  });

  test('a saved value round trips through encode and decode', () {
    final raw = VoiceClips.encode('gujarati', 'greeting.m4a');
    expect(raw, 'gujarati|greeting.m4a');

    final value = VoiceClips.decode(raw);
    expect(value, isNotNull);
    expect(value!.language, 'gujarati');
    expect(value.file, 'greeting.m4a');
  });

  test('a malformed value is ignored instead of crashing', () {
    expect(VoiceClips.decode(null), isNull);
    expect(VoiceClips.decode(''), isNull);
    expect(VoiceClips.decode('english'), isNull);
    expect(VoiceClips.decode('|greeting.m4a'), isNull);
    expect(VoiceClips.decode('english|'), isNull);
  });

  test('a clip file is named after its stable id', () {
    expect(VoiceClips.fileName(VoiceClipId.greeting), 'greeting.m4a');
    expect(VoiceClips.fileName(VoiceClipId.tryAgain), 'try_again.m4a');
  });

  test('every voice clip key is owned, so backup and restore keep it', () {
    for (final id in VoiceClipId.all) {
      expect(Progress.ownsKey('voice_clip_$id'), isTrue, reason: id);
    }
    expect(Progress.ownsKey('voice_clip'), isFalse);
    expect(Progress.ownsKey('not_ours'), isFalse);
  });

  test('a clip is saved with its language and removed again', () async {
    expect(Progress.instance.voiceClip(VoiceClipId.greeting), isNull);

    await Progress.instance.setVoiceClip(
      VoiceClipId.greeting,
      VoiceClips.encode('english', 'greeting.m4a'),
    );
    expect(
      Progress.instance.voiceClip(VoiceClipId.greeting),
      'english|greeting.m4a',
    );

    final snapshot = Progress.instance.snapshot();
    expect(snapshot['voice_clip_greeting'], 'english|greeting.m4a');

    await Progress.instance.setVoiceClip(VoiceClipId.greeting, null);
    expect(Progress.instance.voiceClip(VoiceClipId.greeting), isNull);
    expect(
      Progress.instance.snapshot().containsKey('voice_clip_greeting'),
      isFalse,
    );
  });

  test(
    'a recording made in another language falls back to the phone',
    () async {
      await Progress.instance.setVoiceClip(
        VoiceClipId.correct,
        VoiceClips.encode('gujarati', 'correct.m4a'),
      );

      // The app is showing English, so the Gujarati take must not be used.
      expect(await VoiceClips.instance.usableFile(VoiceClipId.correct), isNull);
      expect(
        await VoiceClips.instance.isRecorded(VoiceClipId.correct),
        isFalse,
      );
    },
  );

  test('a missing recording reads as "phone voice"', () async {
    expect(await VoiceClips.instance.usableFile(VoiceClipId.wellDone), isNull);
    expect(await VoiceClips.instance.isRecorded(VoiceClipId.wellDone), isFalse);
  });

  test('every recordable line has a name and words to say', () {
    for (final id in VoiceClipId.all) {
      expect(S.voiceClipTitle(id).isNotEmpty, isTrue, reason: id);
      expect(S.voiceClipLine(id).isNotEmpty, isTrue, reason: id);
    }
  });
}
