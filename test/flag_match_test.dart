import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/flags.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/games/flag_match_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';

/// Flag Match: see a flag, tap the country, and never see a red cross.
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

  /// The country whose flag is painted on screen right now.
  FlagCountry shownFlag(WidgetTester tester) {
    final paint = tester.widget<CustomPaint>(find.byKey(flagCanvasKey));
    return (paint.painter! as FlagPainter).country;
  }

  /// Two flags that are easy to tell apart, so a wrong tap is never ambiguous.
  const pair = [
    FlagCountry(
      id: 'india',
      layout: FlagLayout.horizontal,
      colours: [Color(0xFFFF9933), Color(0xFFFFFFFF), Color(0xFF138808)],
    ),
    FlagCountry(
      id: 'france',
      layout: FlagLayout.vertical,
      colours: [Color(0xFF0055A4), Color(0xFFFFFFFF), Color(0xFFEF4135)],
    ),
  ];

  testWidgets('tapping the right country earns a star', (tester) async {
    await pumpScreen(tester, const FlagMatchScreen(countries: pair));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    final target = shownFlag(tester);
    expect(find.text(S.flagMatchQuestion), findsOneWidget);

    await tester.tap(find.text(S.flagCountryName(target.id)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(
      find.text(S.flagMatchRight(S.flagCountryName(target.id))),
      findsOneWidget,
    );
    expect(find.text('⭐ 1 / 3'), findsOneWidget);
    expect(find.text('❌'), findsNothing);
  });

  testWidgets('two misses show the first letter, never the answer', (
    tester,
  ) async {
    await pumpScreen(tester, const FlagMatchScreen(countries: pair));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    final target = shownFlag(tester);
    final other = pair.firstWhere((country) => country.id != target.id);
    final firstLetter = S.flagCountryName(target.id).substring(0, 1);

    await tester.tap(find.text(S.flagCountryName(other.id)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(S.flagMatchHint(firstLetter)), findsNothing);

    await tester.tap(find.text(S.flagCountryName(other.id)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.flagMatchHint(firstLetter)), findsOneWidget);
    // The answer itself is not shown as a message.
    expect(
      find.text(S.flagMatchRight(S.flagCountryName(target.id))),
      findsNothing,
    );
  });

  testWidgets('finishing every flag gives bonus stars and one play', (
    tester,
  ) async {
    await pumpScreen(tester, const FlagMatchScreen(countries: pair));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    for (var i = 0; i < pair.length; i++) {
      final target = shownFlag(tester);
      await tester.tap(find.text(S.flagCountryName(target.id)));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text(S.flagMatchNext));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(find.text(S.gameFinished), findsOneWidget);
    expect(find.text(S.gameBonus(2)), findsOneWidget);
    expect(Progress.instance.bonusStars, 2);
    expect(Progress.instance.gamesPlayed, 1);
  });

  testWidgets('Flag Match is in the Play Park behind 65 stars', (tester) async {
    await Progress.instance.setOwnsFull(true);
    await pumpScreen(tester, const GamesHubScreen());

    expect(find.text(S.flagMatchTitle), findsOneWidget);
    expect(find.text('⭐ 65'), findsOneWidget);
  });
}
