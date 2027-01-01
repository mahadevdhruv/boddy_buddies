import 'package:flutter/material.dart';

import '../data/models.dart';

/// The mood of the painted backdrop behind a screen.
///
/// It lives here so a theme can decide what each mood looks like. Screens keep
/// importing `widgets/scene_background.dart`, which re-exports this enum.
enum SceneMood {
  /// Bright morning: sun, drifting clouds and rolling green hills.
  day,

  /// A slightly softer day, used behind lessons.
  meadow,

  /// Sky over water, used by Milo's World.
  ocean,

  /// Warm evening colours, used by Teach Milo.
  sunset,

  /// A calm, almost plain page for the grown-ups area.
  calm,
}

/// The colours one [SceneMood] is painted with.
///
/// A theme supplies a tone for each mood, so Night Garden can paint a starry
/// sky while Meadow Light keeps its sunny one.
@immutable
class SceneTone {
  const SceneTone({
    required this.sky,
    required this.hills,
    required this.sunCore,
    required this.sunGlow,
    required this.cloud,
    required this.water,
    required this.bokeh,
    this.starry = false,
  });

  /// Top, middle and bottom of the sky gradient.
  final List<Color> sky;

  /// Far, middle and near hills.
  final List<Color> hills;

  final Color sunCore;
  final Color sunGlow;
  final Color cloud;

  /// The three water bands used by Milo's World.
  final List<Color> water;

  /// The five soft spots behind the grown-ups area.
  final List<Color> bokeh;

  /// Night Garden paints a moon and little stars instead of a sun.
  final bool starry;
}

/// One complete look for Milo's Learning Club.
///
/// The three palettes follow the supplied design (Meadow Light, Night Garden
/// and Sunset Pop) but reuse the app's existing storybook widgets. Fonts stay
/// the phone's own font: the app must work offline, so it cannot download
/// Google Fonts, and bundling a Latin-only font would make Gujarati fall back
/// inconsistently.
@immutable
class KidPalette {
  const KidPalette({
    required this.theme,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.paper,
    required this.ink,
    required this.inkSoft,
    required this.accent,
    required this.accentInk,
    required this.star,
    required this.track,
    required this.orange,
    required this.orangeDeep,
    required this.teal,
    required this.pink,
    required this.purple,
    required this.blue,
    required this.gold,
    required this.red,
    required this.green,
    required this.pressDepth,
    required this.radius,
    required this.subjects,
    required this.skyTop,
    required this.skyMid,
    required this.skyBottom,
    required this.oceanSky,
    required this.sunsetSky,
    required this.calmSky,
    required this.hills,
    required this.sunsetHills,
    required this.sunCore,
    required this.sunGlow,
    required this.cloud,
    required this.water,
    required this.bokeh,
    this.starry = false,
  });

  final AppTheme theme;
  final Brightness brightness;

  /// The page behind everything.
  final Color background;

  /// Cards and sheets.
  final Color surface;

  /// A slightly warmer card, used inside cards and behind lists.
  final Color surfaceAlt;

  /// The brightest paper, used for the title plaque.
  final Color paper;

  /// Main text.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// The theme's own colour, used for selected things and the accent bar.
  final Color accent;

  /// Text drawn on [accent].
  final Color accentInk;

  /// Stars, badges and warm panels.
  final Color star;

  /// An unfilled progress track.
  final Color track;

  // Playful accents. Each theme gives them its own temperature.
  final Color orange;
  final Color orangeDeep;
  final Color teal;
  final Color pink;
  final Color purple;
  final Color blue;
  final Color gold;
  final Color red;
  final Color green;

  /// How thick the solid "press" edge under a chunky button looks.
  final double pressDepth;

  /// Corner roundness for buttons and small cards.
  final double radius;

  /// Maths, English, General Knowledge, Reasoning, Science, Coding, Music,
  /// Geography — in the same order as `allSubjects`.
  final List<Color> subjects;

  // Scene colours. See [scene].
  final Color skyTop;
  final Color skyMid;
  final Color skyBottom;
  final List<Color> oceanSky;
  final List<Color> sunsetSky;
  final List<Color> calmSky;
  final List<Color> hills;
  final List<Color> sunsetHills;
  final Color sunCore;
  final Color sunGlow;
  final Color cloud;
  final List<Color> water;
  final List<Color> bokeh;
  final bool starry;

