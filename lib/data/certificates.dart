import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'progress.dart';
import 'readings.dart';
import 'subjects.dart';

/// Builds a printable certificate (English only) for a finished achievement.
///
/// The PDF uses its built-in font, which cannot draw Gujarati or Devanagari, so
/// every word here is plain English on purpose. The achievement is read from
/// saved progress, so the sheet says something true about the child instead of
/// a fixed line.
class CertificateBuilder {
  /// A short English title for what the child has done so far.
  static String achievementTitle() {
    final progress = Progress.instance;
    final readings = allReadings
        .where((reading) => progress.isRead(reading.id))
        .length;
    final maths = progress.starsFor('maths');
    final total = progress.totalStars(allSubjects.map((s) => s.id));

    if (readings >= 5) return 'Reading champion';
    if (maths >= 30) return 'Maths champion';
    if (total >= 100) return 'Star collector';
    if (progress.bestStreak >= 6) return 'Steady learner';
    if (readings > 0) return 'Story explorer';
    return 'Bright beginner';
  }

  static Future<Uint8List> build([String? title]) async {
    final doc = pw.Document();
    final progress = Progress.instance;
    final guide = progress.homeBuddy.name;
    final total = progress.totalStars(allSubjects.map((s) => s.id));
    final readings = allReadings
        .where((reading) => progress.isRead(reading.id))
        .length;

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(40),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 4)),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text(
                  'Certificate of Achievement',
                  style: pw.TextStyle(
                    fontSize: 30,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  "$guide's Learning Club",
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  title ?? achievementTitle(),
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  '$total ${total == 1 ? 'star' : 'stars'} earned'
                  '  |  $readings ${readings == 1 ? 'story' : 'stories'} read',
                  style: pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 30),
                pw.Text(
                  'Awarded on ${DateTime.now().toLocal().toString().split(' ').first}',
                  style: pw.TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return doc.save();
  }
}
