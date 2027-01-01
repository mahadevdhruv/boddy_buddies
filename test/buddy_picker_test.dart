import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/speech.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/widgets/buddy_picker.dart';
import 'package:body_buddies/widgets/milo.dart';

/// The guide picker must keep offering every friend, on every screen size.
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

  tearDown(() async {
    await Speech.instance.stop();
  });

  /// Opens the picker from a plain button, the way the home, world and
  /// grown-ups screens do. The returned notifier receives the choice.
  Future<ValueNotifier<BuddyCharacter?>> pumpPickerHost(
    WidgetTester tester, {
    Size size = const Size(411, 891),
    double textScale = 1.0,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final chosen = ValueNotifier<BuddyCharacter?>(null);
    addTearDown(chosen.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () async {
                    chosen.value = await showBuddyPicker(context);
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return chosen;
  }

  testWidgets('the picker offers all thirteen friends', (tester) async {
    await pumpPickerHost(tester);

    final buddies = tester.widgetList<Buddy>(find.byType(Buddy)).toList();
    expect(buddies.length, BuddyCharacter.values.length);
    expect(
      buddies.map((b) => b.character).toSet(),
      BuddyCharacter.values.toSet(),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('every friend can be scrolled to and chosen', (tester) async {
    final chosen = await pumpPickerHost(
      tester,
      size: const Size(320, 568),
      textScale: 1.3,
    );
    expect(chosen.value, isNull);

    // The last friend sits at the bottom of the list, so scroll to it.
    final last = BuddyCharacter.values.last;
    final name = find.text(S.buddyName(last));
    await tester.dragUntilVisible(
      name,
      find.byType(SingleChildScrollView),
      const Offset(0, -90),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);

    await tester.tap(name);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The dialog pops with the friend that was tapped.
    expect(chosen.value, last);
    expect(find.byType(Buddy), findsNothing);
  });

  testWidgets('the picker fits a tablet with large text', (tester) async {
    await pumpPickerHost(tester, size: const Size(1024, 1366), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(
      tester.widgetList<Buddy>(find.byType(Buddy)).length,
      BuddyCharacter.values.length,
    );
  });

  testWidgets('tapping the home friend opens the guide picker', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Buddy), findsOneWidget);

    // The badge in the header is the child's way back to the picker.
    await tester.tap(find.byType(Buddy));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(S.buddyPickerTitle), findsOneWidget);
    // The home badge stays behind the dialog, so there is one extra friend.
    final buddies = tester.widgetList<Buddy>(find.byType(Buddy));
    expect(buddies.length, BuddyCharacter.values.length + 1);
    expect(
      buddies.map((b) => b.character).toSet(),
      BuddyCharacter.values.toSet(),
    );
    expect(tester.takeException(), isNull);
  });
}