  bool get isDark => brightness == Brightness.dark;

  /// A soft border for cards: white in the light themes, a faint light line in
  /// Night Garden.
  Color get cardBorder =>
      isDark ? const Color(0x24FFFFFF) : const Color(0xBFFFFFFF);

  /// The warm gold panel used by the Challenge card and reward notes.
  Color get panelTop => Color.lerp(surface, star, isDark ? 0.16 : 0.14)!;
  Color get panelBottom => Color.lerp(surface, star, isDark ? 0.34 : 0.42)!;

  /// The edge of a warm panel.
  Color get panelEdge => star;

  /// The grey card used for locked islands, games and outfits.
  Color get lockedTop => Color.lerp(surface, ink, 0.06)!;
  Color get lockedBottom => Color.lerp(surface, ink, 0.14)!;

  /// A gentle notice box, used for the missing-voice note.
  Color get notice => Color.lerp(surface, orange, isDark ? 0.14 : 0.16)!;

  /// A soft green box behind a correct answer.
  Color get okSoft => Color.lerp(surface, green, isDark ? 0.18 : 0.16)!;

  /// The edge of a correct-answer box.
  Color get okEdge => Color.lerp(surface, green, 0.55)!;

  /// Text on a soft green "correct" panel: dark green in the light themes,
  /// a light mint in Night Garden.
  Color get okInk => Color.lerp(ink, green, isDark ? 0.55 : 0.45)!;

  /// Text on a warm gold panel (bonus stars, the Challenge round).
  Color get warmInk => isDark ? Color.lerp(ink, orange, 0.45)! : orangeDeep;

  /// A gentle red for "time is up" and grown-up notes. Never used for a
  /// child's wrong answer, which stays friendly.
  Color get alertInk => Color.lerp(red, ink, isDark ? 0.15 : 0.45)!;

  /// The colour of a subject tile in this theme.
  Color subjectColor(String subjectId) {
    const order = [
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
    final index = order.indexOf(subjectId);
    return index < 0 ? accent : subjects[index];
  }

  /// The painted backdrop for [mood] in this theme.
  SceneTone scene(SceneMood mood) {
    switch (mood) {
      case SceneMood.day:
      case SceneMood.meadow:
        return SceneTone(
          sky: [skyTop, skyMid, skyBottom],
          hills: hills,
          sunCore: sunCore,
          sunGlow: sunGlow,
          cloud: cloud,
          water: water,
          bokeh: bokeh,
          starry: starry,
        );
      case SceneMood.ocean:
        return SceneTone(
          sky: oceanSky,
          hills: hills,
          sunCore: sunCore,
          sunGlow: sunGlow,
          cloud: cloud,
          water: water,
          bokeh: bokeh,
          starry: starry,
        );
      case SceneMood.sunset:
        return SceneTone(
          sky: sunsetSky,
          hills: sunsetHills,
          sunCore: sunCore,
          sunGlow: sunGlow,
          cloud: cloud,
          water: water,
          bokeh: bokeh,
          starry: starry,
        );
      case SceneMood.calm:
        return SceneTone(
          sky: calmSky,
          hills: hills,
          sunCore: sunCore,
          sunGlow: sunGlow,
          cloud: cloud,
          water: water,
          bokeh: bokeh,
          starry: starry,
        );
    }
  }
}

/// The three themes from the supplied design.
abstract final class AppPalettes {
  static const meadow = KidPalette(
    theme: AppTheme.meadow,
    brightness: Brightness.light,
    background: Color(0xFFEEF6E8),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFFCF2),
    paper: Color(0xFFFFFDF5),
    ink: Color(0xFF1F3B2C),
    inkSoft: Color(0xFF4F6B58),
    accent: Color(0xFF3E9B5A),
    accentInk: Color(0xFFFFFFFF),
    star: Color(0xFFF2A93B),
    track: Color(0xFFE3EFDB),
    orange: Color(0xFFE8833A),
    orangeDeep: Color(0xFFC96A24),
    teal: Color(0xFF2E9E8F),
    pink: Color(0xFFE86A8A),
    purple: Color(0xFF8B5CC7),
    blue: Color(0xFF3A7BD5),
    gold: Color(0xFFF2A93B),
    red: Color(0xFFE0645C),
    green: Color(0xFF3E9B5A),
    pressDepth: 5,
    radius: 18,
    // Chosen with docs/colour_check.md: every pair stays apart for protan,
    // deutan and tritan eyes, and every tile keeps 3:1 with its label.
    subjects: [
      Color(0xFF3A7BD5),
      Color(0xFFE8833A),
      Color(0xFF2E8B57),
      Color(0xFF8B5CC7),
      Color(0xFF2A9D8F),
      Color(0xFF283593),
      Color(0xFFD4517E),
      Color(0xFF0E8A9C),
      Color(0xFF4F6D2A),
      Color(0xFFB0452B),
      Color(0xFF6D4C41),
      Color(0xFF37474F),
    ],
    skyTop: Color(0xFF9BD8F5),
    skyMid: Color(0xFFCDEFFF),
    skyBottom: Color(0xFFFFF4D8),
    oceanSky: [Color(0xFF7FCBEF), Color(0xFFB6E7FA), Color(0xFFE8FBFF)],
    sunsetSky: [Color(0xFFFFB870), Color(0xFFFFD9A3), Color(0xFFFFF1D9)],
    calmSky: [Color(0xFFF4FAFF), Color(0xFFEFF8EC), Color(0xFFFDFBF2)],
    hills: [Color(0xFFBFE8A8), Color(0xFF8FD97A), Color(0xFF5FBF54)],
    sunsetHills: [Color(0xFFB9D8A4), Color(0xFF8FCB86), Color(0xFF6FB86A)],
    sunCore: Color(0xFFFFF6C8),
    sunGlow: Color(0xFFFFE082),
    cloud: Color(0xFFFFFFFF),
    water: [Color(0xFF8FE3DE), Color(0xFF62D2CB), Color(0xFF3FBDB8)],
    bokeh: [
      Color(0xFFCDEFFF),
      Color(0xFFFFE9C4),
      Color(0xFFDFF3DA),
      Color(0xFFFFD9E2),
      Color(0xFFE7E2FF),
    ],
  );

