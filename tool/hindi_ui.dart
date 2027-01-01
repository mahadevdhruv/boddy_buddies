import 'dart:convert';
import 'dart:io';

/// Build-time helper that adds the Hindi text to every `t(...)` call in
/// `lib/data/strings.dart`.
///
/// ```sh
/// dart run tool/hindi_ui.dart
/// ```
///
/// Each interface string is written as `t(english, gujarati)` today. This tool
/// finds every such call, translates the English half to Hindi with the same
/// service `tool/translate_gu.dart` uses, and rewrites the call as
/// `t(english, gujarati, hindi)`. The job is resumable: `build/ui_hi.json` keeps
/// every finished sentence, so a second run only fetches what is new.
///
/// A `$name` or `${...}` placeholder is swapped for a token before translating
/// and put back afterwards, so the Hindi sentence keeps its numbers and names.
/// The result is machine made and is meant to be checked by a teacher, like the
/// Gujarati content.
Future<void> main() async {
  final file = File('lib/data/strings.dart');
  var source = file.readAsStringSync();
  final calls = _findCalls(source);

  final cacheFile = File('build/ui_hi.json');
  final done = <String, String>{};
  if (cacheFile.existsSync()) {
    try {
      final old = jsonDecode(cacheFile.readAsStringSync());
      if (old is Map) {
        for (final entry in old.entries) {
          if (entry.value is String && (entry.value as String).isNotEmpty) {
            done['${entry.key}'] = entry.value as String;
          }
        }
      }
    } catch (_) {
      // A half written file is simply started again.
    }
  }

  final todo = <String>[];
  final templates = <_Call, String>{};
  for (final call in calls) {
    // A call that already has its Hindi argument is left exactly as it is, so
    // the tool can be run again after a hand-written line was added.
    if (call.english == null || !call.needsHindi) continue;
    final template = call.english!;
    templates[call] = template;
    if (!done.containsKey(template) && !todo.contains(template)) {
      todo.add(template);
    }
  }
  stdout.writeln(
    '${calls.length} calls, ${templates.length} still to fill, '
    '${todo.length} to fetch',
  );

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  var next = 0;
  var finished = 0;
  Future<void> worker() async {
    while (next < todo.length) {
      final template = todo[next++];
      final protected = _protect(template);
      final hindi = await _translate(client, protected.text);
      if (hindi != null) {
        final restored = _restore(hindi, protected.tokens);
        if (restored != null) done[template] = restored;
      }
      finished++;
      if (finished % 20 == 0) {
        _save(cacheFile, done);
        stdout.writeln('  $finished / ${todo.length}');
      }
    }
  }

  if (todo.isNotEmpty) {
    await Future.wait([for (var i = 0; i < 6; i++) worker()]);
  }
  client.close();
  _save(cacheFile, done);

  // Put the Hindi argument into every call, working from the end so the
  // positions found above stay valid.
  final ordered = templates.keys.toList()
    ..sort((a, b) => b.close.compareTo(a.close));
  var written = 0;
  final skipped = <String>[];
  for (final call in ordered) {
    final template = templates[call]!;
    final hindi = done[template];
    if (hindi == null || hindi.isEmpty || hindi == template) {
      skipped.add(template);
      continue;
    }
    final literal = _literal(hindi);
    // The closing ")" may sit on its own line after a trailing comma. Insert
    // the new argument just after the last real argument, so the call stays
    // `t(en, gu, hi)` and never `t(en, gu, , hi)`.
    var at = call.close;
    while (at > 0 && _isSpace(source[at - 1])) {
      at--;
    }
    if (at > 0 && source[at - 1] == ',') {
      source = source.replaceRange(at, at, ' $literal');
    } else {
      source = source.replaceRange(at, at, ', $literal');
    }
    written++;
  }
  file.writeAsStringSync(source);
  stdout.writeln('Wrote $written Hindi arguments.');
  if (skipped.isNotEmpty) {
    stdout.writeln('${skipped.length} left without Hindi:');
    for (final text in skipped) {
      stdout.writeln('  $text');
    }
  }
}

/// One `t(...)` call: where it ends and the English template it passes.
class _Call {
  _Call(this.open, this.close, this.english, this.needsHindi);

