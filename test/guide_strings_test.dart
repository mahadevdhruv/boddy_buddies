import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';

/// A sentence that means the guide names the friend the child picked.
///
/// A device report showed "Rosie's Learning Club" in the header above a card
/// that still said "Review with Milo", because the review text was written with
/// Milo's name instead of the chosen guide.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
  });

  /// Every line that is about the guide, in every language.
  List<String> guideLines(Strings text) => [
    text.reviewTitle,
    text.reviewBody(1),
    text.reviewBody(3),
    text.reviewIntroSpeech,
    text.playWithMilo,
    text.timeUpBanner,
    text.timeUpBody,
    text.reminderTitle,
    text.remindersBody,
    text.reminderPermissionBody,
    text.slowerVoiceBody,
    text.yourVoiceBody,
    text.voiceClipSaved,
    text.voiceClipDeleted,
    text.storytellerSample,
    text.teachGuide,
    text.teachGuideIntro,
    text.guideTurn(1, 5),
    text.guideSays('Sun'),
    text.youTaughtGuide,
    text.guideKnows('Sun'),
    text.guideWasWrong,
    text.teachReveal,
    text.teachSummary(1),
    text.teachSummary(3),
    text.taughtGuideCount(2),
  ];

  test('the review card names the guide the child picked', () async {
    for (final buddy in BuddyCharacter.values) {
      await Progress.instance.setHomeBuddy(buddy);
      for (final language in AppLanguage.values) {
        final text = Strings(language);
        final name = text.buddyName(buddy);
        expect(text.guide, name, reason: '${buddy.name} / ${language.name}');
        for (final line in guideLines(text)) {
          expect(
            line,
            contains(name),
            reason:
                '${buddy.name} / ${language.name}: "$line" should name the '
                'guide',
          );
        }
      }
    }
  });

  test('no guide sentence falls back to Milo for another friend', () async {
    for (final buddy in BuddyCharacter.values) {
      if (buddy == BuddyCharacter.milo) continue;
      await Progress.instance.setHomeBuddy(buddy);
      for (final language in AppLanguage.values) {
        final text = Strings(language);
        final miloName = text.buddyName(BuddyCharacter.milo);
        for (final line in guideLines(text)) {
          expect(
            line,
            isNot(contains(miloName)),
            reason: '${buddy.name} / ${language.name}: "$line" still says Milo',
          );
        }
      }
    }
  });

  test('feature names stay the same whatever guide is picked', () async {
    for (final buddy in BuddyCharacter.values) {
      await Progress.instance.setHomeBuddy(buddy);
      expect(S.worldTitle, "Milo's World");
      expect(S.marketTitle, "Milo's Market");
      // Teaching is about the guide, so "Teach Milo" becomes "Teach Lulu".
      expect(S.teachGuide, contains(S.buddyName(buddy)));
      // The outfit cards draw Milo wearing them, so they name Milo.
      expect(S.outfitsTitle, contains('Milo'));
    }
  });

  test('the app title and the about text follow the guide', () async {
    for (final buddy in BuddyCharacter.values) {
      await Progress.instance.setHomeBuddy(buddy);
      final name = S.buddyName(buddy);
      expect(S.appTitle, contains(name));
      expect(S.aboutBody, contains(S.appTitle));
      expect(S.worksheetFooter, contains(S.appTitle));
    }
  });
}
