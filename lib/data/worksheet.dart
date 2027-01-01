import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'content_language.dart';
import 'models.dart';
import 'session_questions.dart';
import 'strings.dart';
import 'tables.dart';

/// Builds a printable worksheet (PDF) for one subject and level.
///
/// Only questions that make sense on paper are used: questions that need the
/// body outline or a picture line are skipped. Questions whose words contain an
/// emoji are skipped too, because a picture character would print as an empty
/// box.
///
/// The sheet is written in the app's language. Gujarati and Devanagari need a
/// font the PDF library does not ship with, so two small Noto faces travel with
/// the app in `assets/fonts/`. Nothing is downloaded at print time.
class WorksheetBuilder {
  static const int _questionsPerSheet = 10;

  static const _gujaratiRegular = 'assets/fonts/NotoSansGujarati-Regular.ttf';
  static const _gujaratiBold = 'assets/fonts/NotoSansGujarati-Bold.ttf';
  static const _hindiRegular = 'assets/fonts/NotoSansDevanagari-Regular.ttf';
  static const _hindiBold = 'assets/fonts/NotoSansDevanagari-Bold.ttf';

  static final Map<AppLanguage, Future<_PdfFonts?>> _fontCache = {};

  /// True when every word on the question can be printed in [language].
  ///
  /// English uses the PDF's built-in font, which only draws Latin letters,
  /// digits and plain punctuation. Gujarati and Hindi use the bundled Noto
  /// faces, which also draw their own script. Emoji are never printable.
  static bool isPaperFriendly(
    Question q, [
    AppLanguage language = AppLanguage.english,
  ]) {
    bool drawable(String text) => text.runes.every((rune) {
      if (rune < 0x80) return true;
      // Common punctuation and the rupee sign are in both bundled faces.
      if (rune >= 0xA0 && rune <= 0xFF) return true;
      if (rune >= 0x2000 && rune <= 0x206F) return true;
      if (rune == 0x20B9) return true;
      if (rune == 0x200C || rune == 0x200D) return true;
      if (language == AppLanguage.gujarati) {
        return rune >= 0xA80 && rune <= 0xAFF;
      }
      if (language == AppLanguage.hindi) {
        return rune >= 0x900 && rune <= 0x97F;
      }
      return false;
    });

    String words(String english) =>
        q.englishOnly ? english : contentTextFor(language, english);

    return !q.isBody &&
        !q.picturesOnly &&
        q.visual == null &&
        drawable(words(q.prompt)) &&
        q.options.every((option) => drawable(words(option.label)));
  }

  static Future<Uint8List> build(
    Subject subject,
    Level level, {
    int questions = _questionsPerSheet,
    AppLanguage language = AppLanguage.english,
  }) async {
    final pool = questionPool(subject, level)
      ..removeWhere((q) => !isPaperFriendly(q, language))
      ..shuffle();
    final chosen = pool.take(questions).toList();
    return _buildSheet(
      chosen,
      titleLine: Strings(language).worksheetTitleLine(subject, level),
      language: language,
    );
  }

  /// A sheet made from questions the child has already found tricky.
  ///
  /// The caller passes the questions in the order they should appear (the
  /// weakest topic first), so this sheet never shuffles. Questions that need a
  /// picture, the body outline or an emoji are left out, exactly as they are on
  /// a normal worksheet.
  static Future<Uint8List> buildPractice(
    List<Question> questions,
    Level level, {
    AppLanguage language = AppLanguage.english,
  }) async {
    final chosen = List.of(questions)
        .where((q) => isPaperFriendly(q, language))
        .take(_questionsPerSheet)
        .toList();
    return _buildSheet(
      chosen,
      titleLine: Strings(language).practiceSheetTitle(level),
      language: language,
    );
  }

