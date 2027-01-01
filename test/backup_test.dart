import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/backup.dart';
import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';

/// Checks the local backup file: what it holds, what it refuses and how it
/// puts progress back.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
    folder = await Directory.systemTemp.createTemp('milo_backup_');
  });

  tearDown(() async {
    if (await folder.exists()) await folder.delete(recursive: true);
  });

  Future<void> seedPhone() async {
    SharedPreferences.setMockInitialValues({
      'home_buddy': 'Milo',
      'level': 'middle',
      'stars_maths': 12,
      'stars_science': 3,
      'bonus_stars': 4,
      'read_items': ['little-poem-moon', 'little-story-ball'],
      'season_activities': ['little-spring-1'],
      'voice_on': false,
      'not_ours': 'leave me alone',
    });
    await Progress.instance.load();
  }

  test('the payload names the app and holds only our own values', () async {
    await seedPhone();

    final payload = Backup.instance.payload(now: DateTime.utc(2026, 11, 6, 9));
    expect(payload['format'], Backup.format);
    expect(payload['app'], Backup.appId);
    expect(payload['exportedAt'], '2026-11-06T09:00:00.000Z');

    final values = payload['values'] as Map<String, Object?>;
    expect(values['stars_maths'], 12);
    expect(values['level'], 'middle');
    expect(values['read_items'], ['little-poem-moon', 'little-story-ball']);
    expect(values.containsKey('not_ours'), isFalse);
    expect(values.containsKey('voice_on'), isTrue);
  });

  test('save then restore brings stars, ticks and settings back', () async {
    await seedPhone();
    final saved = await Backup.instance.save(folder: folder);
    expect(saved.outcome, BackupOutcome.saved);
    expect(await File(saved.path!).exists(), isTrue);

    // A different phone: more stars, another level and no ticks.
    SharedPreferences.setMockInitialValues({
      'stars_maths': 100,
      'bonus_stars': 99,
      'level': 'big',
      'read_items': ['some-other-story'],
      'voice_on': true,
    });
    await Progress.instance.load();
    expect(Progress.instance.starsFor('maths'), 100);

    final restored = await Backup.instance.restore(folder: folder);
    expect(restored.outcome, BackupOutcome.restored);
    expect(restored.keyCount, greaterThan(0));
    expect(Progress.instance.starsFor('maths'), 12);
    expect(Progress.instance.starsFor('science'), 3);
    expect(Progress.instance.bonusStars, 4);
    expect(Progress.instance.level, Level.middle);
    expect(Progress.instance.voiceOn, isFalse);
    expect(Progress.instance.isRead('little-poem-moon'), isTrue);
    expect(Progress.instance.isRead('some-other-story'), isFalse);
    expect(Progress.instance.isActivityDone('little-spring-1'), isTrue);
  });

  test('a missing file is reported and changes nothing', () async {
    await seedPhone();

    final result = await Backup.instance.restore(folder: folder);
    expect(result.outcome, BackupOutcome.missing);
    expect(Progress.instance.starsFor('maths'), 12);
  });

  test('a file from another app is refused', () async {
    await seedPhone();
    final file = await Backup.instance.fileIn(folder);
    await file.writeAsString(
      jsonEncode({
        'format': 1,
        'app': 'another-app',
        'values': {'stars_maths': 999},
      }),
    );

    final result = await Backup.instance.restore(folder: folder);
    expect(result.outcome, BackupOutcome.invalid);
    expect(Progress.instance.starsFor('maths'), 12);
  });

  test('a value the phone cannot store is refused whole', () async {
    await seedPhone();
    final file = await Backup.instance.fileIn(folder);
    await file.writeAsString(
      jsonEncode({
        'format': 1,
        'app': Backup.appId,
        'values': {
          'stars_maths': 999,
          'level': {'nested': true},
        },
      }),
    );

    final result = await Backup.instance.restore(folder: folder);
    expect(result.outcome, BackupOutcome.invalid);
    // Even the valid star value before the bad one is not written.
    expect(Progress.instance.starsFor('maths'), 12);
  });

  test('an empty backup does not wipe the phone', () async {
    await seedPhone();
    final file = await Backup.instance.fileIn(folder);
    await file.writeAsString(
      jsonEncode({'format': 1, 'app': Backup.appId, 'values': {}}),
    );

    final result = await Backup.instance.restore(folder: folder);
    expect(result.outcome, BackupOutcome.invalid);
    expect(Progress.instance.starsFor('maths'), 12);
  });

  test('unknown keys in a good file are ignored', () async {
    await seedPhone();
    final file = await Backup.instance.fileIn(folder);
    await file.writeAsString(
      jsonEncode({
        'format': 1,
        'app': Backup.appId,
        'values': {'stars_maths': 21, 'stranger': 'hello'},
      }),
    );

    final result = await Backup.instance.restore(folder: folder);
    expect(result.outcome, BackupOutcome.restored);
    expect(Progress.instance.starsFor('maths'), 21);

    final prefs = await SharedPreferences.getInstance();
    // The phone's own unrelated key is left alone, and the file's unknown key
    // is not written.
    expect(prefs.getString('not_ours'), 'leave me alone');
    expect(prefs.getString('stranger'), isNull);
  });
}