  final int open;
  final int close;

  /// The English text, or null when the first argument is not made of plain
  /// string literals (for example a variable).
  final String? english;

  /// True when the call still has only English and Gujarati.
  final bool needsHindi;
}

/// Every `t(...)` call in [source], skipping the method declaration itself.
List<_Call> _findCalls(String source) {
  final calls = <_Call>[];
  var i = 0;
  while (i < source.length) {
    final ch = source[i];
    final afterComment = _skipComment(source, i);
    if (afterComment != i) {
      i = afterComment;
      continue;
    }
    if (ch == "'" || ch == '"') {
      i = _skipString(source, i);
      continue;
    }
    if (ch == 't' &&
        i + 1 < source.length &&
        source[i + 1] == '(' &&
        !source.startsWith('String t(', i - 7 < 0 ? 0 : i - 7)) {
      final close = _matching(source, i + 1);
      if (close < 0) {
        stderr.writeln('Unclosed t( at $i');
        break;
      }
      final args = _splitArgs(source, i + 2, close);
      String? english;
      if (args.length == 2 || args.length == 3) {
        english = _literalValue(source, args[0]);
      }
      calls.add(_Call(i + 1, close, english, args.length == 2));
      i = close + 1;
      continue;
    }
    i++;
  }
  return calls;
}

/// True for the characters that may sit between arguments.
bool _isSpace(String ch) => ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r';

/// The index past a `//` or `/* */` comment that starts at [start], or [start]
/// itself when there is no comment there.
///
/// A comment may hold an apostrophe ("Don't"), which would otherwise look like
/// the start of a string and swallow the rest of the file.
int _skipComment(String source, int start) {
  if (source[start] != '/') return start;
  if (start + 1 >= source.length) return start;
  final next = source[start + 1];
  if (next == '/') {
    var i = start + 2;
    while (i < source.length && source[i] != '\n') {
      i++;
    }
    return i;
  }
  if (next == '*') {
    var i = start + 2;
    while (i + 1 < source.length) {
      if (source[i] == '*' && source[i + 1] == '/') return i + 2;
      i++;
    }
    return source.length;
  }
  return start;
}

/// The index just past a string literal that starts at [start].
int _skipString(String source, int start) {
  final quote = source[start];
  var i = start + 1;
  while (i < source.length) {
    final ch = source[i];
    if (ch == r'\') {
      i += 2;
      continue;
    }
    if (ch == r'$' && i + 1 < source.length && source[i + 1] == '{') {
      i = _matchingBrace(source, i + 1) + 1;
      continue;
    }
    if (ch == quote) return i + 1;
    i++;
  }
  return source.length;
}

/// The index of the `}` that closes the `{` at [start].
int _matchingBrace(String source, int start) {
  var depth = 0;
  var i = start;
  while (i < source.length) {
    final ch = source[i];
    final afterComment = _skipComment(source, i);
    if (afterComment != i) {
      i = afterComment;
      continue;
    }
    if (ch == "'" || ch == '"') {
      i = _skipString(source, i);
      continue;
    }
    if (ch == '{') depth++;
    if (ch == '}') {
      depth--;
      if (depth == 0) return i;
    }
    i++;
  }
  return source.length - 1;
}

/// The index of the `)` that closes the `(` at [start].
int _matching(String source, int start) {
  var depth = 0;
  var i = start;
  while (i < source.length) {
    final ch = source[i];
    final afterComment = _skipComment(source, i);
    if (afterComment != i) {
      i = afterComment;
      continue;
    }
    if (ch == "'" || ch == '"') {
      i = _skipString(source, i);
      continue;
    }
    if (ch == '(') depth++;
    if (ch == ')') {
      depth--;
      if (depth == 0) return i;
    }
    i++;
  }
  return -1;
}