  static Future<Uint8List> _buildSheet(
    List<Question> chosen, {
    required String titleLine,
    required AppLanguage language,
  }) async {
    final text = Strings(language);
    final fonts = await _fontsFor(language);
    const ink = PdfColor.fromInt(0xFF263238);
    const green = PdfColor.fromInt(0xFF2E7D32);

    String promptOf(Question q) =>
        q.englishOnly ? q.prompt : contentTextFor(language, q.prompt);
    String optionOf(Question q, Option option) =>
        q.englishOnly ? option.label : contentTextFor(language, option.label);
    String answerOf(Question q) {
      if (q.answer < 0 || q.answer >= q.options.length) return '?';
      return optionOf(q, q.options[q.answer]);
    }

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        theme: fonts?.theme,
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    text.appTitle,
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: green,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    titleLine,
                    style: const pw.TextStyle(fontSize: 14, color: ink),
                  ),
                ],
              ),
              pw.Text(
                text.worksheetNameLine,
                style: const pw.TextStyle(fontSize: 12, color: ink),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Divider(color: green, thickness: 1.5),
          pw.SizedBox(height: 10),
          pw.Text(
            text.worksheetInstruction,
            style: const pw.TextStyle(fontSize: 12, color: ink),
          ),
          pw.SizedBox(height: 14),
          for (var i = 0; i < chosen.length; i++)
            _question(i, chosen[i], promptOf, optionOf),
          pw.SizedBox(height: 18),
          pw.Text(
            text.worksheetAnswerKey,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: green,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Wrap(
            spacing: 18,
            runSpacing: 4,
            children: [
              for (var i = 0; i < chosen.length; i++)
                pw.Text(
                  '${i + 1}. ${answerOf(chosen[i])}',
                  style: const pw.TextStyle(fontSize: 11, color: ink),
                ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            text.worksheetFooter,
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColor.fromInt(0xFF757575),
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _question(
    int index,
    Question q,
    String Function(Question) promptOf,
    String Function(Question, Option) optionOf,
  ) {
    const ink = PdfColor.fromInt(0xFF263238);
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            '${index + 1}. ${promptOf(q)}',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: ink,
            ),
          ),
          pw.SizedBox(height: 4),
          for (var i = 0; i < q.options.length; i++)
            pw.Text(
              '   ${String.fromCharCode(65 + i)}) ${optionOf(q, q.options[i])}',
              style: const pw.TextStyle(fontSize: 12, color: ink),
            ),
          pw.SizedBox(height: 6),
          pw.Container(height: 1, color: const PdfColor.fromInt(0xFFCFD8DC)),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Times tables
  // -------------------------------------------------------------------------

  /// One printable page per table for [level], with blanks to fill in and an
  /// answer key at the end.
  static Future<Uint8List> buildTables(
    Level level, {
    AppLanguage language = AppLanguage.english,
  }) async {
    final text = Strings(language);
    final fonts = await _fontsFor(language);
    final doc = pw.Document();
    const ink = PdfColor.fromInt(0xFF263238);
    const green = PdfColor.fromInt(0xFF2E7D32);
    const faint = PdfColor.fromInt(0xFFCFD8DC);

    for (final table in tablesFor(level)) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          theme: fonts?.theme,
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        text.appTitle,
                        style: pw.TextStyle(
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: green,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        text.tableWorksheetTitle(table, level),
                        style: const pw.TextStyle(fontSize: 15, color: ink),
                      ),
                    ],
                  ),
                  pw.Text(
                    text.worksheetNameLine,
                    style: const pw.TextStyle(fontSize: 12, color: ink),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Divider(color: green, thickness: 1.5),
              pw.SizedBox(height: 10),
              pw.Text(
                text.tableWorksheetInstruction,
                style: const pw.TextStyle(fontSize: 12, color: ink),
              ),
              pw.SizedBox(height: 14),
              for (var step = 1; step <= 10; step++)
                pw.Container(
                  margin: const pw.EdgeInsets.only(bottom: 9),
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: faint)),
                  ),
                  child: pw.Text(
                    '$table  x  $step  =  ________',
                    style: const pw.TextStyle(fontSize: 16, color: ink),
                  ),
                ),
              pw.SizedBox(height: 14),
              pw.Text(
                text.worksheetFooter,
                style: const pw.TextStyle(
                  fontSize: 9,
                  color: PdfColor.fromInt(0xFF757575),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // One answer-key page for the whole booklet.
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        theme: fonts?.theme,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              text.worksheetAnswerKey,
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: green,
              ),
            ),
            pw.SizedBox(height: 10),
            for (final table in tablesFor(level)) ...[
              pw.Text(
                text.tableWorksheetTitle(table, level),
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: ink,
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Wrap(
                spacing: 16,
                runSpacing: 3,
                children: [
                  for (var step = 1; step <= 10; step++)
                    pw.Text(
                      '$table x $step = ${table * step}',
                      style: const pw.TextStyle(fontSize: 11, color: ink),
                    ),
                ],
              ),
              pw.SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );

    return doc.save();
  }

  // -------------------------------------------------------------------------
  // Fonts
  // -------------------------------------------------------------------------

  static Future<_PdfFonts?> _fontsFor(AppLanguage language) {
    if (language == AppLanguage.english) return Future.value(null);
    return _fontCache.putIfAbsent(language, () async {
      final (regular, bold) = switch (language) {
        AppLanguage.gujarati => (_gujaratiRegular, _gujaratiBold),
        AppLanguage.hindi => (_hindiRegular, _hindiBold),
        AppLanguage.english => (_gujaratiRegular, _gujaratiBold),
      };
      final base = pw.Font.ttf(await rootBundle.load(regular));
      final strong = pw.Font.ttf(await rootBundle.load(bold));
      return _PdfFonts(base, strong);
    });
  }
}

/// A regular and a bold face for one script, ready for the PDF library.
class _PdfFonts {
  _PdfFonts(this.regular, this.bold);

  final pw.Font regular;
  final pw.Font bold;

  pw.ThemeData get theme => pw.ThemeData.withFont(base: regular, bold: bold);
}
