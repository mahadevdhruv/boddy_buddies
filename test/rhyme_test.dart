import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/rhymes.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/games/rhyme_time_screen.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';

/// Rhyme Time: hear a word, tap the word that rhymes, and never see a red cross.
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

  const round = RhymeRound(
    target: 'cat',
    answer: 'hat',
    choices: ['hat', 'dog', 'sun'],
  );

  test('every level builds three rounds with one rhyming answer', () {
    for (final level in Level.values) {
      final rounds = rhymeRoundsFor(level, random: Random(7));
      expect(rounds.length, 3, reason: level.name);
      for (final round in rounds) {
        expect(round.choices.length, 3, reason: level.name);
        expect(round.choices, contains(round.answer));
        expect(round.answer, isNot(round.target));
        final family = allRhymeFamilies.firstWhere(
          (f) => f.words.first == round.target,
        );
        expect(family.level, level, reason: round.target);
        expect(family.words, contains(round.answer));
      }
    }
  });

  testWidgets('tapping the rhyming word earns a star', (tester) async {
    await pumpScreen(tester, const RhymeTimeScreen(rounds: [round]));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('cat'), findsOneWidget);
    expect(find.text(S.rhymeTimeQuestion('cat')), findsOneWidget);

    await tester.tap(find.text('hat'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.brilliant), findsOneWidget);
    expect(find.text('⭐ 1 / 3'), findsOneWidget);
    expect(find.text('❌'), findsNothing);

    await tester.tap(find.text(S.nextTooltip));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.gameFinished), findsOneWidget);
    expect(find.text(S.gameBonus(1)), findsOneWidget);
    expect(Progress.instance.bonusStars, 1);
    expect(Progress.instance.gamesPlayed, 1);
  });

  testWidgets('two misses reveal the answer gently', (tester) async {
    await pumpScreen(tester, const RhymeTimeScreen(rounds: [round]));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('dog'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(S.tryAgain), findsOneWidget);

    await tester.tap(find.text('dog'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(S.greenAnswer), findsOneWidget);
    expect(find.text(S.brilliant), findsNothing);
    expect(find.text('❌'), findsNothing);
  });

  testWidgets('rhyme words stay English in Gujarati', (tester) async {
    await Progress.instance.setLanguage(AppLanguage.gujarati);
    await pumpScreen(tester, const RhymeTimeScreen(rounds: [round]));
    await tester.tap(find.text(S.gameStart));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('cat'), findsOneWidget);
    expect(find.text('hat'), findsOneWidget);
    expect(find.text('dog'), findsOneWidget);
    expect(find.text('sun'), findsOneWidget);
  });

  testWidgets('Rhyme Time is in the Play Park behind 85 stars', (tester) async {
    await Progress.instance.setOwnsFull(true);
    await pumpScreen(tester, const GamesHubScreen());

    expect(find.text(S.rhymeTimeTitle), findsOneWidget);
    expect(find.text('⭐ 85'), findsOneWidget);
  });
}