  static const night = KidPalette(
    theme: AppTheme.night,
    brightness: Brightness.dark,
    background: Color(0xFF14213D),
    surface: Color(0xFF1F2F52),
    surfaceAlt: Color(0xFF25375C),
    paper: Color(0xFF22345A),
    ink: Color(0xFFF4F1E8),
    inkSoft: Color(0xFFA9B6D3),
    accent: Color(0xFF2EC4B6),
    accentInk: Color(0xFF14213D),
    star: Color(0xFFF2B84B),
    track: Color(0xFF14213D),
    orange: Color(0xFFE9A23B),
    orangeDeep: Color(0xFFC77F22),
    teal: Color(0xFF2EC4B6),
    pink: Color(0xFFE76F8A),
    purple: Color(0xFF9B5DE5),
    blue: Color(0xFF4C6FFF),
    gold: Color(0xFFF2B84B),
    red: Color(0xFFE0645C),
    green: Color(0xFF2A9D8F),
    pressDepth: 5,
    radius: 22,
    // See docs/colour_check.md: the science, coding and geography tiles were
    // too close to their neighbours for colour-blind eyes.
    subjects: [
      Color(0xFF4C6FFF),
      Color(0xFFE76F51),
      Color(0xFF2A9D8F),
      Color(0xFF9B5DE5),
      Color(0xFF0E7C72),
      Color(0xFF283593),
      Color(0xFFE76F8A),
      Color(0xFF1F6F78),
      Color(0xFF8BC34A),
      Color(0xFFC2763B),
      Color(0xFFB08968),
      Color(0xFF64B5F6),
    ],
    skyTop: Color(0xFF0B1730),
    skyMid: Color(0xFF16264A),
    skyBottom: Color(0xFF1E2F52),
    oceanSky: [Color(0xFF08152B), Color(0xFF10223F), Color(0xFF16324F)],
    sunsetSky: [Color(0xFF2A1B3D), Color(0xFF4A2A4E), Color(0xFF6B3B4E)],
    calmSky: [Color(0xFF101D36), Color(0xFF14213D), Color(0xFF182848)],
    hills: [Color(0xFF1B3A45), Color(0xFF204A4E), Color(0xFF2A5B52)],
    sunsetHills: [Color(0xFF2A3247), Color(0xFF332F45), Color(0xFF3D2F42)],
    sunCore: Color(0xFFF4F1E8),
    sunGlow: Color(0xFFA9B6D3),
    cloud: Color(0xFFA9B6D3),
    water: [Color(0xFF14405C), Color(0xFF0F334B), Color(0xFF0B2639)],
    bokeh: [
      Color(0xFF4C6FFF),
      Color(0xFFF2B84B),
      Color(0xFF2EC4B6),
      Color(0xFF9B5DE5),
      Color(0xFFE76F8A),
    ],
    starry: true,
  );

