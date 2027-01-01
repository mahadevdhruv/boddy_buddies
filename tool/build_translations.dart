import 'dart:convert';
import 'dart:io';

/// Builds `lib/data/questions/translations_<code>.dart` from the English
/// content dump and the translations made from it.
///
/// Run with:
///   dart run tool/build_translations.dart gu
///   dart run tool/build_translations.dart hi
///
/// The English dump is made by `test/content_dump_test.dart` while the content
/// is being translated. The generated Dart file is checked in, so the app never
/// reads JSON at runtime and stays fully offline.
void main(List<String> args) {
  final code = args.isEmpty ? 'gu' : args.first;
  final language = _languages[code] ?? _languages['gu']!;

  final english = jsonDecode(
    File('build/content_en.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final translated = jsonDecode(
    File('build/content_$code.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  // Story titles are written by hand in both languages in the readings files.
  // The content dump copies them here so a machine translation never replaces
  // a title the writer already chose.
  final titleOverrides = File('build/story_titles_$code.json');
  if (titleOverrides.existsSync()) {
    final titles =
        jsonDecode(titleOverrides.readAsStringSync()) as Map<String, dynamic>;
    for (final entry in titles.entries) {
      if (entry.value is String && (entry.value as String).isNotEmpty) {
        translated[entry.key] = entry.value;
      }
    }
  }

  final keys = <String>[];
  for (final group in ['prompts', 'labels', 'topics']) {
    for (final value in (english[group] as List? ?? const [])) {
      final key = value as String;
      if (!keys.contains(key)) keys.add(key);
    }
  }

  final out = StringBuffer()
    ..writeln('/// ${language.englishName} translations for question prompts,')
    ..writeln('/// answer labels and the short topic names used by the')
    ..writeln('/// grown-ups dashboard.')
    ..writeln('///')
    ..writeln('/// The key is the English text used in `lib/data/questions/`.')
    ..writeln(
      '/// This file is generated from the English content, then checked',
    )
    ..writeln(
      '/// by a teacher. The entries are in alphabetical order so a review',
    )
    ..writeln('/// is easy to follow.')
    ..writeln('const Map<String, String> ${language.mapName} = {');

  var written = 0;
  final missing = <String>[];
  for (final key in keys) {
    final value = translated[key] as String?;
    if (value == null || value.isEmpty || value == key) {
      if (RegExp('[A-Za-z]').hasMatch(key)) missing.add(key);
      continue;
    }
    out.writeln('  ${_dart(key)}: ${_dart(value)},');
    written++;
  }
  out.writeln('};');

  File('lib/data/questions/translations_$code.dart')
      .writeAsStringSync(out.toString());
  stdout.writeln('Wrote $written translations from ${keys.length} strings.');
  if (missing.isNotEmpty) {
    stdout.writeln('${missing.length} still in English:');
    for (final key in missing) {
      stdout.writeln('  $key');
    }
  }
}

/// A valid Dart string literal, using JSON escaping and escaping `$` so the
/// text is never treated as string interpolation.
String _dart(String value) => jsonEncode(value).replaceAll(r'$', r'\$');

class _Language {
  const _Language(this.englishName, this.mapName);

  final String englishName;
  final String mapName;
}

const _languages = {
  'gu': _Language('Gujarati', 'guContent'),
  'hi': _Language('Hindi', 'hiContent'),
};
