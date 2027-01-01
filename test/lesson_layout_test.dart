import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/subjects.dart';
import 'package:body_buddies/screens/session_screen.dart';

/// A lesson is one screen.
///
/// A device report showed the second row of answer cards hiding under the
/// feedback bar, so a picture the child was asked to tap was not there. These
/// tests check every answer card on a short phone, a common phone and a tall
/// one, at the normal text size and with large text.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'home_buddy': 'Milo'});
    await Progress.instance.load();
  });

  final pictures = allSubjects.firstWhere((s) => s.id == 'pictures');

  /// Three pictures, the usual picture question.
  Question threePictures() => Question(
    prompt: 'Which one does not belong?',
    options: const [
      Option('Triangle', emoji: '🔺'),
      Option('Red square', emoji: '🟥'),
      Option('Blue circle', emoji: '🔵'),
    ],
    answer: 0,
    topic: 'Odd one out',
    picturesOnly: true,
  );

  /// Four pictures, the widest answer set the app allows.
  Question fourPictures() => Question(
    prompt: 'Which one does not belong?',
    options: const [
      Option('Triangle', emoji: '🔺'),
      Option('Red square', emoji: '🟥'),
      Option('Blue circle', emoji: '🔵'),
      Option('Star', emoji: '⭐'),
    ],
    answer: 0,
    topic: 'Odd one out',
    picturesOnly: true,
  );

  /// A pattern question, which draws the tallest picture line.
  Question pattern() => Question(
    prompt: 'What comes next?',
    options: const [
      Option('Star', emoji: '⭐'),
      Option('Moon', emoji: '🌙'),
      Option('Sun', emoji: '☀️'),
    ],
    answer: 0,
    visual: '⭐ ⭐ 🌙 ⭐ ⭐ ⭐ 🌙 ❓',
    topic: 'Patterns',
    picturesOnly: true,
  );

  /// Four words, so the labels take the room the pictures do not.
  Question fourWords() => Question(
    prompt: 'Which one is used for measuring time?',
    options: const [
      Option('A clock'),
      Option('A ruler'),
      Option('A scale'),
      Option('A cup'),
    ],
    answer: 0,
    topic: 'Sorting',
  );

  Future<void> pumpLesson(
    WidgetTester tester, {
    required Size size,
    required double textScale,
    required Level level,
    required Question question,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: SessionScreen(
          subject: pictures,
          level: level,
          questions: [question],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  /// Checks that every answer card the child can see is inside the screen.
  void expectAllCardsOnScreen(
    WidgetTester tester, {
    required Size size,
    required Question question,
    required int shown,
  }) {
    expect(tester.takeException(), isNull);
    var found = 0;
    for (var i = 0; i < question.options.length; i++) {
      final finder = find.bySemanticsLabel(question.options[i].label);
      if (finder.evaluate().isEmpty) continue;
      found++;
      final rect = tester.getRect(finder);
      final where =
          '${question.options[i].label} on ${size.width}x'
          '${size.height}';
      expect(rect.left, greaterThanOrEqualTo(-0.5), reason: where);
      expect(rect.right, lessThanOrEqualTo(size.width + 0.5), reason: where);
      expect(rect.top, greaterThanOrEqualTo(-0.5), reason: where);
      expect(
        rect.bottom,
        lessThanOrEqualTo(size.height + 0.5),
        reason: '$where is not on the screen',
      );
    }
    expect(found, shown, reason: 'every answer card should be drawn');

    // The picture is the answer on a picture-only card, so it must sit inside
    // its own card rather than spill past the edge of a narrow one.
    for (final option in question.options) {
      if (option.emoji == null) continue;
      final picture = find.text(option.emoji!);
      if (picture.evaluate().isEmpty) continue;
      final card = find
          .ancestor(of: picture, matching: find.byType(AnimatedContainer))
          .first;
      final cardRect = tester.getRect(card);
      final pictureRect = tester.getRect(picture);
      final where = '${option.label} picture on ${size.width}x${size.height}';
      expect(
        pictureRect.left,
        greaterThanOrEqualTo(cardRect.left - 0.5),
        reason: '$where spills past the left edge of its card',
      );
      expect(
        pictureRect.right,
        lessThanOrEqualTo(cardRect.right + 0.5),
        reason: '$where spills past the right edge of its card',
      );
      // The phone draws an emoji in a box wider than its font size, so a picture
      // whose box fills the card is cut off on the right and looks off-centre.
      // The picture's box must therefore keep clear of the card's edges, and it
      // must be in the middle of the card.
      expect(
        pictureRect.left - cardRect.left,
        greaterThanOrEqualTo(5),
        reason: '$where is flush against the left of its card',
      );
      expect(
        cardRect.right - pictureRect.right,
        greaterThanOrEqualTo(5),
        reason: '$where is flush against the right of its card',
      );
      expect(
        pictureRect.center.dx - cardRect.center.dx,
        closeTo(0, 1.5),
        reason: '$where is not in the middle of its card',
      );
    }
  }

  const sizes = [
    // The smallest phone the project tests against, a common phone, and the
    // test device (360 x 804 dp).
    Size(320, 568),
    Size(360, 640),
    Size(360, 804),
  ];

  for (final size in sizes) {
    for (final scale in [1.0, 1.3]) {
      final tag =
          '${size.width.toInt()}x${size.height.toInt()} '
          'text ${scale}x';

      testWidgets('three picture answers fit one screen ($tag)', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        for (final level in Level.values) {
          await pumpLesson(
            tester,
            size: size,
            textScale: scale,
            level: level,
            question: threePictures(),
          );
          expectAllCardsOnScreen(
            tester,
            size: size,
            question: threePictures(),
            shown: 3,
          );
        }
        handle.dispose();
      });

      testWidgets('a pattern answer fits one screen ($tag)', (tester) async {
        final handle = tester.ensureSemantics();
        for (final level in Level.values) {
          await pumpLesson(
            tester,
            size: size,
            textScale: scale,
            level: level,
            question: pattern(),
          );
          expectAllCardsOnScreen(
            tester,
            size: size,
            question: pattern(),
            shown: 3,
          );
        }
        handle.dispose();
      });

      testWidgets('four picture answers fit one screen ($tag)', (tester) async {
        final handle = tester.ensureSemantics();
        for (final level in [Level.middle, Level.big]) {
          await pumpLesson(
            tester,
            size: size,
            textScale: scale,
            level: level,
            question: fourPictures(),
          );
          expectAllCardsOnScreen(
            tester,
            size: size,
            question: fourPictures(),
            shown: 4,
          );
        }
        handle.dispose();
      });

      testWidgets('four word answers fit one screen ($tag)', (tester) async {
        final handle = tester.ensureSemantics();
        for (final level in [Level.middle, Level.big]) {
          await pumpLesson(
            tester,
            size: size,
            textScale: scale,
            level: level,
            question: fourWords(),
          );
          expectAllCardsOnScreen(
            tester,
            size: size,
            question: fourWords(),
            shown: 4,
          );
        }
        handle.dispose();
      });
    }
  }
}
