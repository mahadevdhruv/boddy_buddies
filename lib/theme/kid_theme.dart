import 'package:flutter/material.dart';

import '../data/models.dart';
import 'app_theme.dart';
import 'level_style.dart';

/// The shared "storybook diorama" look: warm paper cards, chunky edges, soft
/// shadows and a bright sky. Everything is drawn with Flutter's own widgets and
/// painters, so the app stays offline and needs no image or font downloads.
///
/// The colours come from the active theme in [AppThemes]. A grown-up picks
/// Meadow Light, Night Garden or Sunset Pop in the grown-ups area; the rest of
/// the app only ever reads these names, so every screen changes together.
class KidColors {
  const KidColors._();

  static KidPalette get palette => AppThemes.palette;

  /// True for Night Garden, where text and icons on the sky must be light.
  static bool get isDark => palette.isDark;

  // Sky and scenery.
  static Color get skyTop => palette.skyTop;
  static Color get skyMid => palette.skyMid;
  static Color get skyBottom => palette.skyBottom;
  static Color get sun => palette.sunGlow;
  static Color get grass => palette.hills[1];
  static Color get grassLight => palette.hills[0];
  static Color get grassDark => palette.hills[2];

  // Paper and ink.
  static Color get cream => palette.surfaceAlt;
  static Color get paper => palette.paper;
  static Color get card => palette.surface;
  static Color get cardBorder => palette.cardBorder;
  static Color get ink => palette.ink;
  static Color get inkSoft => palette.inkSoft;

  // Playful accents.
  static Color get orange => palette.orange;
  static Color get orangeDeep => palette.orangeDeep;
  static Color get teal => palette.teal;
  static Color get pink => palette.pink;
  static Color get purple => palette.purple;
  static Color get blue => palette.blue;
  static Color get gold => palette.gold;
  static Color get red => palette.red;
  static Color get green => palette.green;

  // Reward panels and soft notices.
  static Color get panelTop => palette.panelTop;
  static Color get panelBottom => palette.panelBottom;
  static Color get panelEdge => palette.panelEdge;
  static Color get track => palette.track;
  static Color get lockedTop => palette.lockedTop;
  static Color get lockedBottom => palette.lockedBottom;
  static Color get notice => palette.notice;
  static Color get okSoft => palette.okSoft;
  static Color get okEdge => palette.okEdge;
  static Color get okInk => palette.okInk;
  static Color get warmInk => palette.warmInk;
  static Color get alertInk => palette.alertInk;

  /// Warm gold gradient for the Challenge card and earned stickers.
  static List<Color> get warmGradient => [panelTop, panelBottom];

  /// Grey gradient for anything still locked.
  static List<Color> get lockedGradient => [lockedTop, lockedBottom];

  /// The cream plaque behind the app title.
  static List<Color> get plaqueGradient => [paper, cream];

  /// A card that fades gently into its warmer partner colour.
  static List<Color> get cardGradient => [card, cream];

  /// The depth of the solid edge under a chunky button.
  static double get pressDepth => palette.pressDepth;

  /// Corner roundness for buttons.
  static double get radius => palette.radius;

  /// Corner roundness for the lesson screen at [level]: a little softer for
  /// Little and a little crisper for Big, always on top of the theme's own.
  static double levelRadius(Level level) {
    final value = palette.radius + LevelStyle.of(level).radiusBoost;
    return value.clamp(10.0, 34.0);
  }

  /// The colour a subject tile uses in this theme.
  static Color subjectColor(String subjectId) =>
      palette.subjectColor(subjectId);

  /// The painted backdrop for a screen mood in this theme.
  static SceneTone scene(SceneMood mood) => palette.scene(mood);

  /// Makes a colour lighter (positive [amount]) or darker (negative).
  static Color shade(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  /// A dark or light text colour that reads well on [background].
  ///
  /// The dark option is fixed, not the theme's ink: Night Garden's ink is light,
  /// and light text on a bright orange button would be hard to read. White is
  /// kept unless the dark option is clearly better, so the familiar white-on-
  /// green buttons stay as they are.
  static Color readableOn(Color background) {
    const dark = Color(0xFF2F3E46);
    final onDark = _contrast(background, dark);
    final onLight = _contrast(background, Colors.white);
    return onDark > onLight * 1.2 ? dark : Colors.white;
  }

  /// WCAG contrast ratio, used only to pick a readable text colour.
  static double _contrast(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final hi = la > lb ? la : lb;
    final lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  /// The top-to-bottom gradient used on subject tiles and buttons.
  static LinearGradient tileGradient(Color base) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [shade(base, 0.16), base, shade(base, -0.10)],
    stops: const [0.0, 0.55, 1.0],
  );

  /// The bright face of a button.
  static LinearGradient faceGradient(Color base) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [shade(base, 0.14), base],
  );

