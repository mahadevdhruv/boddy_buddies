import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/pdf_saver.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/speech.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/parent_screen.dart';

/// Checks the printed-sheet flow, the "Save as PDF" channel and the storyteller
/// voice picker.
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

  group('save as PDF', () {
    final bytes = Uint8List.fromList([1, 2, 3, 4]);

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
    });

    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PdfSaver.channel, null);
    });

    test('the file picker reports a saved file', () async {
      MethodCall? seen;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PdfSaver.channel, (call) async {
            seen = call;
            return 'milo.pdf';
          });

      final outcome = await PdfSaver.save(bytes, 'milo.pdf');

      expect(outcome, PdfSaveOutcome.saved);
      expect(seen?.method, 'savePdf');
      expect(seen?.arguments, {'bytes': bytes, 'name': 'milo.pdf'});
    });

    test('backing out of the picker is a quiet cancel', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PdfSaver.channel, (call) async => null);

      expect(await PdfSaver.save(bytes, 'milo.pdf'), PdfSaveOutcome.cancelled);
    });

    test('a platform failure is reported, never thrown', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            PdfSaver.channel,
            (call) async => throw PlatformException(code: 'write_failed'),
          );

      expect(await PdfSaver.save(bytes, 'milo.pdf'), PdfSaveOutcome.failed);
    });

    test('another platform simply says it cannot save', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      var called = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PdfSaver.channel, (call) async {
            called = true;
            return 'x.pdf';
          });

      expect(await PdfSaver.save(bytes, 'milo.pdf'), PdfSaveOutcome.failed);
      expect(called, isFalse);
    });
  });

  group('worksheet wording', () {
    test('the button and the print line name the subject', () {
      final english = allSubjects.firstWhere(
        (subject) => subject.id == 'english',
      );
      for (final language in AppLanguage.values) {
        final strings = Strings(language);
        expect(
          strings.printSubjectWorksheet(english),
          contains(strings.subjectName(english)),
        );
        expect(
          strings.willPrintSheet(english, Level.middle),
          contains(strings.subjectName(english)),
        );
        expect(
          strings.willPrintSheet(english, Level.middle),
          contains(strings.levelLabel(Level.middle)),
        );
      }
    });
  });

  group('storyteller voices', () {
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            call,
          ) async {
            if (call.method == 'getVoices') {
              return [
                {
                  'name': 'en-us-x-sfg-local',
                  'locale': 'en-US',
                  'quality': 'normal',
                  'latency': 'normal',
                  'network_required': '0',
                },
                {
                  'name': 'en-gb-x-rjs-local',
                  'locale': 'en-GB',
                  'quality': 'high',
                  'latency': 'low',
                  'network_required': '0',
                },
                {
                  'name': 'en-us-x-tpd-network',
                  'locale': 'en-US',
                  'quality': 'very high',
                  'latency': 'very low',
                  'network_required': '1',
                },
                {
                  'name': 'fr-fr-x-frd-local',
                  'locale': 'fr-FR',
                  'quality': 'high',
                  'latency': 'low',
                  'network_required': '0',
                },
              ];
            }
            return 1;
          });
    });

    test('only offline voices for the language, best first', () async {
      final voices = await Speech.instance.offlineVoices(
        AppLanguage.english,
        refresh: true,
      );

      expect(voices.map((voice) => voice.name), [
        'en-gb-x-rjs-local',
        'en-us-x-sfg-local',
      ]);
      expect(voices.every((voice) => voice.locale.startsWith('en')), isTrue);
    });

    test('every friend keeps a gentle pitch and speed', () {
      for (final buddy in BuddyCharacter.values) {
        expect(buddy.voicePitch, inInclusiveRange(0.85, 1.2));
        expect(buddy.voiceRate, inInclusiveRange(0.3, 0.5));
        expect(buddy.voiceSlot, inInclusiveRange(0, 3));
      }
    });
  });

  group('the worksheet card', () {
    testWidgets('follows the subject and hides times tables', (tester) async {
      tester.view.physicalSize = const Size(411, 891);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: ParentScreen()));
      await tester.pump(const Duration(milliseconds: 400));

      final scrollable = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('Printable worksheets'),
        300,
        scrollable: scrollable,
      );

      // Maths is picked first, so the times tables block is offered.
      expect(find.text('Print Maths worksheet'), findsOneWidget);
      expect(find.text('Times tables (Maths only)'), findsOneWidget);

      // The picker sits below the heading, so bring it fully on screen first.
      await tester.ensureVisible(find.byType(DropdownButton<Subject>));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.byType(DropdownButton<Subject>));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.textContaining('English').last);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Print English worksheet'), findsOneWidget);
      expect(find.text('Times tables (Maths only)'), findsNothing);
      expect(find.textContaining('Will print: English'), findsOneWidget);
    });
  });
}
