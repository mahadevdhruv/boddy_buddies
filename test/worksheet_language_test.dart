import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/data/worksheet.dart';

/// Printed sheets follow the app's language. Gujarati and Devanagari need a
/// font that the PDF library does not ship with, so the app carries two small
/// Noto faces. These tests make sure the faces are bundled and actually draw.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('worksheets in every language', () {
    for (final language in AppLanguage.values) {
      test('${language.name} sheet builds a PDF', () async {
        final bytes = await WorksheetBuilder.build(
          allSubjects.first,
          Level.middle,
          language: language,
        );
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        // A page of text is more than a bare header, so the file has size.
        expect(bytes.length, greaterThan(2000));
      });

      test('${language.name} times tables build a PDF', () async {
        final bytes = await WorksheetBuilder.buildTables(
          Level.middle,
          language: language,
        );
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
      });

      test('${language.name} practice sheet builds a PDF', () async {
        final questions = allSubjects.first
            .build(Level.middle)
            .where((q) => WorksheetBuilder.isPaperFriendly(q, language))
            .take(7)
            .toList();
        final bytes = await WorksheetBuilder.buildPractice(
          questions,
          Level.middle,
          language: language,
        );
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        expect(bytes.length, greaterThan(2000));
      });
    }

    test('Gujarati and Hindi questions still have paper questions', () {
      for (final language in AppLanguage.values) {
        for (final subject in worksheetSubjects) {
          for (final level in Level.values) {
            final paper = subject
                .build(level)
                .where((q) => WorksheetBuilder.isPaperFriendly(q, language));
            expect(
              paper.length,
              greaterThanOrEqualTo(7),
              reason:
                  '${subject.name} ${level.label} needs paper questions '
                  'in ${language.name}',
            );
          }
        }
      }
    });
  });
}
