import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/speech.dart';
import 'package:body_buddies/widgets/buddy/buddy_body.dart';
import 'package:body_buddies/widgets/buddy/buddy_head.dart';
import 'package:body_buddies/widgets/buddy/buddy_palette.dart';
import 'package:body_buddies/widgets/buddy/buddy_pose.dart';
import 'package:body_buddies/widgets/milo.dart';

/// The full-body art must draw every friend, arrive, talk and stay still in
/// calm mode. These tests read the painter's pose instead of looking at pixels,
/// so they stay fast and do not need golden files.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
    await Progress.instance.setCalmMode(false);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  tearDown(() async {
    // The shared voice starts a safety timer; stop it so no test ends with a
    // pending timer.
    await Speech.instance.stop();
  });

  Widget host(Widget child, {double textScale = 1.0}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: child,
          ),
        ),
      ),
    );
  }

  /// The pose the buddy is painting right now.
  BuddyPose poseOf(WidgetTester tester) {
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    )) {
      final painter = paint.painter;
      if (painter is BuddyBodyPainter) return painter.pose;
      if (painter is BuddyHeadPainter) return painter.pose;
    }
    fail('No buddy painter was found in the tree.');
  }

  CustomPainter? painterFor(WidgetTester tester, BuddyCharacter character) {
    for (final paint in tester.widgetList<CustomPaint>(
      find.byType(CustomPaint),
    )) {
      final painter = paint.painter;
      if (painter is BuddyBodyPainter && painter.character == character) {
        return painter;
      }
      if (painter is BuddyHeadPainter && painter.character == character) {
        return painter;
      }
    }
    return null;
  }

  testWidgets('every friend draws at every size without an error', (
    tester,
  ) async {
    for (final character in BuddyCharacter.values) {
      for (final size in [40.0, 58.0, 82.0, 104.0, 160.0]) {
        await tester.pumpWidget(host(Buddy(character: character, size: size)));
        // A couple of frames so the entrance and breathing both paint.
        await tester.pump(const Duration(milliseconds: 120));
        await tester.pump(const Duration(milliseconds: 120));
        expect(tester.takeException(), isNull, reason: '$character at $size');
        final box = tester.getSize(find.byType(Buddy));
        expect(box.width, size);
        // Full bodies are taller than they are wide; portraits are square.
        final full = size >= 72;
        expect(
          box.height,
          full ? closeTo(size * buddyAspect, 0.01) : size,
          reason: '$character at $size',
        );
        expect(
          painterFor(tester, character),
          full ? isA<BuddyBodyPainter>() : isA<BuddyHeadPainter>(),
          reason: '$character at $size',
        );
      }
    }
  });

  testWidgets('the body style can be forced at a small size', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Buddy(size: 48, body: BuddyBody.full)),
      ),
    );
    expect(tester.getSize(find.byType(Buddy)).height, closeTo(48 * 1.24, 0.01));
    expect(painterFor(tester, BuddyCharacter.milo), isA<BuddyBodyPainter>());
  });

  testWidgets('a portrait style is used even when the size is large', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Buddy(size: 140, body: BuddyBody.portrait)),
      ),
    );
    expect(tester.getSize(find.byType(Buddy)).height, 140);
    expect(painterFor(tester, BuddyCharacter.milo), isA<BuddyHeadPainter>());
  });

  testWidgets('the entrance rises into place and finishes', (tester) async {
    await tester.pumpWidget(host(const Buddy(size: 120)));
    final first = poseOf(tester);
    expect(first.entrance, lessThan(1));
    expect(first.opacity, lessThan(1));

    await tester.pump(const Duration(milliseconds: 500));
    final middle = poseOf(tester);
    expect(middle.entrance, greaterThan(first.entrance));

    await tester.pump(const Duration(milliseconds: 700));
    final done = poseOf(tester);
    expect(done.entrance, 1);
    expect(done.opacity, 1);
  });

  testWidgets('only the friend whose voice is playing moves its mouth', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Buddy(character: BuddyCharacter.milo, size: 100),
            Buddy(character: BuddyCharacter.lulu, size: 100),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1000));

    await Speech.instance.speakAs(BuddyCharacter.lulu, 'Hello there');
    await tester.pump(const Duration(milliseconds: 120));

    final milo = painterFor(tester, BuddyCharacter.milo);
    final lulu = painterFor(tester, BuddyCharacter.lulu);
    expect(milo, isNotNull);
    expect(lulu, isNotNull);
    expect((milo! as BuddyBodyPainter).pose.talking, isFalse);
    expect((lulu! as BuddyBodyPainter).pose.talking, isTrue);
    expect((lulu as BuddyBodyPainter).pose.mouthOpen, greaterThan(0));

    await Speech.instance.stop();
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      (painterFor(tester, BuddyCharacter.lulu)! as BuddyBodyPainter)
          .pose
          .talking,
      isFalse,
    );
  });

  testWidgets('calm mode keeps the friend still but still shows the mouth', (
    tester,
  ) async {
    await Progress.instance.setCalmMode(true);
    await tester.pumpWidget(host(const Buddy(size: 120)));
    await tester.pump(const Duration(milliseconds: 400));

    final still = poseOf(tester);
    expect(still.entrance, 1);
    expect(still.opacity, 1);
    expect(still.bob, 0);
    expect(still.hop, 0);
    expect(still.lean, 0);
    expect(still.headTilt, 0);
    expect(still.blink, 0);
    expect(still.tailWag, 0);
    expect(still.step, 0);

    await Speech.instance.speakAs(BuddyCharacter.milo, 'A calm hello');
    await tester.pump(const Duration(milliseconds: 90));
    final talking = poseOf(tester);
    expect(talking.talking, isTrue);
    expect(talking.mouthOpen, greaterThan(0));
    expect(talking.mouthOpen, lessThanOrEqualTo(0.35));
    // The body still does not move.
    expect(talking.bob, 0);
    expect(talking.lean, 0);
    expect(talking.step, 0);

    await Speech.instance.stop();
    await Progress.instance.setCalmMode(false);
  });

  testWidgets('a cheerful mood hops, and calm mode stops the hop', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.happy, size: 110)),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(poseOf(tester).hop, 0);

    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.cheering, size: 110)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(poseOf(tester).hop, greaterThan(0));

    // A gentle retry is not a celebration, so it does not hop.
    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.happy, size: 110)),
    );
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.encouraging, size: 110)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(poseOf(tester).hop, 0);

    await Progress.instance.setCalmMode(true);
    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.happy, size: 110)),
    );
    await tester.pumpWidget(
      host(const Buddy(mood: BuddyMood.cheering, size: 110)),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(poseOf(tester).hop, 0);

    await Progress.instance.setCalmMode(false);
  });

  testWidgets('every mood paints a full body and a portrait', (tester) async {
    for (final mood in BuddyMood.values) {
      await tester.pumpWidget(host(Buddy(mood: mood, size: 120)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: 'body ${mood.name}');

      await tester.pumpWidget(host(Buddy(mood: mood, size: 56)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: 'portrait ${mood.name}');
    }
  });

  testWidgets('every friend has its own palette', (tester) async {
    // A quick guard that a new character cannot be added without a palette.
    expect(BuddyCharacter.values.length, 13);
    final seen = <Color>{};
    for (final character in BuddyCharacter.values) {
      await tester.pumpWidget(host(Buddy(character: character, size: 96)));
      final painter = painterFor(tester, character);
      expect(painter, isA<BuddyBodyPainter>());
      expect(tester.takeException(), isNull, reason: character.name);
      seen.add(BuddyPalette.of(character).fur);
    }
    expect(seen.length, greaterThan(8));
  });

  testWidgets('Milo can wear every outfit as a full body', (tester) async {
    for (final outfit in MiloOutfit.values) {
      await tester.pumpWidget(host(Buddy(size: 120, outfit: outfit)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(tester.takeException(), isNull, reason: outfit.name);
      final painter = painterFor(tester, BuddyCharacter.milo);
      expect(painter, isA<BuddyBodyPainter>());
      expect((painter! as BuddyBodyPainter).outfit, outfit);
    }
  });

  testWidgets('a big text scale does not change the art box', (tester) async {
    await tester.pumpWidget(host(const Buddy(size: 120), textScale: 2.0));
    expect(tester.getSize(find.byType(Buddy)), const Size(120, 120 * 1.24));
    expect(tester.takeException(), isNull);
  });
}
