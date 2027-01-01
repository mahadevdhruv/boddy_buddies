import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/session_screen.dart';

/// Checks the maths helpers: a spoken number line and a ten-frame.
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

  Subject subject(String id) => allSubjects.firstWhere((s) => s.id == id);

  Question countingQuestion() => Question(
    prompt: 'How many apples?',
    options: const [Option('3'), Option('4'), Option('5')],
    answer: 0,
    visual: '🍎🍎🍎',
  );

  Future<void> pumpLesson(
    WidgetTester tester, {
    required String subjectId,
  }) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: SessionScreen(
          subject: subject(subjectId),
          level: Level.middle,
          questions: [countingQuestion()],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('maths lessons offer the tools, other subjects do not', (
    tester,
  ) async {
    await pumpLesson(tester, subjectId: 'maths');
    expect(find.byTooltip('Open maths tools'), findsOneWidget);

    await pumpLesson(tester, subjectId: 'english');
    expect(find.byTooltip('Open maths tools'), findsNothing);
  });

  testWidgets('the number line speaks the tapped number', (tester) async {
    await pumpLesson(tester, subjectId: 'maths');
    await tester.tap(find.byTooltip('Open maths tools'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Maths tools'), findsOneWidget);
    expect(find.text('Number line'), findsOneWidget);
    expect(find.text('Counters'), findsOneWidget);

    // Little counts to ten; this is a Middle lesson, so twenty is shown.
    expect(find.byKey(const ValueKey('number-20')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('number-3')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('7'), findsWidgets);
  });

  testWidgets('tapping a counter fills it and speaks the count', (
    tester,
  ) async {
    await pumpLesson(tester, subjectId: 'maths');
    await tester.tap(find.byTooltip('Open maths tools'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('0 counted'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('counter-0')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('1 counted'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('counter-1')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('2 counted'), findsOneWidget);

    // Tapping a filled counter empties it again.
    await tester.tap(find.byKey(const ValueKey('counter-0')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('1 counted'), findsOneWidget);

    await tester.tap(find.text('Clear'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('0 counted'), findsOneWidget);
  });
}