  static const sunset = KidPalette(
    theme: AppTheme.sunset,
    brightness: Brightness.light,
    background: Color(0xFFFFF1E6),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFFFF7EE),
    paper: Color(0xFFFFFBF4),
    ink: Color(0xFF3D1F2E),
    inkSoft: Color(0xFF8A5A6E),
    accent: Color(0xFFFF5E5B),
    accentInk: Color(0xFF3D1F2E),
    star: Color(0xFFFFD166),
    track: Color(0xFFFDE2D2),
    orange: Color(0xFFFF7A59),
    orangeDeep: Color(0xFFE0522F),
    teal: Color(0xFF2F9E8F),
    pink: Color(0xFFFF5E8A),
    purple: Color(0xFF6C4AB6),
    blue: Color(0xFF4C8BE0),
    gold: Color(0xFFFFD166),
    red: Color(0xFFFF5E5B),
    green: Color(0xFF2F9E8F),
    pressDepth: 7,
    radius: 20,
    // See docs/colour_check.md: the science, coding and geography tiles were
    // too close to their neighbours for colour-blind eyes.
    subjects: [
      Color(0xFFFF7A59),
      Color(0xFF6C4AB6),
      Color(0xFFFFB23F),
      Color(0xFF2F9E8F),
      Color(0xFF1F6FB2),
      Color(0xFF283593),
      Color(0xFFFF5E8A),
      Color(0xFF1F6F78),
      Color(0xFF5E8C2B),
      Color(0xFF7B2D8E),
      Color(0xFF8D5B3A),
      Color(0xFF37474F),
    ],
    skyTop: Color(0xFFFFC08A),
    skyMid: Color(0xFFFFDDB6),
    skyBottom: Color(0xFFFFF1DC),
    oceanSky: [Color(0xFFFFB98A), Color(0xFFFFD9B0), Color(0xFFFFF0DE)],
    sunsetSky: [Color(0xFFFF9E6B), Color(0xFFFFC48F), Color(0xFFFFE6C7)],
    calmSky: [Color(0xFFFFF3E8), Color(0xFFFFF0E2), Color(0xFFFFFBF4)],
    hills: [Color(0xFFC9DFA8), Color(0xFF9CD486), Color(0xFF6FBF63)],
    sunsetHills: [Color(0xFFD9C08F), Color(0xFFC7A86E), Color(0xFFB38F55)],
    sunCore: Color(0xFFFFF0B8),
    sunGlow: Color(0xFFFFD166),
    cloud: Color(0xFFFFF6EC),
    water: [Color(0xFF8FE3DE), Color(0xFF62D2CB), Color(0xFF3FBDB8)],
    bokeh: [
      Color(0xFFFFD166),
      Color(0xFFFF9E6B),
      Color(0xFFFFE6C7),
      Color(0xFFFFC1D6),
      Color(0xFFC9DFA8),
    ],
  );

  static const all = [meadow, night, sunset];

  static KidPalette of(AppTheme theme) => switch (theme) {
    AppTheme.meadow => meadow,
    AppTheme.night => night,
    AppTheme.sunset => sunset,
  };
}

/// The theme that is currently drawn.
///
/// `Progress` keeps the saved choice and calls [activate] before notifying its
/// listeners, so every widget reads the same palette on the next build.
abstract final class AppThemes {
  static AppTheme active = AppTheme.meadow;

  static KidPalette get palette => AppPalettes.of(active);

  static void activate(AppTheme theme) => active = theme;
}
