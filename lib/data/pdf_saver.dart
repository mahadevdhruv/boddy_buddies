import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// How a "Save as PDF" request ended.
enum PdfSaveOutcome { saved, cancelled, failed }

/// Saves a finished PDF wherever the grown-up chooses.
///
/// Android opens its own file picker (`ACTION_CREATE_DOCUMENT`), so the sheet
/// lands in a folder the grown-up can find later. Nothing leaves the phone,
/// no permission is needed and no new package is used. The picker itself lives
/// in `android/.../MainActivity.kt`; this is the Dart side of that channel.
///
/// Every failure is soft: the caller shows a message and the printed route is
/// still available.
class PdfSaver {
  PdfSaver._();

  static const MethodChannel channel = MethodChannel('milo/pdf');

  /// Android only, because the app only ships for Android.
  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Asks the phone where to put [bytes] and writes them there.
  ///
  /// Returns [PdfSaveOutcome.cancelled] when the grown-up backs out of the
  /// picker, so the screen can stay quiet instead of claiming a failure.
  static Future<PdfSaveOutcome> save(
    Uint8List bytes,
    String name, {
    MethodChannel? channel,
  }) async {
    if (!isSupported) return PdfSaveOutcome.failed;
    try {
      final saved = await (channel ?? PdfSaver.channel).invokeMethod<String>(
        'savePdf',
        {'bytes': bytes, 'name': name},
      );
      return saved == null ? PdfSaveOutcome.cancelled : PdfSaveOutcome.saved;
    } catch (_) {
      return PdfSaveOutcome.failed;
    }
  }
}