/// The top-level arguments between [start] and [end], as source ranges.
List<List<int>> _splitArgs(String source, int start, int end) {
  final ranges = <List<int>>[];
  var from = start;
  var i = start;
  var depth = 0;
  while (i < end) {
    final ch = source[i];
    final afterComment = _skipComment(source, i);
    if (afterComment != i) {
      i = afterComment;
      continue;
    }
    if (ch == "'" || ch == '"') {
      i = _skipString(source, i);
      continue;
    }
    if (ch == '(' || ch == '[' || ch == '{') depth++;
    if (ch == ')' || ch == ']' || ch == '}') depth--;
    if (ch == ',' && depth == 0) {
      ranges.add([from, i]);
      from = i + 1;
    }
    i++;
  }
  // A trailing comma before the ")" leaves an empty last range; that is not an
  // argument, so it is dropped.
  if (source.substring(from, end).trim().isNotEmpty) ranges.add([from, end]);
  return ranges;
}

/// The text of a first argument made only of adjacent string literals.
String? _literalValue(String source, List<int> range) {
  final text = source.substring(range[0], range[1]);
  final buffer = StringBuffer();
  var i = 0;
  var found = false;
  while (i < text.length) {
    final ch = text[i];
    if (ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r') {
      i++;
      continue;
    }
    if (ch != "'" && ch != '"') return null;
    final quote = ch;
    i++;
    while (i < text.length) {
      final c = text[i];
      if (c == r'\') {
        final next = i + 1 < text.length ? text[i + 1] : '';
        buffer.write(switch (next) {
          'n' => '\n',
          'r' => '\r',
          't' => '\t',
          'b' => '\b',
          'f' => '\f',
          'v' => '\v',
          '0' => '\x00',
          _ => next,
        });
        i += 2;
        continue;
      }
      if (c == r'$' && i + 1 < text.length && text[i + 1] == '{') {
        final close = _matchingBrace(text, i + 1);
        buffer.write(text.substring(i, close + 1));
        i = close + 1;
        continue;
      }
      if (c == quote) {
        i++;
        break;
      }
      buffer.write(c);
      i++;
    }
    found = true;
  }
  return found ? buffer.toString() : null;
}

/// A Dart string literal that keeps `$` interpolation working.
String _literal(String value) => jsonEncode(value);

/// A sentence with its `$` placeholders swapped for numbered tokens.
class _Protected {
  _Protected(this.text, this.tokens);

  final String text;
  final List<String> tokens;
}

_Protected _protect(String value) {
  final tokens = <String>[];
  final out = StringBuffer();
  var i = 0;
  while (i < value.length) {
    if (value[i] == r'$') {
      var end = i + 1;
      if (end < value.length && value[end] == '{') {
        end = _matchingBrace(value, end) + 1;
      } else {
        while (end < value.length &&
            (RegExp('[A-Za-z0-9_]').hasMatch(value[end]))) {
          end++;
        }
      }
      out.write('[[${tokens.length}]]');
      tokens.add(value.substring(i, end));
      i = end;
      continue;
    }
    out.write(value[i]);
    i++;
  }
  return _Protected(out.toString(), tokens);
}

/// Puts the placeholders back, or returns null when one was lost.
String? _restore(String hindi, List<String> tokens) {
  var out = hindi;
  for (var i = 0; i < tokens.length; i++) {
    final marker = '[[$i]]';
    if (!out.contains(marker)) return null;
    out = out.replaceAll(marker, tokens[i]);
  }
  return out;
}

void _save(File file, Map<String, String> done) {
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(jsonEncode(done));
}

/// One sentence, retried a few times. Null means "try again next run".
Future<String?> _translate(HttpClient client, String text) async {
  final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
    'client': 'gtx',
    'sl': 'en',
    'tl': 'hi',
    'dt': 't',
    'q': text,
  });

  for (var attempt = 0; attempt < 4; attempt++) {
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) {
        await response.drain<void>();
        await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));
        continue;
      }
      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body);
      final parts = json is List && json.isNotEmpty ? json.first : null;
      if (parts is List) {
        final buffer = StringBuffer();
        for (final part in parts) {
          if (part is List && part.isNotEmpty && part.first is String) {
            buffer.write(part.first as String);
          }
        }
        final translated = buffer.toString();
        if (translated.isNotEmpty) return translated;
      }
      return null;
    } catch (_) {
      await Future<void>.delayed(Duration(milliseconds: 400 * (attempt + 1)));
    }
  }
  return null;
}
