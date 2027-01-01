import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Build-time helper that translates the English content dump into another
/// language.
///
/// ```sh
/// dart run tool/translate_content.dart gu
/// dart run tool/translate_content.dart hi
/// ```
///
/// It reads `build/content_en.json` (made by `test/content_dump_test.dart`) and
/// writes `build/content_<code>.json`. The app never calls the network: this
/// only runs while new content is being translated, and the result is checked in
/// as `lib/data/questions/translations_<code>.dart` by
/// `tool/build_translations.dart`.
///
/// The job is resumable. Anything already in `build/content_<code>.json` is
/// kept, so stopping and starting again never repeats a finished string.
Future<void> main(List<String> args) async {
  final code = args.isEmpty ? 'gu' : args.first;
  final english = jsonDecode(
    File('build/content_en.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  final latin = RegExp('[A-Za-z]');
  final keys = <String>[];
  for (final group in ['prompts', 'labels', 'topics']) {
    for (final value in (english[group] as List? ?? const [])) {
      final text = value as String;
      // Numbers, maths sums and emoji need no translation.
      if (!keys.contains(text) && latin.hasMatch(text)) keys.add(text);
    }
  }

  final outFile = File('build/content_$code.json');
  final done = <String, String>{};
  if (outFile.existsSync()) {
    try {
      final old =
          jsonDecode(outFile.readAsStringSync()) as Map<String, dynamic>;
      for (final entry in old.entries) {
        if (entry.value is String && (entry.value as String).isNotEmpty) {
          done[entry.key] = entry.value as String;
        }
      }
    } catch (_) {
      // A half written file is simply started again.
    }
  }

  final todo = [
    for (final key in keys)
      if (!done.containsKey(key)) key,
  ];
  stdout.writeln(
    '$code: ${keys.length} strings, ${done.length} already translated, '
    '${todo.length} to go',
  );
  if (todo.isEmpty) return;

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  var next = 0;
  var finished = 0;

  Future<void> worker() async {
    while (next < todo.length) {
      final text = todo[next++];
      final translated = await _translate(client, code, text);
      if (translated != null && translated.isNotEmpty && translated != text) {
        done[text] = translated;
      }
      finished++;
      if (finished % 25 == 0) {
        _save(outFile, done);
        stdout.writeln('  $finished / ${todo.length}');
      }
    }
  }

  await Future.wait([for (var i = 0; i < 6; i++) worker()]);
  client.close();
  _save(outFile, done);
  stdout.writeln('Wrote ${done.length} translations of ${keys.length} strings');
}

void _save(File file, Map<String, String> done) {
  file.writeAsStringSync(jsonEncode(done));
}

/// One string, retried a few times. Returns null when the service is busy so
/// the next run can try again instead of storing the English text.
Future<String?> _translate(HttpClient client, String code, String text) async {
  final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
    'client': 'at',
    'sl': 'en',
    'tl': code,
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
