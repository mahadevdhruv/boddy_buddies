import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/games/market_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';

/// Milo's Market: pay the exact price, take a coin back when it is too much,
/// and never see a red cross.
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

  Finder byLabel(String label) => find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );

  Future<void> tapCoin(WidgetTester tester, int value) async {
    await tester.tap(byLabel(S.marketCoinLabel(value)));
    await tester.pump(const Duration(milliseconds: 200));
  }

  const stall = [
    MarketItem(emoji: '🥕', key: 'carrot', price: 7),
    MarketItem(emoji: '🍎', key: 'apple', price: 9),
  ];

  testWidgets('paying the exact price earns a star', (tester) async {
    await pumpScreen(tester, const MarketScreen(items: stall));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.marketItem('carrot')), findsOneWidget);
    expect(find.text('₹7'), findsOneWidget);

    await tapCoin(tester, 5);
    expect(find.text(S.marketPaidOf(5, 7)), findsOneWidget);

    await tapCoin(tester, 2);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(S.marketThankYou(7)), findsOneWidget);
    expect(find.text('⭐ 1 / 3'), findsOneWidget);
    expect(find.text('❌'), findsNothing);
  });

  testWidgets('too much money is gentle and a coin can be taken back', (
    tester,
  ) async {
    await pumpScreen(tester, const MarketScreen(items: stall));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    // ₹5 is fine, a second ₹5 is too much for a ₹7 carrot.
    await tapCoin(tester, 5);
    await tapCoin(tester, 5);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(S.marketTooMuch), findsOneWidget);
    expect(find.text(S.marketPaidOf(5, 7)), findsOneWidget);
    expect(find.text('❌'), findsNothing);

    // Tapping the paid coin puts it back.
    await tester.tap(byLabel(S.marketTakeBack(5)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(S.marketPaidOf(0, 7)), findsOneWidget);
  });

  testWidgets('two misses show one way to make the price', (tester) async {
    await pumpScreen(tester, const MarketScreen(items: stall));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    // ₹7 cannot be made from a ₹5 already paid plus another ₹5.
    await tapCoin(tester, 5);
    await tapCoin(tester, 5);
    await tapCoin(tester, 5);
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text(S.marketHint('₹5 + ₹2')), findsOneWidget);
  });

  testWidgets('finishing every item gives bonus stars and one play', (
    tester,
  ) async {
    await pumpScreen(tester, const MarketScreen(items: stall));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    // ₹7 = 5 + 2
    await tapCoin(tester, 5);
    await tapCoin(tester, 2);
    await tester.tap(find.text(S.nextTooltip));
    await tester.pump(const Duration(milliseconds: 300));

    // ₹9 = 5 + 2 + 2
    await tapCoin(tester, 5);
    await tapCoin(tester, 2);
    await tapCoin(tester, 2);
    await tester.tap(find.text(S.nextTooltip));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.gameFinished), findsOneWidget);
    expect(find.text(S.gameBonus(2)), findsOneWidget);
    expect(Progress.instance.bonusStars, 2);
    expect(Progress.instance.gamesPlayed, 1);
  });

  testWidgets('the market is in the Play Park behind 55 stars', (tester) async {
    await Progress.instance.setOwnsFull(true);
    await pumpScreen(tester, const GamesHubScreen());

    expect(find.text(S.marketTitle), findsOneWidget);
    expect(find.text('⭐ 55'), findsOneWidget);
  });
}
