import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/sorting.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/games/sorting_baskets_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';

/// Sorting Baskets: one thing at a time, two baskets, and a gentle hint after
/// two misses.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 300));
  }

  const round = SortingRound(
    level: Level.little,
    baskets: [SortingBasket('fruit', '🍎'), SortingBasket('animals', '🐾')],
    items: [
      SortingItem('🍎', 'apple', 'fruit'),
      SortingItem('🐶', 'dog', 'animals'),
      SortingItem('🍌', 'banana', 'fruit'),
    ],
  );

  const basketOf = {'apple': 'fruit', 'dog': 'animals', 'banana': 'fruit'};

  String shownItem(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(sortingItemKey)).data!;

  test('every level has three rounds that use both baskets', () {
    for (final level in Level.values) {
      final rounds = sortingRoundsFor(level);
      expect(rounds.length, 3, reason: level.name);
      for (final round in rounds) {
        expect(round.items.length, 3, reason: level.name);
        expect(round.baskets.length, 2, reason: level.name);
        final ids = round.baskets.map((b) => b.id).toSet();
        for (final item in round.items) {
          expect(ids, contains(item.basketId), reason: item.id);
        }
        expect(
          round.items.map((item) => item.basketId).toSet().length,
          2,
          reason: 'a round should use both baskets',
        );
      }
    }
  });

  testWidgets('sorting every thing earns one bonus star and one play', (
    tester,
  ) async {
    await pumpScreen(tester, const SortingBasketsScreen(rounds: [round]));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    for (var i = 0; i < round.items.length; i++) {
      final name = shownItem(tester);
      final basket = S.sortingBasketName(basketOf[name]!);

      await tester.tap(find.text(basket));
      await tester.pump(const Duration(milliseconds: 300));

      if (i == 0) {
        expect(find.text(S.sortingRight(name, basket)), findsOneWidget);
        expect(find.text('⭐ 0 / 3'), findsOneWidget);
      }

      await tester.tap(
        find.text(
          i == round.items.length - 1 ? S.sortingFinish : S.nextTooltip,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.text(S.gameFinished), findsOneWidget);
    expect(find.text(S.gameBonus(1)), findsOneWidget);
    expect(Progress.instance.bonusStars, 1);
    expect(Progress.instance.gamesPlayed, 1);
  });

  testWidgets('two misses glow the right basket, never a red cross', (
    tester,
  ) async {
    await pumpScreen(tester, const SortingBasketsScreen(rounds: [round]));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    final name = shownItem(tester);
    final correct = basketOf[name]!;
    final wrong = correct == 'fruit' ? 'animals' : 'fruit';
    final wrongName = S.sortingBasketName(wrong);

    await tester.tap(find.text(wrongName));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(S.sortingWrong), findsOneWidget);
    expect(find.text('❌'), findsNothing);

    await tester.tap(find.text(wrongName));
    await tester.pump(const Duration(milliseconds: 300));

    // The correct basket now has the thicker, white hint border.
    final card = tester.widget<AnimatedContainer>(
      find.byKey(sortingBasketKey(correct)),
    );
    final border = (card.decoration! as BoxDecoration).border! as Border;
    expect(border.top.width, 3);

    // The answer is still not written out.
    expect(
      find.text(S.sortingRight(name, S.sortingBasketName(correct))),
      findsNothing,
    );
  });

  testWidgets('Sorting Baskets is in the Play Park behind 75 stars', (
    tester,
  ) async {
    await Progress.instance.setOwnsFull(true);
    await pumpScreen(tester, const GamesHubScreen());

    expect(find.text(S.sortingTitle), findsOneWidget);
    expect(find.text('⭐ 75'), findsOneWidget);
  });
}
