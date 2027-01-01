import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/readings.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/library_screen.dart';
import 'package:body_buddies/screens/reader_screen.dart';

void main() {
  group('poems and stories content', () {
    test('each age group has ten poems and ten stories', () {
      for (final level in Level.values) {
        expect(
          poemsFor(level).length,
          10,
          reason: '${level.name} should have ten poems',
        );
        expect(
          storiesFor(level).length,
          10,
          reason: '${level.name} should have ten stories',
        );
      }
      expect(allReadings.length, 60);
    });

    test('every id is unique and points back to its reading', () {
      final ids = <String>{};
      for (final reading in allReadings) {
        expect(ids.add(reading.id), isTrue, reason: 'duplicate ${reading.id}');
        expect(readingById(reading.id), same(reading));
      }
      expect(readingById('not-a-real-id'), isNull);
    });

    test('every poem and story has both languages, filled in', () {
      for (final reading in allReadings) {
        expect(reading.titleEn.trim(), isNotEmpty, reason: reading.id);
        expect(reading.titleGu.trim(), isNotEmpty, reason: reading.id);
        expect(reading.titleEn, isNot(reading.titleGu), reason: reading.id);
        expect(reading.moralEn.trim(), isNotEmpty, reason: reading.id);
        expect(reading.moralGu.trim(), isNotEmpty, reason: reading.id);
        expect(reading.linesEn, isNotEmpty, reason: reading.id);
        expect(reading.linesGu, isNotEmpty, reason: reading.id);
        for (final line in reading.linesEn) {
          expect(line.trim(), isNotEmpty, reason: reading.id);
        }
        for (final line in reading.linesGu) {
          expect(line.trim(), isNotEmpty, reason: reading.id);
        }
      }
    });

    test('English and Gujarati have the same number of lines', () {
      for (final reading in allReadings) {
        expect(
          reading.linesGu.length,
          reading.linesEn.length,
          reason: '${reading.id} lines do not line up',
        );
        expect(reading.lineCount, reading.linesEn.length);
      }
    });

    test('a Gujarati line is really in Gujarati', () {
      final gujarati = RegExp(r'[\u0A80-\u0AFF]');
      for (final reading in allReadings) {
        for (final line in reading.linesGu) {
          expect(
            gujarati.hasMatch(line),
            isTrue,
            reason: '${reading.id}: $line',
          );
        }
      }
    });

    test('a poem line is short enough to read on a small phone', () {
      for (final reading in poemsFor(Level.little)) {
        for (final line in reading.linesEn) {
          expect(
            line.length,
            lessThanOrEqualTo(60),
            reason: '${reading.id}: $line',
          );
        }
      }
    });

    test('the right kind and level come back from the filters', () {
      for (final level in Level.values) {
        for (final reading in readingsFor(level, ReadingKind.poem)) {
          expect(reading.kind, ReadingKind.poem);
          expect(reading.level, level);
        }
        for (final reading in readingsFor(level, ReadingKind.story)) {
          expect(reading.kind, ReadingKind.story);
          expect(reading.level, level);
        }
      }
    });

    test('the weekly story is the same all week and changes next week', () {
      final monday = DateTime(2026, 11, 2);
      final sunday = DateTime(2026, 11, 8);
      final nextMonday = DateTime(2026, 11, 9);

      for (final level in Level.values) {
        final story = weeklyStory(level, monday);
        expect(story.kind, ReadingKind.story);
        expect(story.level, level);
        expect(weeklyStory(level, sunday).id, story.id);
        expect(weeklyStory(level, nextMonday).id, isNot(story.id));
      }
    });

    test('the weekly story cycles through all ten without repeating', () {
      final monday = DateTime(2026, 11, 2);
      final seen = <String>{};
      for (var week = 0; week < 10; week++) {
        seen.add(
          weeklyStory(Level.little, monday.add(Duration(days: week * 7))).id,
        );
      }
      expect(seen.length, 10);
      // The eleventh week starts the same order again.
      expect(
        weeklyStory(Level.little, monday.add(const Duration(days: 70))).id,
        weeklyStory(Level.little, monday).id,
      );
    });
  });

  group('poems and stories screens', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    setUp(() async {
      SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
      await Progress.instance.load();
      // Text to speech is not available in tests, so pretend it worked.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'),
            (call) async => 1,
          );
    });

    Future<void> pumpSized(
      WidgetTester tester,
      Widget screen, {
      Size size = const Size(411, 891),
      double textScale = 1.0,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: screen,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
    }

    /// True when the line tile around [text] is the one being read.
    bool lineSelected(WidgetTester tester, String text) {
      final finder = find.ancestor(
        of: find.text(text),
        matching: find.byType(Semantics),
      );
      final tile = tester.widget<Semantics>(finder.first);
      return tile.properties.selected ?? false;
    }

    testWidgets('the library lists ten poems and switches to stories', (
      tester,
    ) async {
      // The featured story changes with the week, so pick a story that is not
      // the featured one and the test never depends on today's date.
      final weeklyTitle = weeklyStory(Level.little).title(AppLanguage.english);
      final storyTitle = storiesFor(Level.little)
          .map((story) => story.title(AppLanguage.english))
          .firstWhere((title) => title != weeklyTitle);

      await pumpSized(tester, const LibraryScreen());

      expect(find.text('Poems & Stories'), findsOneWidget);
      expect(find.text('The Sleepy Moon'), findsOneWidget);
      expect(find.text(storyTitle), findsNothing);

      await tester.tap(find.text('Stories'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text(storyTitle), findsOneWidget);
      expect(find.text('The Sleepy Moon'), findsNothing);
    });

    testWidgets('the weekly story opens from the top of the library', (
      tester,
    ) async {
      final story = weeklyStory(Level.little);
      await pumpSized(tester, const LibraryScreen());

      expect(find.text("This week's story"), findsOneWidget);
      expect(find.text(story.titleEn), findsWidgets);

      await tester.tap(find.text("This week's story"));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(find.text('Listen'), findsOneWidget);
      expect(find.text(story.linesEn.first), findsOneWidget);
    });

    testWidgets('a finished weekly story shows a friendly tick', (
      tester,
    ) async {
      await Progress.instance.markRead(weeklyStory(Level.little).id);
      await pumpSized(tester, const LibraryScreen());

      expect(find.text('You read this week!'), findsOneWidget);
    });

    testWidgets('the level chips pick another age group', (tester) async {
      await pumpSized(tester, const LibraryScreen());

      await tester.tap(find.text('Middle'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('The Rainbow Bridge'), findsOneWidget);
      expect(find.text('The Sleepy Moon'), findsNothing);
      // The age line under the header follows the chosen level.
      expect(find.text('Ages 6 to 7'), findsOneWidget);
    });

    testWidgets('a finished reading shows a tick in the library', (
      tester,
    ) async {
      await Progress.instance.markRead('little-poem-moon');
      await pumpSized(tester, const LibraryScreen());

      expect(find.text('Read'), findsOneWidget);
      expect(find.text('1 of 10 read'), findsOneWidget);
    });

    testWidgets('the reader reads, highlights and stops', (tester) async {
      final readings = poemsFor(Level.little);
      await pumpSized(tester, ReaderScreen(readings: readings, index: 0));

      // The poem's title and its first line are both shown.
      expect(find.text('The Sleepy Moon'), findsOneWidget);
      expect(find.text(readings.first.linesEn.first), findsOneWidget);

      await tester.tap(find.text('Listen'));
      await tester.pump(const Duration(milliseconds: 200));

      // The button becomes Stop and the spoken line is highlighted.
      expect(find.text('Stop'), findsOneWidget);
      expect(lineSelected(tester, readings.first.linesEn.first), isTrue);

      await tester.tap(find.text('Stop'));
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('Listen'), findsOneWidget);
      expect(lineSelected(tester, readings.first.linesEn.first), isFalse);
    });

    testWidgets('tapping a line starts reading from that line', (tester) async {
      final readings = poemsFor(Level.little);
      await pumpSized(tester, ReaderScreen(readings: readings, index: 0));

      final second = readings.first.linesEn[1];
      await tester.ensureVisible(find.text(second));
      await tester.tap(find.text(second));
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Stop'), findsOneWidget);
      expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

      await tester.tap(find.text('Stop'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the reader can show the Gujarati words', (tester) async {
      final readings = poemsFor(Level.little);
      await pumpSized(tester, ReaderScreen(readings: readings, index: 0));

      await tester.tap(find.byTooltip('Switch language: ગુજરાતી'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text('ઊંઘતો ચાંદો'), findsOneWidget);
      expect(find.text(readings.first.linesGu.first), findsOneWidget);
      expect(find.text('The Sleepy Moon'), findsNothing);
    });

    testWidgets('Previous and Next move through the list', (tester) async {
      final readings = poemsFor(Level.little);
      await pumpSized(tester, ReaderScreen(readings: readings, index: 0));

      // The first reading has no Previous, so the button is faded out.
      expect(find.byTooltip('Previous'), findsOneWidget);

      await tester.tap(find.byTooltip('Next'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull);
      expect(find.text(readings[1].titleEn), findsOneWidget);
      expect(find.text(readings[0].titleEn), findsNothing);
    });

    testWidgets('the home screen has a poems-and-stories tile', (tester) async {
      // The library is part of the unlock, so start from the full app.
      await Progress.instance.setOwnsFull(true);
      await pumpSized(tester, const HomeScreen());

      await tester.dragUntilVisible(
        find.text('Poems & Stories'),
        find.byType(GridView),
        const Offset(0, -200),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('Poems & Stories'), findsOneWidget);
      expect(find.text('📚 0 of 60'), findsOneWidget);
    });

    testWidgets('the library fits a small phone with large text', (
      tester,
    ) async {
      await pumpSized(
        tester,
        const LibraryScreen(),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      for (var i = 0; i < 8; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('the library fits a tablet with large text', (tester) async {
      await pumpSized(
        tester,
        const LibraryScreen(),
        size: const Size(1024, 1366),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the reader fits a small phone with large text', (
      tester,
    ) async {
      await pumpSized(
        tester,
        ReaderScreen(readings: poemsFor(Level.little), index: 0),
        size: const Size(320, 568),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the reader fits a tablet with large text', (tester) async {
      await pumpSized(
        tester,
        ReaderScreen(readings: poemsFor(Level.big), index: 0),
        size: const Size(1024, 1366),
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
