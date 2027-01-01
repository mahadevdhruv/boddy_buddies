import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/questions/seasonal.dart';
import 'package:body_buddies/data/seasons.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/screens/season_screen.dart';

/// Checks the seasonal quiz, the home activities and their saved ticks.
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

  group('the season follows the phone date', () {
    test('every month maps to one season', () {
      const expected = {
        1: Season.winter,
        2: Season.winter,
        3: Season.spring,
        4: Season.spring,
        5: Season.summer,
        6: Season.summer,
        7: Season.monsoon,
        8: Season.monsoon,
        9: Season.monsoon,
        10: Season.autumn,
        11: Season.autumn,
        12: Season.winter,
      };
      for (final entry in expected.entries) {
        expect(
          Season.forDate(DateTime(2026, entry.key, 15)),
          entry.value,
          reason: 'month ${entry.key}',
        );
      }
    });

    test('there are five seasons, each with its own ideas', () {
      expect(
        allSeasons.map((info) => info.season).toSet(),
        Season.values.toSet(),
      );
      final ids = <String>{};
      for (final info in allSeasons) {
        expect(info.activities, hasLength(6), reason: info.englishName);
        for (final activity in info.activities) {
          expect(ids.add(activity.id), isTrue, reason: activity.id);
          expect(activity.english.trim(), isNotEmpty);
          expect(activity.gujarati.trim(), isNotEmpty);
          expect(activity.gujarati, isNot(activity.english));
        }
      }
    });
  });

  group('the seasonal quiz', () {
    test('is bonus only and has seven questions for every season', () {
      for (final info in allSeasons) {
        final subject = info.quizSubject;
        expect(subject.bonusOnly, isTrue);
        expect(subject.id, 'seasonal');
        final questions = subject.build(Progress.instance.level);
        expect(questions, hasLength(7), reason: info.englishName);
        expect(
          questions.map((q) => q.prompt).toSet(),
          hasLength(7),
          reason: info.englishName,
        );
      }
    });

    test('every question points at a real option', () {
      for (final season in Season.values) {
        for (final question in seasonalQuestions(season)) {
          expect(question.options, isNotEmpty);
          expect(
            question.answer,
            inInclusiveRange(0, question.options.length - 1),
          );
        }
      }
    });

    test('the subject name is translated', () {
      final subject = allSeasons.first.quizSubject;
      expect(Strings(AppLanguage.english).subjectName(subject), isNotEmpty);
      expect(
        Strings(AppLanguage.gujarati).subjectName(subject),
        isNot(Strings(AppLanguage.english).subjectName(subject)),
      );
    });
  });

  group('home activities', () {
    test('a tick is saved and can be taken back', () async {
      const id = 'spring-seed';
      expect(Progress.instance.isActivityDone(id), isFalse);
      expect(Progress.instance.doneActivityCount, 0);

      expect(await Progress.instance.toggleActivity(id), isTrue);
      expect(Progress.instance.isActivityDone(id), isTrue);
      expect(Progress.instance.doneActivityCount, 1);

      expect(await Progress.instance.toggleActivity(id), isFalse);
      expect(Progress.instance.isActivityDone(id), isFalse);
      expect(Progress.instance.doneActivityCount, 0);
    });

    testWidgets('the season screen shows the quiz and the ideas', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final spring = seasonInfo(Season.spring);
      await tester.pumpWidget(
        const MaterialApp(home: SeasonScreen(season: Season.spring)),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text(Strings(AppLanguage.english).seasonQuizButton),
        findsOneWidget,
      );
      expect(find.text(spring.activities.first.english), findsOneWidget);

      await tester.tap(find.text(spring.activities.first.english));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        Progress.instance.isActivityDone(spring.activities.first.id),
        isTrue,
      );

      await tester.scrollUntilVisible(
        find.text(spring.activities.last.english),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(spring.activities.last.english), findsOneWidget);
    });
  });
}
