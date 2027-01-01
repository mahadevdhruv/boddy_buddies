import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/theme/app_theme.dart';
import 'package:body_buddies/theme/kid_theme.dart';

import '../tool/colour_check.dart' as check;

/// Guards the subject colours against the table in `docs/colour_check.md`.
///
/// Every subject tile also carries its name, so colour is never the only clue.
/// The colours still have to stay apart for a child with colour blindness, and
/// the bold name has to stay readable on the tile. Run
/// `dart run tool/colour_check.dart` after changing a colour; this test fails
/// when the checked-in table and `lib/theme/app_theme.dart` disagree.
void main() {
  /// `#RRGGBB` for a Flutter colour.
  String hexOf(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// The key `docs/colour_check.md` uses for each look.
  const lookNames = {
    AppTheme.meadow: 'Meadow Light',
    AppTheme.night: 'Night Garden',
    AppTheme.sunset: 'Sunset Pop',
  };

  test('the colour table matches the real palettes', () {
    for (final palette in AppPalettes.all) {
      final name = lookNames[palette.theme]!;
      final expected = check.paletteHex[name];
      expect(expected, isNotNull, reason: name);
      expect(expected, hasLength(palette.subjects.length), reason: name);
      for (var i = 0; i < palette.subjects.length; i++) {
        expect(
          hexOf(palette.subjects[i]),
          expected![i],
          reason:
              '$name subject ${check.subjectIds[i]}: '
              'run dart run tool/colour_check.dart',
        );
      }
    }
  });

  test('every pair of subject tiles stays apart for colour-blind eyes', () {
    for (final palette in AppPalettes.all) {
      final name = lookNames[palette.theme]!;
      final hexes = [for (final colour in palette.subjects) hexOf(colour)];
      final closest = check.closestPair(hexes);
      expect(
        check.minCvdDeltaE(hexes),
        greaterThanOrEqualTo(6.0),
        reason:
            '$name: ${closest.$1} and ${closest.$2} are only '
            '${closest.$3.toStringAsFixed(1)} apart',
      );
    }
  });

  test('the tile name keeps 3:1 on every subject colour', () {
    for (final palette in AppPalettes.all) {
      for (var i = 0; i < palette.subjects.length; i++) {
        final tile = palette.subjects[i];
        final ink = KidColors.readableOn(tile);
        final ratio = check.contrast(hexOf(tile), hexOf(ink));
        expect(
          ratio,
          greaterThanOrEqualTo(3.0),
          reason: '${lookNames[palette.theme]} subject ${check.subjectIds[i]}',
        );
      }
    }
  });
}
