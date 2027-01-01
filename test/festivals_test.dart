import 'package:body_buddies/data/festivals.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/readings.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/screens/festival_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Checks the festival packs: the date window, the written content and the
/// saved ticks on the festival screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  group('festival packs', () {
    test('every pack is complete and unique', () {
      expect(allFestivals, isNotEmpty);
      final ids = <String>{};
      final storyIds = <String>{};
      for (final festival in allFestivals) {
        expect(ids.add(festival.id), isTrue, reason: festival.id);
        expect(festival.englishName.trim(), isNotEmpty);
        expect(festival.gujaratiName.trim(), isNotEmpty);
        expect(festival.gujaratiName, isNot(festival.englishName));
        expect(festival.englishLine.trim(), isNotEmpty);
        expect(festival.gujaratiLine.trim(), isNotEmpty);
        expect(festival.dates, isNotEmpty, reason: festival.id);
        expect(festival.activities, hasLength(3), reason: festival.id);
        expect(storyIds.add(festival.story.id), isTrue);

        for (final activity in festival.activities) {
          expect(activity.english.trim(), isNotEmpty);
          expect(activity.gujarati.trim(), isNotEmpty);
          expect(activity.gujarati, isNot(activity.english));
        }

        final story = festival.story;
        expect(story.linesGu, hasLength(story.linesEn.length));
        expect(story.linesEn, isNotEmpty);
        expect(story.moralEn.trim(), isNotEmpty);
        expect(story.moralGu.trim(), isNotEmpty);
        expect(story.id, startsWith('festival-'));
      }
    });

    test('every pack has a date in each supported year', () {
      for (final festival in allFestivals) {
        final years = festival.dates.map((d) => d.year).toSet();
        expect(years, containsAll([2026, 2027, 2028]), reason: festival.id);
      }
    });

    test('a festival story is not counted as a library reading', () {
      final id = allFestivals.first.story.id;
      expect(libraryReadCount({id}), 0);
      expect(allReadings.any((r) => r.id == id), isFalse);
    });
  });

  group('the festival window', () {
    test('Diwali is found on its day and three days around it', () {
      expect(activeFestival(DateTime(2026, 11, 8))?.id, 'diwali');
      expect(activeFestival(DateTime(2026, 11, 5))?.id, 'diwali');
      expect(activeFestival(DateTime(2026, 11, 11))?.id, 'diwali');
    });

    test('nothing is shown far from a festival', () {
      expect(activeFestival(DateTime(2026, 6, 1)), isNull);
    });

    test('the window is closed just outside the three days', () {
      final diwali = festivalById('diwali')!;
      expect(diwali.isNear(DateTime(2026, 11, 4)), isFalse);
      expect(diwali.isNear(DateTime(2026, 11, 12)), isFalse);
    });

    test('unknown ids are null', () {
      expect(festivalById('nope'), isNull);
    });
  });

  group('the festival screen', () {
    testWidgets('shows the story button and saves an activity tick', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final festival = festivalById('diwali')!;
      await tester.pumpWidget(
        MaterialApp(home: FestivalScreen(festival: festival)),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text(Strings(AppLanguage.english).festivalStoryButton),
        findsOneWidget,
      );
      expect(find.text(festival.activities.first.english), findsOneWidget);

      await tester.tap(find.text(festival.activities.first.english));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        Progress.instance.isActivityDone(festival.activities.first.id),
        isTrue,
      );
    });
  });
}
