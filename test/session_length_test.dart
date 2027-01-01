import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/session_questions.dart';
import 'package:body_buddies/data/subjects.dart';

/// A session is always seven questions, and the pool never collapses one
/// picture question into another that happens to share its prompt.
///
/// This guards the bug where Picture Play showed "Question 1 of 4": the pool
/// used to de-duplicate by prompt alone, and Picture Play asks one short
/// prompt many times while changing the pictures.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
  });

  test('every subject and level fills a seven question session', () {
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        expect(
          sessionQuestions(subject, level),
          hasLength(questionsPerSession),
          reason: '${subject.name} / ${level.label}',
        );
      }
    }
  });

  test('the pool never holds the same question twice', () {
    for (final subject in allSubjects) {
      for (final level in Level.values) {
        final keys = [
          for (final question in questionPool(subject, level))
            questionKey(question),
        ];
        expect(
          keys.toSet(),
          hasLength(keys.length),
          reason: '${subject.name} / ${level.label} repeats a question',
        );
      }
    }
  });

  test('Picture Play keeps every picture question though prompts repeat', () {
    final pictures = allSubjects.firstWhere((s) => s.id == 'pictures');
    for (final level in Level.values) {
      final pool = questionPool(pictures, level);
      final prompts = {for (final question in pool) question.prompt};
      expect(
        pool,
        hasLength(40),
        reason: 'Picture Play / ${level.label} should keep all 40 questions',
      );
      expect(
        prompts.length,
        lessThan(pool.length),
        reason:
            'Picture Play / ${level.label} should reuse prompts with new '
            'pictures, which is the case this test exists to protect',
      );
    }
  });

  test('the Challenge still asks seven different questions', () {
    final questions = challengeSession(Level.big);
    expect(questions, hasLength(questionsPerSession));
    // One question comes from each of seven subjects. Two subjects may happen
    // to share a prompt ("What comes next?" is in Reasoning and Pictures), so
    // the check uses the whole signature, the same rule sessions de-duplicate
    // with, and never the prompt alone.
    expect(
      {for (final question in questions) questionKey(question)}.length,
      questionsPerSession,
      reason: 'seven different questions, never the same one twice',
    );
  });
}
