import 'dart:convert';
import 'dart:io';

import 'package:body_buddies/data/questions/translations_gu.dart';
import 'package:body_buddies/data/questions/translations_hi.dart';

/// Copies the checked-in translations back into `build/content_<code>.json` so
/// `tool/translate_content.dart` only has to fetch the strings that are new
/// since the last run.
///
/// ```sh
/// dart run tool/seed_content.dart gu
/// dart run tool/seed_content.dart hi
/// ```
///
/// Without this step a fresh checkout would ask the translation service for
/// every string again, even though the answers are already reviewed and stored
/// in `lib/data/questions/translations_<code>.dart`.
void main(List<String> args) {
  final code = args.isEmpty ? 'gu' : args.first;
  final done = switch (code) {
    'hi' => hiContent,
    _ => guContent,
  };
  final file = File('build/content_$code.json');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(jsonEncode(done));
  stdout.writeln('Seeded ${done.length} existing $code translations');
}
