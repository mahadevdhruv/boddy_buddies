import 'package:body_buddies/data/island_stories.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/readings.dart';
import 'package:body_buddies/data/stickers.dart';
import 'package:body_buddies/screens/reader_screen.dart';
import 'package:body_buddies/screens/world_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Island story episodes are a second door on Milo's World: one short story per
/// island, read with the library reader. These checks keep the map, the saved
/// ids and the library count honest as content is added.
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

  test('every island has exactly one episode', () {
    expect(allIslandEpisodes.length, allIslands.length);
    for (final island in allIslands) {
      final episode = episodeForIsland(island.id);
      expect(episode, isNotNull, reason: '${island.id} has no episode');
      expect(episode!.reading.emoji, island.emoji);
    }
  });

  test('episode ids are unique and never clash with the library', () {
    final ids = allIslandEpisodes.map((e) => e.reading.id).toList();
    expect(ids.toSet().length, ids.length);
    final libraryIds = allReadings.map((r) => r.id).toSet();
    for (final id in ids) {
      expect(libraryIds.contains(id), isFalse, reason: '$id is in the library');
      expect(id, startsWith('island-'));
    }
  });

  test('English and Gujarati have the same number of lines', () {
    for (final episode in allIslandEpisodes) {
      final reading = episode.reading;
      expect(
        reading.linesGu.length,
        reading.linesEn.length,
        reason: '${reading.id} line count differs',
      );
      expect(reading.linesEn, isNotEmpty);
      expect(reading.titleGu.trim(), isNotEmpty);
      expect(reading.moralGu.trim(), isNotEmpty);
      for (final line in [...reading.linesEn, ...reading.linesGu]) {
        expect(
          line.trim(),
          isNotEmpty,
          reason: '${reading.id} has a blank line',
        );
      }
    }
  });

  test('an episode is not counted as a library reading', () {
    final episodeId = allIslandEpisodes.first.reading.id;
    final libraryId = allReadings.first.id;
    expect(libraryReadCount({episodeId}), 0);
    expect(libraryReadCount({libraryId}), 1);
    expect(libraryReadCount({libraryId, episodeId}), 1);
  });

  testWidgets('the book button on an island card opens its story', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final semantics = tester.ensureSemantics();

    // Enough bonus stars to open Maths Meadow and Story Bay.
    await Progress.instance.addBonusStars(20);

    await tester.pumpWidget(const MaterialApp(home: WorldScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    // The book button is a spoken stop of its own, not hidden inside the card.
    final book = find.bySemanticsLabel(RegExp('Island story'));
    expect(book, findsWidgets);

    final episode = episodeForIsland('mathsMeadow')!;
    await tester.ensureVisible(book.first);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(book.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(ReaderScreen), findsOneWidget);
    expect(find.text(episode.reading.titleEn), findsOneWidget);
    expect(find.text('Island story'), findsOneWidget);
    semantics.dispose();
  });
}
