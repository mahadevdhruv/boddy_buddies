// Developer tool: removes the `const` keyword from expressions that the
// analyzer flags as `invalid_constant`.
//
// Why: `KidColors` used to be compile-time constants, so screens wrote
// `const TextStyle(color: KidColors.ink)`. Now the colours follow the chosen
// theme and are read at runtime, so those expressions cannot be const. This
// script finds the enclosing const expression for each analyzer error and
// drops the keyword.
//
// Usage:
//   flutter analyze > build/analyze.txt
//   dart run tool/fix_const.dart build/analyze.txt
//
// It prints any errors it could not place, which then need a hand edit.
import 'dart:io';

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('Usage: dart run tool/fix_const.dart <analyze output>');
    exitCode = 2;
    return;
  }

  final log = File(args.first).readAsLinesSync();
  final pattern = RegExp(
    r'error - Invalid constant value - (.+?):(\d+):(\d+) - invalid_constant',
  );

  final positions = <String, List<(int, int)>>{};
  for (final line in log) {
    final match = pattern.firstMatch(line);
    if (match == null) continue;
    final path = match.group(1)!.replaceAll('/', Platform.pathSeparator);
    positions.putIfAbsent(path, () => []).add((
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    ));
  }

  var fixed = 0;
  final missed = <String>[];

  for (final entry in positions.entries) {
    final file = File(entry.key);
    if (!file.existsSync()) continue;
    var text = file.readAsStringSync();
    final lineStarts = _lineStarts(text);

    // Work from the end of the file backwards so earlier offsets stay valid.
    final ordered = entry.value.toList()
      ..sort((a, b) {
        final byLine = b.$1.compareTo(a.$1);
        return byLine != 0 ? byLine : b.$2.compareTo(a.$2);
      });

    var changed = false;
    for (final (line, column) in ordered) {
      if (line - 1 >= lineStarts.length) continue;
      final offset = lineStarts[line - 1] + column - 1;
      if (offset > text.length) continue;
      final start = _constStart(text, offset);
      if (start < 0) {
        missed.add('${entry.key}:$line:$column');
        continue;
      }
      text = text.replaceRange(start, start + 'const'.length, '');
      // Tidy the space that was after the keyword.
      if (start < text.length && text[start] == ' ') {
        text = text.replaceRange(start, start + 1, '');
      }
      changed = true;
      fixed++;
    }

    if (changed) {
      file.writeAsStringSync(text);
    }
  }

  stdout.writeln('Removed $fixed const keyword(s).');
  if (missed.isNotEmpty) {
    stdout.writeln('Could not place ${missed.length}:');
    for (final item in missed) {
      stdout.writeln('  $item');
    }
  }
}

List<int> _lineStarts(String text) {
  final starts = <int>[0];
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '\n') starts.add(i + 1);
  }
  return starts;
}

bool _isSpace(String c) => c == ' ' || c == '\n' || c == '\r' || c == '\t';

bool _isIdent(String c) {
  final code = c.codeUnitAt(0);
  return (code >= 0x30 && code <= 0x39) ||
      (code >= 0x41 && code <= 0x5A) ||
      (code >= 0x61 && code <= 0x7A) ||
      c == '_' ||
      c == r'$';
}

/// Walks backwards from [offset] to the opening bracket of the expression that
/// contains it, then looks for a `const` in front of that expression.
int _constStart(String text, int offset) {
  var depth = 0;
  var i = offset - 1;
  while (i >= 0) {
    final c = text[i];
    if (c == ')' || c == ']' || c == '}') {
      depth++;
    } else if (c == '(' || c == '[' || c == '{') {
      if (depth == 0) {
        final start = _constBefore(text, i);
        if (start >= 0) return start;
        // Not const itself: keep walking outwards to the parent expression.
      } else {
        depth--;
      }
    } else if (depth == 0 && c == ';') {
      return -1;
    }
    i--;
  }
  return -1;
}

/// The index of `const` immediately before the opening bracket at [bracket],
/// allowing a constructor name (and generic type) between them.
int _constBefore(String text, int bracket) {
  var i = bracket - 1;
  while (i >= 0 && _isSpace(text[i])) {
    i--;
  }
  final tokenEnd = i;
  while (i >= 0 && (_isIdent(text[i]) || text[i] == '<' || text[i] == '>')) {
    i--;
  }
  final tokenStart = i + 1;

  if (tokenStart <= tokenEnd &&
      text.substring(tokenStart, tokenEnd + 1) == 'const') {
    return tokenStart;
  }

  // Skip the constructor name and look for `const` in front of it.
  while (i >= 0 && _isSpace(text[i])) {
    i--;
  }
  final wordEnd = i;
  while (i >= 0 && _isIdent(text[i])) {
    i--;
  }
  final wordStart = i + 1;
  if (wordStart <= wordEnd &&
      text.substring(wordStart, wordEnd + 1) == 'const') {
    return wordStart;
  }
  return -1;
}
