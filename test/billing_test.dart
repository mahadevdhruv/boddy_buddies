import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/backup.dart';
import 'package:body_buddies/data/billing.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/games_hub_screen.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';
import 'package:body_buddies/widgets/chunky.dart';

/// A stand-in for Google Play, so the tests never touch a real store.
class FakeBilling implements Billing {
  FakeBilling({
    this.nextBuy = PurchaseOutcome.bought,
    this.nextRestore = PurchaseOutcome.restored,
    this.priceText,
  });

  PurchaseOutcome nextBuy;
  PurchaseOutcome nextRestore;
  String? priceText;
  int buys = 0;
  int restores = 0;

  @override
  Future<String?> price(String productId) async => priceText;

  @override
  Future<PurchaseOutcome> buy(String productId) async {
    buys++;
    return nextBuy;
  }

  @override
  Future<PurchaseOutcome> restore() async {
    restores++;
    return nextRestore;
  }

  @override
  Future<bool> sync() async => false;
}

/// Checks the one-time unlock: the free tier, the billing seam, the locked
/// tiles a child sees and the grown-ups card that opens everything.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    // A fresh phone with a guide already picked and no progress at all, so the
    // free tier is exactly what a new family gets.
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
    Billing.instance = const UnavailableBilling();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  tearDown(() {
    Billing.instance = const UnavailableBilling();
  });

  // ---------------------------------------------------------------------------
  // 1. What a free phone may open
  // ---------------------------------------------------------------------------

  group('free tier', () {
    test('a new phone opens three subjects, two games and three islands', () {
      final progress = Progress.instance;
      expect(progress.ownsFull, isFalse);

      expect(progress.isSubjectUnlocked('maths'), isTrue);
      expect(progress.isSubjectUnlocked('gk'), isTrue);
      expect(progress.isSubjectUnlocked('pictures'), isTrue);
      expect(progress.isSubjectUnlocked('english'), isFalse);
      expect(progress.isSubjectUnlocked('coding'), isFalse);

      expect(progress.isGameUnlocked('fruit'), isTrue);
      expect(progress.isGameUnlocked('memory'), isTrue);
      expect(progress.isGameUnlocked('pattern'), isFalse);
      expect(progress.isGameUnlocked('rhyme'), isFalse);

      expect(progress.isIslandUnlocked(0), isTrue);
      expect(progress.isIslandUnlocked(2), isTrue);
      expect(progress.isIslandUnlocked(3), isFalse);

      expect(progress.isLibraryUnlocked, isFalse);
      expect(progress.hasAllLevels, isFalse);
      expect(progress.isThemeUnlocked('meadow'), isTrue);
      expect(progress.isThemeUnlocked('night'), isFalse);
      expect(progress.isThemeUnlocked('sunset'), isFalse);
    });

    test(
      'buying everything opens every subject, level, game and island',
      () async {
        await Progress.instance.setOwnsFull(true);
        final progress = Progress.instance;
        expect(progress.ownsFull, isTrue);

        for (final subject in allSubjects) {
          expect(progress.isSubjectUnlocked(subject.id), isTrue);
        }
        for (final id in ['fruit', 'memory', 'pattern', 'rhyme', 'market']) {
          expect(progress.isGameUnlocked(id), isTrue);
        }
        for (var i = 0; i < 14; i++) {
          expect(progress.isIslandUnlocked(i), isTrue);
        }
        expect(progress.isLibraryUnlocked, isTrue);
        expect(progress.hasAllLevels, isTrue);
        for (final theme in ['meadow', 'night', 'sunset']) {
          expect(progress.isThemeUnlocked(theme), isTrue);
        }
      },
    );

    test('a phone that was already being used keeps everything', () async {
      SharedPreferences.setMockInitialValues({
        'home_buddy': 'Milo',
        'stars_maths': 4,
      });
      await Progress.instance.load();
      expect(Progress.instance.ownsFull, isTrue);
    });

    test('a saved choice of false is never overwritten', () async {
      SharedPreferences.setMockInitialValues({
        'home_buddy': 'Milo',
        'owns_full': false,
        'bonus_stars': 6,
      });
      await Progress.instance.load();
      expect(Progress.instance.ownsFull, isFalse);
    });

    test('the unlock survives a restart while offline', () async {
      await Progress.instance.setOwnsFull(true);
      await Progress.instance.load();
      expect(Progress.instance.ownsFull, isTrue);
    });

    test('the local counters stay on the phone', () async {
      await Progress.instance.recordUnlockOfferSeen();
      await Progress.instance.recordUnlockTap();
      await Progress.instance.recordPurchaseOk();
      expect(Progress.instance.unlockOffersSeen, 1);
      expect(Progress.instance.unlockTaps, 1);
      expect(Progress.instance.purchasesOk, 1);
    });
  });

  // ---------------------------------------------------------------------------
  // 2. The billing seam and the backup
  // ---------------------------------------------------------------------------

  group('billing seam', () {
    test(
      'without a store nothing can be bought and no price is shown',
      () async {
        const billing = UnavailableBilling();
        expect(await billing.price(UnlockProducts.everything), isNull);
        expect(
          await billing.buy(UnlockProducts.everything),
          PurchaseOutcome.unavailable,
        );
        expect(await billing.restore(), PurchaseOutcome.unavailable);
      },
    );

    test('the default seam never claims the unlock at start-up', () async {
      expect(await const UnavailableBilling().sync(), isFalse);
    });

    test('the new keys belong to the backup', () {
      for (final key in [
        'owns_full',
        'owned_packs',
        'unlock_offers_seen',
        'unlock_taps',
        'purchases_ok',
      ]) {
        expect(Progress.ownsKey(key), isTrue, reason: key);
      }
    });

    test('a backup brings the unlock back onto a new phone', () async {
      await Progress.instance.setOwnsFull(true);
      await Progress.instance.addOwnedPack('seasonal_pack');

      final payload = Backup.instance.payload();
      final values = payload['values'] as Map<String, Object?>;
      expect(values['owns_full'], isTrue);
      expect(values['owned_packs'], ['seasonal_pack']);

      // A brand-new phone that has never been unlocked.
      await Progress.instance.restore({});
      expect(Progress.instance.ownsFull, isFalse);

      await Progress.instance.restore(values);
      expect(Progress.instance.ownsFull, isTrue);
      expect(Progress.instance.ownsPack('seasonal_pack'), isTrue);
      expect(Progress.instance.ownedPacks, {'seasonal_pack'});
    });
  });

  // ---------------------------------------------------------------------------
  // 3. What the child sees
  // ---------------------------------------------------------------------------

  group('free Play Park', () {
    testWidgets('two games are open and the rest ask for a grown-up', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: GamesHubScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(S.fruitGameTitle), findsOneWidget);
      expect(find.text(S.memoryPairs), findsOneWidget);
      // Every other game carries the padlock word, never a price.
      expect(find.text(S.lockedLabel), findsWidgets);
      expect(find.textContaining('₹'), findsNothing);

      await tester.tap(find.text(S.patternParade));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.askAGrownUp), findsOneWidget);
    });
  });

  group('locked tiles', () {
    Future<void> pumpHome(WidgetTester tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('a locked subject shows a padlock and never a price', (
      tester,
    ) async {
      await pumpHome(tester);

      expect(find.text(S.lockedLabel), findsWidgets);
      expect(find.textContaining('₹'), findsNothing);
      expect(find.text(S.unlockButton), findsNothing);

      // The free subjects and the two free level cards carry no padlock word.
      expect(find.text(S.subjectName(allSubjects.first)), findsOneWidget);
    });

    testWidgets('tapping a locked subject asks for a grown-up', (tester) async {
      await pumpHome(tester);

      final english = allSubjects.firstWhere(
        (subject) => subject.id == 'english',
      );
      await tester.ensureVisible(find.text(S.subjectName(english)));
      await tester.pump();
      await tester.tap(find.text(S.subjectName(english)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.askAGrownUp), findsOneWidget);
    });

    testWidgets('a locked level card asks for a grown-up and stays put', (
      tester,
    ) async {
      await pumpHome(tester);

      await tester.tap(find.text(S.levelLabel(Level.middle)));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text(S.askAGrownUp), findsOneWidget);
      expect(Progress.instance.level, Level.little);
    });
  });

  // ---------------------------------------------------------------------------
  // 4. The grown-ups unlock card
  // ---------------------------------------------------------------------------

  group('unlock card', () {
    Future<void> pumpSettings(WidgetTester tester) async {
      tester.view.physicalSize = const Size(411, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(S.settings).first);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('the unlock card is only on the Settings tab', (tester) async {
      await pumpSettings(tester);
      expect(find.text(S.unlockButton), findsOneWidget);
      expect(find.text(S.restorePurchase), findsOneWidget);
      expect(Progress.instance.unlockOffersSeen, 1);
    });

    testWidgets('buying opens everything and thanks the grown-up', (
      tester,
    ) async {
      final billing = FakeBilling(priceText: '₹199');
      Billing.instance = billing;
      await pumpSettings(tester);

      expect(find.text(S.unlockPrice('₹199')), findsOneWidget);

      await tester.tap(find.widgetWithText(ChunkyButton, S.unlockButton));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(billing.buys, 1);
      expect(Progress.instance.ownsFull, isTrue);
      expect(find.text(S.unlockDone), findsOneWidget);
      // The buttons go away once everything is open.
      expect(find.text(S.unlockButton), findsNothing);
    });

    testWidgets('restore brings an earlier purchase back', (tester) async {
      final billing = FakeBilling(nextRestore: PurchaseOutcome.restored);
      Billing.instance = billing;
      await pumpSettings(tester);

      await tester.tap(find.text(S.restorePurchase));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(billing.restores, 1);
      expect(Progress.instance.ownsFull, isTrue);
      expect(find.text(S.unlockDone), findsOneWidget);
    });

    testWidgets('a missing store is explained gently', (tester) async {
      Billing.instance = FakeBilling(nextBuy: PurchaseOutcome.unavailable);
      await pumpSettings(tester);

      await tester.tap(find.widgetWithText(ChunkyButton, S.unlockButton));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.ownsFull, isFalse);
      expect(find.text(S.unlockUnavailable), findsOneWidget);
    });

    testWidgets('a cancelled purchase changes nothing', (tester) async {
      Billing.instance = FakeBilling(nextBuy: PurchaseOutcome.cancelled);
      await pumpSettings(tester);

      await tester.tap(find.widgetWithText(ChunkyButton, S.unlockButton));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.ownsFull, isFalse);
      expect(find.text(S.unlockUnavailable), findsNothing);
      expect(find.text(S.unlockDone), findsNothing);
    });

    testWidgets('a purchase the store is still working on is explained', (
      tester,
    ) async {
      Billing.instance = FakeBilling(nextBuy: PurchaseOutcome.pending);
      await pumpSettings(tester);

      await tester.tap(find.widgetWithText(ChunkyButton, S.unlockButton));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.ownsFull, isFalse);
      expect(find.text(S.unlockPending), findsOneWidget);
    });

    testWidgets('a restore that finds nothing says so gently', (tester) async {
      Billing.instance = FakeBilling(
        nextRestore: PurchaseOutcome.nothingToRestore,
      );
      await pumpSettings(tester);

      await tester.tap(find.text(S.restorePurchase));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(Progress.instance.ownsFull, isFalse);
      expect(find.text(S.restoreNothing), findsOneWidget);
    });
  });
}
