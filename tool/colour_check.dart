import 'dart:io';
import 'dart:math' as math;

/// Checks the subject colours for colour-blind eyes, and writes the table a
/// grown-up or a reviewer can read.
///
/// Run with:
///   dart run tool/colour_check.dart
///
/// The result is `docs/colour_check.md`. `test/colour_test.dart` runs the same
/// maths against the real palette in `lib/theme/app_theme.dart`, so a future
/// colour change that makes two subjects look alike fails the build.
///
/// Two colours are compared after simulating protanopia, deuteranopia and
/// tritanopia with the Machado (2009) matrices, in linear light. The distance is
/// CIELAB ΔE, and the score of a palette is the closest pair across all three
/// simulations. 6 or more keeps two tiles apart for every kind of colour
/// blindness; below that, two subjects can look like the same tile.
void main() {
  Directory('docs').createSync(recursive: true);
  final file = File('docs/colour_check.md');
  file.writeAsStringSync(buildReport());
  stdout.writeln('Wrote ${file.path}');
  for (final entry in paletteHex.entries) {
    final score = minCvdDeltaE(entry.value);
    final closest = closestPair(entry.value);
    stdout.writeln(
      '${entry.key}: closest pair ${closest.$1}/${closest.$2} '
      'ΔE ${score.toStringAsFixed(1)}',
    );
  }
}

/// The subjects in the order their colours appear in each palette.
const List<String> subjectIds = [
  'maths',
  'english',
  'gk',
  'reasoning',
  'science',
  'coding',
  'music',
  'geography',
  'environment',
  'culture',
  'history',
  'computers',
];

/// The twelve subject tiles of each look, copied from
/// `lib/theme/app_theme.dart`. The test compares these with the real palette.
const Map<String, List<String>> paletteHex = {
  'Meadow Light': [
    '#3A7BD5',
    '#E8833A',
    '#2E8B57',
    '#8B5CC7',
    '#2A9D8F',
    '#283593',
    '#D4517E',
    '#0E8A9C',
    '#4F6D2A',
    '#B0452B',
    '#6D4C41',
    '#37474F',
  ],
  'Night Garden': [
    '#4C6FFF',
    '#E76F51',
    '#2A9D8F',
    '#9B5DE5',
    '#0E7C72',
    '#283593',
    '#E76F8A',
    '#1F6F78',
    '#8BC34A',
    '#C2763B',
    '#B08968',
    '#64B5F6',
  ],
  'Sunset Pop': [
    '#FF7A59',
    '#6C4AB6',
    '#FFB23F',
    '#2F9E8F',
    '#1F6FB2',
    '#283593',
    '#FF5E8A',
    '#1F6F78',
    '#5E8C2B',
    '#7B2D8E',
    '#8D5B3A',
    '#37474F',
  ],
};

/// The three kinds of colour blindness, with the matrix each one uses.
const Map<String, List<List<double>>> cvdMatrices = {
  'protan': [
    [0.152286, 1.052583, -0.204868],
    [0.114503, 0.786281, 0.099216],
    [-0.003882, -0.048116, 1.051998],
  ],
  'deutan': [
    [0.367322, 0.860646, -0.227968],
    [0.280085, 0.672501, 0.047413],
    [-0.011820, 0.042940, 0.968881],
  ],
  'tritan': [
    [1.255528, -0.076749, -0.178779],
    [-0.078411, 0.930809, 0.147602],
    [0.004733, 0.691367, 0.303900],
  ],
};

/// `#RRGGBB` to three 0–255 channels.
List<int> hexToRgb(String hex) {
  final value = hex.replaceFirst('#', '');
  return [
    int.parse(value.substring(0, 2), radix: 16),
    int.parse(value.substring(2, 4), radix: 16),
    int.parse(value.substring(4, 6), radix: 16),
  ];
}

String rgbToHex(List<int> rgb) =>
    '#${rgb.map((v) => v.clamp(0, 255).toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

double _toLinear(int channel) {
  final c = channel / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4) as double;
}

int _toSrgb(double linear) {
  final v = linear <= 0.0031308
      ? linear * 12.92
      : 1.055 * math.pow(linear, 1 / 2.4) - 0.055;
  return (v * 255).round().clamp(0, 255);
}

/// CIELAB (D65) for a `#RRGGBB` colour.
List<double> labOf(String hex) =>
    _labFromLinear(hexToRgb(hex).map(_toLinear).toList());

/// CIELAB for linear-light RGB values.
List<double> _labFromLinear(List<double> linear) {
  final x =
      (0.4124 * linear[0] + 0.3576 * linear[1] + 0.1805 * linear[2]) / 0.95047;
  final y = 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  final z =
      (0.0193 * linear[0] + 0.1192 * linear[1] + 0.9505 * linear[2]) / 1.08883;
  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3) as double : 7.787 * t + 16 / 116;
  return [116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z))];
}

/// The colour as a colour-blind eye sees it, back in `#RRGGBB`.
String simulate(String hex, String mode) {
  final linear = _simulatedLinear(hex, mode);
  return rgbToHex(linear.map(_toSrgb).toList());
}

/// The linear-light channels of [hex] as a colour-blind eye sees them.
///
/// Distances use these directly: turning them back into 8-bit sRGB first would
/// round the colour and make two tiles look further apart than they are.
List<double> _simulatedLinear(String hex, String mode) {
  final matrix = cvdMatrices[mode]!;
  final linear = hexToRgb(hex).map(_toLinear).toList();
  return [
    for (final row in matrix)
      row[0] * linear[0] + row[1] * linear[1] + row[2] * linear[2],
  ];
}

