import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';

/// Checks the parent gate and the daily time limit from the child's side.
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

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the parent gate opens the dashboard with the right answer', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Grown-ups'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Grown-ups only'), findsOneWidget);

    final question = tester.widget<Text>(find.textContaining('What is ')).data!;
    final match = RegExp(r'What is (\d+) × (\d+)\?').firstMatch(question)!;
    final answer = int.parse(match.group(1)!) * int.parse(match.group(2)!);

    await tester.tap(find.widgetWithText(OutlinedButton, '$answer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Progress and settings'), findsOneWidget);
  });

  testWidgets('a wrong parent answer keeps the gate closed', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Grown-ups'));
    await tester.pump(const Duration(milliseconds: 300));

    final question = tester.widget<Text>(find.textContaining('What is ')).data!;
    final match = RegExp(r'What is (\d+) × (\d+)\?').firstMatch(question)!;
    final answer = int.parse(match.group(1)!) * int.parse(match.group(2)!);

    // Find a button whose number is not the answer. Only the dialog's answer
    // buttons are checked, because the home screen has other buttons behind it.
    final buttons = tester.widgetList<OutlinedButton>(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(OutlinedButton),
      ),
    );
    final wrong = buttons
        .map((button) => (button.child as Text).data!)
        .firstWhere((label) => int.parse(label) != answer);
    await tester.tap(find.widgetWithText(OutlinedButton, wrong));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('That is not right. Please try again.'), findsOneWidget);
    expect(find.text('Progress and settings'), findsNothing);
  });

  testWidgets('the Progress tab shows this week stars and answers', (
    tester,
  ) async {
    await Progress.instance.addStars('maths', 4);
    await Progress.instance.addBonusStars(2);
    await Progress.instance.recordSession(
      subjectId: 'maths',
      seconds: 90,
      answered: 7,
    );

    await pumpHome(tester);
    await tester.tap(find.byTooltip('Grown-ups'));
    await tester.pump(const Duration(milliseconds: 300));

    final question = tester.widget<Text>(find.textContaining('What is ')).data!;
    final match = RegExp(r'What is (\d+) × (\d+)\?').firstMatch(question)!;
    final answer = int.parse(match.group(1)!) * int.parse(match.group(2)!);
    await tester.tap(find.widgetWithText(OutlinedButton, '$answer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(
      find.text('This week'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('7 answered'), findsOneWidget);
    expect(find.text('1 of 7'), findsOneWidget);
  });

  testWidgets('the Settings tab offers a local backup', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.scrollUntilVisible(
      find.text('Save a backup'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Save a backup'), findsOneWidget);
    expect(find.text('Restore a backup'), findsOneWidget);
    expect(
      find.textContaining('The file never leaves the phone.'),
      findsOneWidget,
    );
  });

  testWidgets('the time-up banner blocks a subject', (tester) async {
    await Progress.instance.setDailyLimitMinutes(15);
    await Progress.instance.addPlaySeconds(15 * 60);

    await pumpHome(tester);
    expect(
      find.text('Time for a break! Milo will see you tomorrow.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Maths'));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('used all your play time'), findsOneWidget);
    // Still on the home screen, not inside a session.
    expect(find.text('Question 1 of 7'), findsNothing);
  });
}