  /// The extruded "side" of a card or button, plus a soft ambient shadow.
  static List<BoxShadow> lift(Color base, {double depth = 6}) => [
    BoxShadow(
      color: shade(base, -0.22),
      offset: Offset(0, depth),
      blurRadius: 0,
    ),
    BoxShadow(
      color: const Color(0x1F000000),
      offset: Offset(0, depth + 7),
      blurRadius: 16,
      spreadRadius: -4,
    ),
  ];

  /// A softer shadow for cards that sit flat on the page.
  static const List<BoxShadow> soft = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 6), blurRadius: 16),
  ];
}

/// Builds the app-wide Material theme around the active [KidPalette].
class KidTheme {
  const KidTheme._();

  /// The theme for [theme], so switching looks is one rebuild with no restart.
  ///
  /// [level] makes the whole app a little softer for Little and a little
  /// crisper for Big. [highLegibility] adds room between letters, words and
  /// lines and one extra point of size, for a child who finds reading hard.
  /// The phone's own font is kept: bundling a Latin-only font would make
  /// Gujarati fall back to a different face mid-sentence.
  static ThemeData of(
    AppTheme theme, {
    Level level = Level.middle,
    bool highLegibility = false,
  }) {
    final p = AppPalettes.of(theme);
    final radius = (p.radius + LevelStyle.of(level).radiusBoost).clamp(
      10.0,
      34.0,
    );
    final boost = LevelStyle.of(level).radiusBoost;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: p.accent,
          brightness: p.brightness,
        ).copyWith(
          primary: p.accent,
          onPrimary: p.accentInk,
          secondary: p.orange,
          surface: p.surface,
          onSurface: p.ink,
          error: p.red,
        );

    // One helper so every style grows in the same way when the grown-up turns
    // on the roomier text.
    TextStyle type(
      double size,
      FontWeight weight,
      Color color, {
      double? height,
    }) => TextStyle(
      fontSize: size + (highLegibility ? 1 : 0),
      fontWeight: weight,
      color: color,
      height: highLegibility ? height ?? 1.45 : height,
      letterSpacing: highLegibility ? 0.5 : null,
      wordSpacing: highLegibility ? 1.6 : null,
    );

    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = base.textTheme
        .apply(bodyColor: p.ink, displayColor: p.ink)
        .copyWith(
          headlineMedium: type(28, FontWeight.w900, p.ink),
          titleLarge: type(20, FontWeight.w800, p.ink),
          titleMedium: type(17, FontWeight.w700, p.ink),
          bodyMedium: type(15, FontWeight.w400, p.ink),
          bodySmall: type(13, FontWeight.w400, p.inkSoft),
        );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: p.ink,
        iconTheme: IconThemeData(color: p.ink),
        titleTextStyle: type(20, FontWeight.w900, p.ink),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26 + boost),
          side: BorderSide(color: p.cardBorder, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30 + boost),
          side: BorderSide(color: p.cardBorder, width: 1.5),
        ),
        titleTextStyle: type(21, FontWeight.w900, p.ink),
        contentTextStyle: type(16, FontWeight.w400, p.ink),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceAlt,
        selectedColor: p.accent.withValues(alpha: p.isDark ? 0.34 : 0.20),
        side: BorderSide(color: p.cardBorder, width: 1.5),
        labelStyle: type(13, FontWeight.w700, p.ink),
        secondaryLabelStyle: type(13, FontWeight.w800, p.ink),
        checkmarkColor: p.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: type(16, FontWeight.w800, p.ink),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          textStyle: type(16, FontWeight.w800, p.ink),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: p.cardBorder, width: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: type(14, FontWeight.w800, p.accent),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: p.ink),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.ink,
        contentTextStyle: type(15, FontWeight.w600, p.surface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18 + boost),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.cardBorder,
        space: 1,
        thickness: 1,
      ),
      listTileTheme: ListTileThemeData(iconColor: p.inkSoft, textColor: p.ink),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? p.accent : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accent.withValues(alpha: 0.45)
              : null,
        ),
      ),
    );
  }

  /// Meadow Light, kept for older call sites and tests.
  static ThemeData light() => of(AppTheme.meadow);
}
