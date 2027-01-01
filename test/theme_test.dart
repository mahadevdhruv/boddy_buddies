import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:body_buddies/data/models.dart';
import 'package:body_buddies/data/progress.dart';
import 'package:body_buddies/data/strings.dart';
import 'package:body_buddies/screens/home_screen.dart';
import 'package:body_buddies/screens/parent_screen.dart';
import 'package:body_buddies/theme/app_theme.dart';
import 'package:body_buddies/theme/kid_theme.dart';

/// Checks the three looks: Meadow Light, Night Garden and Sunset Pop.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.load();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
  });

  test('Meadow Light is the look a new phone starts with', () {
    expect(Progress.instance.appTheme, AppTheme.meadow);
    expect(AppThemes.active, AppTheme.meadow);
    expect(KidColors.isDark, isFalse);
  });

  test('a chosen look is saved and comes back after a restart', () async {
    await Progress.instance.setAppTheme(AppTheme.night);
    expect(Progress.instance.appTheme, AppTheme.night);
    expect(AppThemes.active, AppTheme.night);

    // Simulate the app starting again with the saved setting.
    await Progress.instance.load();
    expect(Progress.instance.appTheme, AppTheme.night);
    expect(AppThemes.active, AppTheme.night);
    expect(KidColors.isDark, isTrue);
  });

  test('an unknown saved look falls back to Meadow Light', () async {
    SharedPreferences.setMockInitialValues({'app_theme': 'rainbow'});
    await Progress.instance.load();
    expect(Progress.instance.appTheme, AppTheme.meadow);
    expect(AppThemes.active, AppTheme.meadow);
  });

  test('changing the look tells every screen to rebuild', () async {
    var notified = 0;
    void listener() => notified++;
    Progress.instance.addListener(listener);
    addTearDown(() => Progress.instance.removeListener(listener));

    await Progress.instance.setAppTheme(AppTheme.sunset);
    expect(notified, greaterThan(0));
    expect(KidColors.ink, AppPalettes.sunset.ink);
  });

  test('the colours follow the active look', () async {
    await Progress.instance.setAppTheme(AppTheme.night);
    expect(KidColors.card, AppPalettes.night.surface);
    expect(KidColors.ink, AppPalettes.night.ink);
    expect(KidColors.cardBorder, AppPalettes.night.cardBorder);
    expect(KidColors.subjectColor('maths'), AppPalettes.night.subjects[0]);

    await Progress.instance.setAppTheme(AppTheme.sunset);
    expect(KidColors.ink, AppPalettes.sunset.ink);
    expect(KidColors.pressDepth, AppPalettes.sunset.pressDepth);
  });

  test('every look is complete', () {
    for (final palette in AppPalettes.all) {
      expect(palette.subjects, hasLength(12), reason: '${palette.theme}');
      expect(palette.pressDepth, greaterThan(0));
      expect(palette.radius, greaterThan(0));
      for (final mood in SceneMood.values) {
        final tone = palette.scene(mood);
        expect(tone.sky, hasLength(3), reason: '${palette.theme} $mood');
        expect(tone.water, hasLength(3));
        expect(tone.bokeh, isNotEmpty);
      }
      // Night Garden is the only dark look, and only it has a moon.
      expect(palette.isDark, palette.theme == AppTheme.night);
      expect(palette.starry, palette.theme == AppTheme.night);
    }
  });

  test('every look keeps its words readable', () {
    double contrast(Color a, Color b) {
      final la = a.computeLuminance();
      final lb = b.computeLuminance();
      final hi = la > lb ? la : lb;
      final lo = la > lb ? lb : la;
      return (hi + 0.05) / (lo + 0.05);
    }

    void check(KidPalette p, String what, Color fg, Color bg, double min) {
      expect(
        contrast(fg, bg),
        greaterThanOrEqualTo(min),
        reason: '${p.theme.name}: $what',
      );
    }

    for (final p in AppPalettes.all) {
      // Body text on every paper and panel the app draws.
      check(p, 'ink on background', p.ink, p.background, 4.5);
      check(p, 'ink on surface', p.ink, p.surface, 4.5);
      check(p, 'ink on surfaceAlt', p.ink, p.surfaceAlt, 4.5);
      check(p, 'inkSoft on surface', p.inkSoft, p.surface, 4.5);
      check(p, 'ink on panelTop', p.ink, p.panelTop, 4.5);
      check(p, 'ink on panelBottom', p.ink, p.panelBottom, 4.5);
      check(p, 'ink on lockedTop', p.ink, p.lockedTop, 4.5);
      check(p, 'ink on lockedBottom', p.ink, p.lockedBottom, 4.5);
      // Feedback and notes: bold, but smaller, so 4.5 for the green ones.
      check(p, 'okInk on okSoft', p.okInk, p.okSoft, 4.5);
      check(p, 'alertInk on surface', p.alertInk, p.surface, 4.5);
      check(p, 'warmInk on notice', p.warmInk, p.notice, 3.0);
      // Text on the theme's own accent (filled buttons, chips).
      check(p, 'accentInk on accent', p.accentInk, p.accent, 3.0);
      // The big, bold subject names on their toy-block tiles.
      for (var i = 0; i < p.subjects.length; i++) {
        check(
          p,
          'subject $i name',
          KidColors.readableOn(p.subjects[i]),
          p.subjects[i],
          3.0,
        );
      }
    }
  });

  test('the Material theme matches the chosen look', () {
    final meadow = KidTheme.of(AppTheme.meadow);
    expect(meadow.brightness, Brightness.light);
    expect(meadow.scaffoldBackgroundColor, AppPalettes.meadow.background);

    final night = KidTheme.of(AppTheme.night);
    expect(night.brightness, Brightness.dark);
    expect(night.scaffoldBackgroundColor, AppPalettes.night.background);
    expect(night.colorScheme.onSurface, AppPalettes.night.ink);

    final sunset = KidTheme.of(AppTheme.sunset);
    expect(sunset.brightness, Brightness.light);
    expect(sunset.scaffoldBackgroundColor, AppPalettes.sunset.background);
  });

  test('roomier letters are saved and come back after a restart', () async {
    expect(Progress.instance.highLegibility, isFalse);
    await Progress.instance.setHighLegibility(true);
    expect(Progress.instance.highLegibility, isTrue);

    // Simulate the app starting again with the saved setting.
    await Progress.instance.load();
    expect(Progress.instance.highLegibility, isTrue);

    await Progress.instance.setHighLegibility(false);
    await Progress.instance.load();
    expect(Progress.instance.highLegibility, isFalse);
  });

  test('roomier letters widen the spaces and grow the text a little', () {
    final normal = KidTheme.of(AppTheme.meadow).textTheme.bodyMedium!;
    final roomy = KidTheme.of(
      AppTheme.meadow,
      highLegibility: true,
    ).textTheme.bodyMedium!;

    expect(normal.letterSpacing, isNull);
    expect(roomy.letterSpacing, 0.5);
    expect(normal.wordSpacing, isNull);
    expect(roomy.wordSpacing, 1.6);
    expect(roomy.fontSize, normal.fontSize! + 1);
    expect(roomy.height, 1.45);
    expect(roomy.height, greaterThan(normal.height ?? 1.0));
    // The phone's own font is kept: bundling a Latin-only font would make
    // Gujarati fall back to a different face mid-sentence.
    expect(roomy.fontFamily, normal.fontFamily);
  });

  test('the lesson corners soften for Little and sharpen for Big', () {
    double cardRadius(AppTheme theme, Level level) {
      final shape =
          KidTheme.of(theme, level: level).cardTheme.shape
              as RoundedRectangleBorder;
      return (shape.borderRadius as BorderRadius).topLeft.x;
    }

    for (final theme in AppTheme.values) {
      final little = cardRadius(theme, Level.little);
      final middle = cardRadius(theme, Level.middle);
      final big = cardRadius(theme, Level.big);
      expect(little, greaterThan(middle), reason: theme.name);
      expect(big, lessThan(middle), reason: theme.name);
    }

    // The named helper screens use follows the same rule.
    AppThemes.activate(AppTheme.meadow);
    expect(
      KidColors.levelRadius(Level.little),
      greaterThan(KidColors.levelRadius(Level.big)),
    );
    AppThemes.activate(AppTheme.meadow);
  });

  test('the look is named in both languages', () async {
    for (final theme in AppTheme.values) {
      final english = Strings(AppLanguage.english).themeName(theme);
      final gujarati = Strings(AppLanguage.gujarati).themeName(theme);
      expect(english, isNotEmpty);
      expect(gujarati, isNotEmpty);
      expect(gujarati, isNot(english));
    }
    // The three names are all different, so the previews never look alike.
    final names = {
      for (final theme in AppTheme.values)
        Strings(AppLanguage.english).themeName(theme),
    };
    expect(names, hasLength(AppTheme.values.length));
  });

  testWidgets('a grown-up can pick a look in Settings', (tester) async {
    // All three looks come with the unlock, so start from the full app.
    await Progress.instance.setOwnsFull(true);
    // A tall surface keeps every Settings card built, so the previews below the
    // fold exist and can be tapped without a scrolling finder.
    tester.view.physicalSize = const Size(411, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: KidTheme.of(AppTheme.meadow),
        home: const ParentScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // The Settings tab is the second of the two tabs.
    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    // The tab slides across, so one more frame settles the new page.
    await tester.pump(const Duration(milliseconds: 400));

    // All three previews are shown by name.
    expect(find.text('Meadow Light'), findsOneWidget);
    expect(find.text('Night Garden'), findsOneWidget);
    expect(find.text('Sunset Pop'), findsOneWidget);

    await tester.ensureVisible(find.text('Night Garden'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Night Garden'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(Progress.instance.appTheme, AppTheme.night);
    expect(KidColors.isDark, isTrue);
    expect(KidColors.card, AppPalettes.night.surface);

    AppThemes.activate(AppTheme.meadow);
  });

  testWidgets('a grown-up can turn on roomier letters in Settings', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: KidTheme.of(AppTheme.meadow),
        home: const ParentScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Settings'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    final toggle = find.text(Strings(AppLanguage.english).highLegibility);
    await tester.dragUntilVisible(
      toggle,
      find.byType(ListView),
      const Offset(0, -240),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(Progress.instance.highLegibility, isFalse);
    await tester.tap(toggle);
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
    expect(Progress.instance.highLegibility, isTrue);

    // Leave the shared setting off for the next test file.
    await Progress.instance.setHighLegibility(false);
  });

  testWidgets('the home screen builds in every look', (tester) async {
    tester.view.physicalSize = const Size(411, 891);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final theme in AppTheme.values) {
      AppThemes.activate(theme);
      await tester.pumpWidget(
        MaterialApp(theme: KidTheme.of(theme), home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull, reason: '${theme.name} home');
      expect(find.text('Maths'), findsOneWidget);
      expect(
        KidColors.card,
        AppPalettes.of(theme).surface,
        reason: '${theme.name} card colour',
      );
    }

    // Leave the shared palette on the default for the next test file.
    AppThemes.activate(AppTheme.meadow);
  });
}
