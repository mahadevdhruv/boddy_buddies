import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'progress.dart';

/// How a backup or a restore ended, so the screen can say the right thing.
enum BackupOutcome { saved, restored, missing, invalid, failed }

/// What happened, and where the file is when there is one.
class BackupResult {
  const BackupResult(this.outcome, {this.path, this.keyCount = 0});

  final BackupOutcome outcome;
  final String? path;

  /// How many saved values a restore wrote.
  final int keyCount;

  bool get ok =>
      outcome == BackupOutcome.saved || outcome == BackupOutcome.restored;
}

/// Writes and reads one small JSON file in the app's documents folder.
///
/// The file stays on the phone: there is no share sheet, no upload and no
/// network call. It holds only the app's own preferences, so a restore cannot
/// change anything outside Milo's Learning Club.
class Backup {
  Backup._();

  static final Backup instance = Backup._();

  /// Bumped only when the shape of the file changes.
  static const int format = 1;

  /// Identifies the file as ours before anything is written back.
  static const String appId = 'milos-learning-club';

  /// The name a grown-up sees in the app's documents folder.
  static const String fileName = 'milo-progress.json';

  /// The object written to disk. Pure, so tests need no real file.
  Map<String, Object?> payload({DateTime? now}) => {
    'format': format,
    'app': appId,
    'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
    'values': Progress.instance.snapshot(),
  };

  /// The backup file, in [folder] when a test gives one.
  Future<File> fileIn([Directory? folder]) async {
    final dir = folder ?? await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}$fileName');
  }

  /// Saves everything the app remembers. Never throws: a full disk or a
  /// missing folder comes back as [BackupOutcome.failed].
  Future<BackupResult> save({DateTime? now, Directory? folder}) async {
    try {
      final file = await fileIn(folder);
      await file.parent.create(recursive: true);
      final text = const JsonEncoder.withIndent('  ')
          .convert(payload(now: now));
      await file.writeAsString(text, flush: true);
      return BackupResult(BackupOutcome.saved, path: file.path);
    } catch (_) {
      return const BackupResult(BackupOutcome.failed);
    }
  }

  /// Reads the file back and replaces the saved progress with it.
  ///
  /// A missing file, a file from another app or a value that cannot be
  /// stored leaves the current progress untouched and says why.
  Future<BackupResult> restore({Directory? folder}) async {
    File? file;
    try {
      file = await fileIn(folder);
      if (!await file.exists()) {
        return BackupResult(BackupOutcome.missing, path: file.path);
      }
      final decoded = jsonDecode(await file.readAsString());
      final values = _readValues(decoded);
      if (values == null) {
        return BackupResult(BackupOutcome.invalid, path: file.path);
      }
      await Progress.instance.restore(values);
      return BackupResult(
        BackupOutcome.restored,
        path: file.path,
        keyCount: values.length,
      );
    } catch (_) {
      return BackupResult(BackupOutcome.failed, path: file?.path);
    }
  }

  /// Checks the decoded file and returns only the values the app can store.
  /// Returns null when the file is not one of ours or has an unsafe value.
  Map<String, Object?>? _readValues(Object? decoded) {
    if (decoded is! Map) return null;
    if (decoded['format'] != format || decoded['app'] != appId) return null;
    final raw = decoded['values'];
    if (raw is! Map) return null;

    final values = <String, Object?>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      if (key is! String || !Progress.ownsKey(key)) continue;
      final value = _clean(entry.value);
      if (value == null) return null;
      values[key] = value;
    }
    // An empty file would wipe the phone for no reason.
    if (values.isEmpty) return null;
    return values;
  }

  /// A value shared_preferences can hold, or null when the type is not allowed.
  Object? _clean(Object? value) {
    if (value is String || value is bool || value is int || value is double) {
      return value;
    }
    if (value is List && value.every((item) => item is String)) {
      return value.cast<String>().toList();
    }
    return null;
  }
}