/// CIELAB of [hex] after [mode] colour blindness.
List<double> simulatedLab(String hex, String mode) =>
    _labFromLinear(_simulatedLinear(hex, mode));

/// CIELAB distance between two colours.
double _deltaE(List<double> a, List<double> b) {
  final dl = a[0] - b[0];
  final da = a[1] - b[1];
  final db = a[2] - b[2];
  return math.sqrt(dl * dl + da * da + db * db);
}

/// WCAG contrast ratio between two `#RRGGBB` colours.
double contrast(String a, String b) {
  double luminance(String hex) {
    final linear = hexToRgb(hex).map(_toLinear).toList();
    return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2];
  }

  final la = luminance(a);
  final lb = luminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// The ink `KidColors.readableOn` puts on a tile.
String inkFor(String hex) {
  const white = '#FFFFFF';
  const dark = '#2F3E46';
  final onDark = contrast(hex, dark);
  final onLight = contrast(hex, white);
  return onDark > onLight * 1.2 ? dark : white;
}

/// The closest pair of a palette across protan, deutan and tritan eyes.
(String, String, double) closestPair(List<String> hexes) {
  var best = (subjectIds.first, subjectIds[1], 999.0);
  for (final mode in cvdMatrices.keys) {
    for (var i = 0; i < hexes.length; i++) {
      for (var j = i + 1; j < hexes.length; j++) {
        final d = _deltaE(
          simulatedLab(hexes[i], mode),
          simulatedLab(hexes[j], mode),
        );
        if (d < best.$3) {
          best = (subjectIds[i], subjectIds[j], d);
        }
      }
    }
  }
  return best;
}

/// The smallest gap between any two tiles, across every kind of colour
/// blindness. Higher is safer.
double minCvdDeltaE(List<String> hexes) => closestPair(hexes).$3;

/// Pairs that are closer than [limit], closest first.
List<(String, String, double)> closePairs(
  List<String> hexes, {
  double limit = 12,
}) {
  final out = <(String, String, double)>[];
  for (final mode in cvdMatrices.keys) {
    for (var i = 0; i < hexes.length; i++) {
      for (var j = i + 1; j < hexes.length; j++) {
        final d = _deltaE(
          simulatedLab(hexes[i], mode),
          simulatedLab(hexes[j], mode),
        );
        if (d < limit) out.add((subjectIds[i], subjectIds[j], d));
      }
    }
  }
  out.sort((a, b) => a.$3.compareTo(b.$3));
  return out;
}

/// The markdown table written to `docs/colour_check.md`.
String buildReport() {
  final out = StringBuffer()
    ..writeln('# Subject colour check')
    ..writeln()
    ..writeln(
      'Generated by `dart run tool/colour_check.dart`. Do not edit by hand: '
      'change the colours in `lib/theme/app_theme.dart` and run the tool again.',
    )
    ..writeln()
    ..writeln(
      'Every subject tile carries a name, so colour is never the only clue. '
      'The colours still need to stay apart for a child who cannot tell two '
      'of them apart, and the name needs to stay readable on the tile.',
    )
    ..writeln()
    ..writeln('## How the numbers are made')
    ..writeln()
    ..writeln(
      '* Colours are compared after simulating protanopia, deuteranopia and '
      'tritanopia with the Machado (2009) matrices in linear light.',
    )
    ..writeln(
      '* The distance is CIELAB ΔE. A palette passes when its closest pair '
      'scores 6.0 or more for every kind of colour blindness.',
    )
    ..writeln(
      '* Ink and contrast follow `KidColors.readableOn`, which keeps white '
      'unless the dark ink is clearly better. Bold tile names need 3:1.',
    )
    ..writeln()
    ..writeln('## Summary')
    ..writeln()
    ..writeln('| Look | Closest pair | ΔE | Result |')
    ..writeln('| --- | --- | --- | --- |');

  for (final entry in paletteHex.entries) {
    final closest = closestPair(entry.value);
    final pass = closest.$3 >= 6.0;
    out.writeln(
      '| ${entry.key} | ${closest.$1} / ${closest.$2} | '
      '${closest.$3.toStringAsFixed(1)} | ${pass ? 'pass' : 'check'} |',
    );
  }

  for (final entry in paletteHex.entries) {
    out
      ..writeln()
      ..writeln('## ${entry.key}')
      ..writeln()
      ..writeln(
        '| Subject | Colour | Protan | Deutan | Tritan | Ink | Contrast |',
      )
      ..writeln('| --- | --- | --- | --- | --- | --- | --- |');
    for (var i = 0; i < entry.value.length; i++) {
      final hex = entry.value[i];
      final ink = inkFor(hex);
      out.writeln(
        '| ${subjectIds[i]} | `$hex` | `${simulate(hex, 'protan')}` | '
        '`${simulate(hex, 'deutan')}` | `${simulate(hex, 'tritan')}` | '
        '${ink == '#FFFFFF' ? 'white' : 'dark'} | '
        '${contrast(hex, ink).toStringAsFixed(2)} |',
      );
    }
    final pairs = closePairs(entry.value);
    out
      ..writeln()
      ..writeln(
        pairs.isEmpty
            ? 'Every pair is at least 12 ΔE apart for every kind of colour '
                  'blindness.'
            : 'Pairs closer than 12 ΔE (closest first): '
                  '${pairs.map((p) => '${p.$1}/${p.$2} ${p.$3.toStringAsFixed(1)}').join(', ')}.',
      );
  }

  return out.toString();
}
