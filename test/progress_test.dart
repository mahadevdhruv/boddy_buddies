import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';

/// Checks the saved progress, daily limits and weak topic tracking.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
  });

  test('daily limit blocks play and extra minutes help', () async {
    await Progress.instance.setDailyLimitMinutes(15);
    expect(Progress.instance.timeIsUp, isFalse);

    await Progress.instance.addPlaySeconds(14 * 60);
    expect(Progress.instance.timeIsUp, isFalse);

    await Progress.instance.addPlaySeconds(60);
    expect(Progress.instance.timeIsUp, isTrue);

    await Progress.instance.addExtraMinutes(10);
    expect(Progress.instance.timeIsUp, isFalse);
    expect(Progress.instance.todayExtraMinutes, 10);
  });

  test('no limit means play is never blocked', () async {
    await Progress.instance.addPlaySeconds(60 * 60 * 5);
    expect(Progress.instance.timeIsUp, isFalse);
    expect(Progress.instance.todayLimitSeconds, 0);
  });

  test('sessions, time and accuracy are saved per subject', () async {
    await Progress.instance.recordSession(
      subjectId: 'maths',
      seconds: 120,
      answered: 7,
    );
    await Progress.instance.recordSession(
      subjectId: 'maths',
      seconds: 60,
      answered: 3,
    );

    expect(Progress.instance.sessionsFor('maths'), 2);
    expect(Progress.instance.secondsFor('maths'), 180);
    expect(Progress.instance.answeredFor('maths'), 10);
    expect(Progress.instance.todaySeconds, 180);
    expect(Progress.instance.accuracyFor('maths'), 1.0);
    expect(Progress.instance.accuracyFor('english'), isNull);

    await Progress.instance.recordMiss('maths', 'Adding numbers');
    expect(Progress.instance.missesFor('maths'), 1);
    expect(Progress.instance.accuracyFor('maths'), closeTo(10 / 11, 0.001));
  });

  test('weak topics are grouped and sorted', () async {
    await Progress.instance.recordMiss('maths', 'Adding numbers');
    await Progress.instance.recordMiss('maths', 'Adding numbers');
    await Progress.instance.recordMiss('english', 'Spelling');

    final weak = Progress.instance.weakTopics();
    expect(weak.length, 2);
    expect(weak.first.topic, 'Adding numbers');
    expect(weak.first.misses, 2);
    expect(weak.first.subjectId, 'maths');
  });

  test('stars add up and can be cleared', () async {
    await Progress.instance.addStars('maths', 5);
    await Progress.instance.addStars('maths', 2);
    await Progress.instance.addStars('english', 3);

    expect(Progress.instance.starsFor('maths'), 7);
    expect(Progress.instance.totalStars(['maths', 'english']), 10);

    await Progress.instance.resetStars(['maths', 'english']);
    expect(Progress.instance.totalStars(['maths', 'english']), 0);
  });

  test('clearing learning history keeps stars', () async {
    await Progress.instance.addStars('maths', 4);
    await Progress.instance.recordSession(
      subjectId: 'maths',
      seconds: 90,
      answered: 7,
    );
    await Progress.instance.recordMiss('maths', 'Counting');

    await Progress.instance.resetStats();

    expect(Progress.instance.sessionsFor('maths'), 0);
    expect(Progress.instance.secondsFor('maths'), 0);
    expect(Progress.instance.todaySeconds, 0);
    expect(Progress.instance.weakTopics(), isEmpty);
    expect(Progress.instance.starsFor('maths'), 4);
  });

  test('last seven days ends with today', () async {
    await Progress.instance.addPlaySeconds(90);
    final days = Progress.instance.lastSevenDays();
    expect(days.length, 7);
    expect(days.last.seconds, 90);
  });

  test('the weekly report counts stars and answers per day', () async {
    await Progress.instance.addStars('maths', 4);
    await Progress.instance.addBonusStars(2);
    await Progress.instance.recordSession(
      subjectId: 'maths',
      seconds: 90,
      answered: 7,
    );

    final report = Progress.instance.weekReport();
    expect(report.days, hasLength(7));
    expect(report.days.last.stars, 6);
    expect(report.days.last.answered, 7);
    expect(report.days.last.seconds, 90);
    expect(report.days.last.isActive, isTrue);
    expect(report.stars, 6);
    expect(report.answered, 7);
    expect(report.seconds, 90);
    expect(report.activeDays, 1);
    expect(report.hasData, isTrue);
    expect(report.bestDay?.answered, 7);
    expect(report.days.take(6).every((day) => !day.isActive), isTrue);
  });

  test('the weekly report starts empty on a new phone', () {
    final report = Progress.instance.weekReport();
    expect(report.hasData, isFalse);
    expect(report.stars, 0);
    expect(report.answered, 0);
    expect(report.bestDay, isNull);
  });

  test('the level is saved and loaded again', () async {
    await Progress.instance.setLevel(Level.big);
    expect(Progress.instance.level, Level.big);

    await Progress.instance.load();
    expect(Progress.instance.level, Level.big);
  });

  test('bonus stars count towards totals and stickers', () async {
    await Progress.instance.addStars('maths', 2);
    await Progress.instance.addBonusStars(4);

    expect(Progress.instance.bonusStars, 4);
    expect(Progress.instance.totalStars(['maths']), 6);
    expect(Progress.instance.stickerCount, 1);
  });

  test('the best streak only ever grows', () async {
    await Progress.instance.recordStreak(3);
    expect(Progress.instance.bestStreak, 3);

    await Progress.instance.recordStreak(2);
    expect(Progress.instance.bestStreak, 3);

    await Progress.instance.recordStreak(5);
    expect(Progress.instance.bestStreak, 5);
  });

  test('teaching Milo and fruit games are counted', () async {
    await Progress.instance.addTaughtGuide(2);
    await Progress.instance.addTaughtGuide(1);
    await Progress.instance.recordGame();
    await Progress.instance.recordGame();

    expect(Progress.instance.taughtGuide, 3);
    expect(Progress.instance.gamesPlayed, 2);
  });

  test('outfits start empty, unlock in order and are remembered', () async {
    expect(Progress.instance.miloOutfit, MiloOutfit.none);
    for (var i = 1; i < MiloOutfit.values.length; i++) {
      expect(
        MiloOutfit.values[i].requiredStars,
        greaterThan(MiloOutfit.values[i - 1].requiredStars),
      );
    }

    await Progress.instance.setMiloOutfit(MiloOutfit.crown);
    expect(Progress.instance.miloOutfit, MiloOutfit.crown);

    await Progress.instance.load();
    expect(Progress.instance.miloOutfit, MiloOutfit.crown);
  });

  test(
    'clearing history clears streak and play counters but keeps bonus',
    () async {
      await Progress.instance.recordStreak(4);
      await Progress.instance.addTaughtGuide(3);
      await Progress.instance.recordGame();
      await Progress.instance.addBonusStars(2);

      await Progress.instance.resetStats();

      expect(Progress.instance.bestStreak, 0);
      expect(Progress.instance.taughtGuide, 0);
      expect(Progress.instance.gamesPlayed, 0);
      expect(Progress.instance.bonusStars, 2);
    },
  );

  test('clearing stars removes bonus stars and the outfit', () async {
    await Progress.instance.addStars('maths', 5);
    await Progress.instance.addBonusStars(3);
    await Progress.instance.setMiloOutfit(MiloOutfit.cap);

    await Progress.instance.resetStars(['maths']);

    expect(Progress.instance.bonusStars, 0);
    expect(Progress.instance.miloOutfit, MiloOutfit.none);
    expect(Progress.instance.totalStars(['maths']), 0);
  });
}
