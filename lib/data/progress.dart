import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import 'models.dart';

/// One question or skill that the child keeps getting wrong.
class WeakTopic {
  const WeakTopic({
    required this.subjectId,
    required this.topic,
    required this.misses,
  });

  final String subjectId;
  final String topic;
  final int misses;
}

/// How long the child played on one day.
class DayUsage {
  const DayUsage({required this.label, required this.seconds});

  final String label; // Mon, Tue, ...
  final int seconds;
}

/// One day inside the weekly report: what was earned and how long was played.
class DayReport {
  const DayReport({
    required this.label,
    required this.date,
    required this.stars,
    required this.answered,
    required this.seconds,
  });

  final String label; // Mon, Tue, ...
  final DateTime date;
  final int stars;
  final int answered;
  final int seconds;

  bool get isActive => answered > 0 || seconds > 0;
}

/// The last seven days, oldest first, gathered for the grown-ups report.
class WeekReport {
  const WeekReport(this.days);

  final List<DayReport> days;

  int get stars => days.fold(0, (sum, day) => sum + day.stars);
  int get answered => days.fold(0, (sum, day) => sum + day.answered);
  int get seconds => days.fold(0, (sum, day) => sum + day.seconds);
  int get activeDays => days.where((day) => day.isActive).length;

  /// True once there is anything at all to show.
  bool get hasData => days.any((day) => day.isActive);

  /// The busiest day, or null when nothing has been played.
  DayReport? get bestDay {
    DayReport? best;
    for (final day in days) {
      if (!day.isActive) continue;
      if (best == null || day.answered > best.answered) best = day;
    }
    return best;
  }
}

/// Everything the app remembers on the device with shared_preferences:
/// stars, the chosen level, play time, the daily limit and weak topics.
///
/// Nothing leaves the phone. There are no accounts and no network calls.
///
/// This is a small singleton so every screen reads the same numbers.
/// It is a [ChangeNotifier] so a setting changed in the grown-ups area
/// (sound, voice, text size) is applied everywhere straight away.
/// Call [load] once in main() before the app starts.
class Progress extends ChangeNotifier {
  Progress._();

  static final Progress instance = Progress._();

  static const String _levelKey = 'level';
  static const String _limitKey = 'daily_limit_minutes';
  static const String _weakKey = 'weak_topics';
  static const String _languageKey = 'language';
  static const String _buddyKey = 'home_buddy';
  static const String _reminderOnKey = 'reminder_on';
  static const String _reminderHourKey = 'reminder_hour';
  static const String _reminderMinuteKey = 'reminder_minute';
  static const String _bonusKey = 'bonus_stars';
  static const String _bestStreakKey = 'best_streak';
  static const String _taughtKey = 'taught_milo';
  static const String _gamesKey = 'games_played';
  static const String _outfitKey = 'milo_outfit';
  static const String _soundsKey = 'sounds_on';
  static const String _hapticsKey = 'haptics_on';
  static const String _voiceKey = 'voice_on';
  static const String _slowVoiceKey = 'slow_voice';
  static const String _reduceMotionKey = 'reduce_motion';
  static const String _textScaleKey = 'text_scale';
  static const String _highLegibilityKey = 'high_legibility';
  static const String _themeKey = 'app_theme';
  static const String _readKey = 'read_items';
  static const String _seasonDoneKey = 'season_activities';
  static const String _goalKey = 'daily_goal';
  static const String _calmKey = 'calm_mode';

  /// The one-time unlock. Google Play is the source of truth; this flag only
  /// mirrors it so the app opens fully unlocked while offline.
  static const String _ownsFullKey = 'owns_full';

  /// Packs bought one at a time, as a list of pack ids.
  static const String _packsKey = 'owned_packs';

  /// Small local counters for judging the offer. They never leave the phone.
  static const String _offerSeenKey = 'unlock_offers_seen';
  static const String _unlockTapsKey = 'unlock_taps';
  static const String _purchasesKey = 'purchases_ok';

  /// One JSON string holding the questions a grown-up wrote themselves.
  /// `CustomQuestions` in `custom_questions.dart` owns the shape.
  static const String _customQuestionsKey = 'custom_questions';

  static String _starsKey(String subjectId) => 'stars_$subjectId';
  static String _sessionsKey(String subjectId) => 'sessions_$subjectId';
  static String _secondsKey(String subjectId) => 'seconds_$subjectId';
  static String _answeredKey(String subjectId) => 'answered_$subjectId';
  static String _missesKey(String subjectId) => 'misses_$subjectId';
  static String _usageKey(String day) => 'usage_$day';
  static String _extraKey(String day) => 'extra_minutes_$day';
  static String _dayStarsKey(String day) => 'day_stars_$day';
  static String _dayAnsweredKey(String day) => 'day_answered_$day';
  static String _daySessionsKey(String day) => 'day_sessions_$day';
  static String _tableDoneKey(int table) => 'table_done_$table';
  static String _tableBestKey(int table) => 'table_best_$table';

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  SharedPreferences? _prefs;
  Level _level = Level.little;

  /// Loads the saved settings so the rest of the app can read them.
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _level = Level.fromName(_prefs?.getString(_levelKey));
    // A device that was already being used before the unlock existed keeps
    // everything it could already open. A fresh install starts on the free
    // tier, so no child ever loses content that was there yesterday.
    await _grandfatherUnlock();
    // The saved look is applied before the first frame is drawn.
    AppThemes.activate(appTheme);
  }

  Future<void> _grandfatherUnlock() async {
    final prefs = _prefs;
    if (prefs == null || prefs.containsKey(_ownsFullKey)) return;
    final played =
        (prefs.getInt(_bonusKey) ?? 0) > 0 ||
        (prefs.getInt(_gamesKey) ?? 0) > 0 ||
        (prefs.getInt(_taughtKey) ?? 0) > 0 ||
        (prefs.getStringList(_readKey)?.isNotEmpty ?? false) ||
        prefs.getKeys().any(
          (key) =>
              (key.startsWith('stars_') || key.startsWith('sessions_')) &&
              (prefs.getInt(key) ?? 0) > 0,
        );
    if (played) await prefs.setBool(_ownsFullKey, true);
  }

  // -------------------------------------------------------------------------
  // Stars and level
  // -------------------------------------------------------------------------

  /// The level the child picked on the home screen.
  Level get level => _level;

  /// Total stars this subject has ever earned on this device.
  int starsFor(String subjectId) => _prefs?.getInt(_starsKey(subjectId)) ?? 0;

  /// Bonus stars from streaks, teaching Milo and the fruit game. They count
  /// towards stickers, islands and outfits but belong to no single subject.
  int get bonusStars => _prefs?.getInt(_bonusKey) ?? 0;

  /// The most stars one subject may add to the unlock total.
  ///
  /// Every subject still shows all the stars it has earned on its tile and in
  /// the grown-ups report. This cap only applies to the number that opens
  /// islands, outfits, games, stickers and the Challenge, so the map cannot be
  /// unlocked by grinding one subject. With fourteen subjects the cap still
  /// leaves plenty of room: 14 x 30 + 40 bonus = 460, well past the last
  /// island at 130 stars.
  static const int subjectStarCap = 30;

  /// The most bonus stars that count towards unlocks.
  ///
  /// Bonus stars come from streaks, games and teaching Milo, so without a cap
  /// a child could keep a single easy game open and never explore a subject.
  static const int bonusStarCap = 40;

  /// The part of a subject's stars that opens things, capped so one subject
  /// can never carry the whole map.
  int unlockStarsFor(String subjectId) =>
      starsFor(subjectId).clamp(0, subjectStarCap);

  /// The part of the bonus stars that opens things.
  int get unlockBonusStars => bonusStars.clamp(0, bonusStarCap);

  /// Stars that count towards unlocks: every subject's capped stars plus the
  /// capped bonus stars.
  int totalStars(Iterable<String> subjectIds) =>
      subjectIds.fold(0, (sum, id) => sum + unlockStarsFor(id)) +
      unlockBonusStars;

  /// Every star the child has really earned, with no cap. The grown-ups area
  /// uses this beside [totalStars] to explain the cap in plain words.
  int earnedStars(Iterable<String> subjectIds) =>
      subjectIds.fold(0, (sum, id) => sum + starsFor(id)) + bonusStars;

  Future<void> setLevel(Level level) async {
    _level = level;
    await _prefs?.setString(_levelKey, level.name);
    notifyListeners();
  }

  /// Adds the stars from one finished session to a subject's total.
  Future<void> addStars(String subjectId, int stars) async {
    if (stars <= 0) return;
    await _prefs?.setInt(_starsKey(subjectId), starsFor(subjectId) + stars);
    await _addDayStars(stars);
  }

  /// Adds stars that came from playing rather than from one subject.
  Future<void> addBonusStars(int stars) async {
    if (stars <= 0) return;
    await _prefs?.setInt(_bonusKey, bonusStars + stars);
    await _addDayStars(stars);
  }

  /// Keeps the weekly report's star count, which is separate from a subject's
  /// score so it can never be confused with one.
  Future<void> _addDayStars(int stars) async {
    final prefs = _prefs;
    if (prefs == null || stars <= 0) return;
    final key = _dayStarsKey(_today());
    await prefs.setInt(key, (prefs.getInt(key) ?? 0) + stars);
  }

  /// The longest run of first-try correct answers ever. A broken run is never
  /// punished, so only the best number is kept.
  int get bestStreak => _prefs?.getInt(_bestStreakKey) ?? 0;

  Future<void> recordStreak(int streak) async {
    if (streak <= bestStreak) return;
    await _prefs?.setInt(_bestStreakKey, streak);
  }

  /// How many questions the child has corrected for the guide.
  ///
  /// The saved key stays `taught_milo` so an older device, backup or restore
  /// keeps its count even though the screen now follows the chosen guide.
  int get taughtGuide => _prefs?.getInt(_taughtKey) ?? 0;

  Future<void> addTaughtGuide(int n) async {
    if (n <= 0) return;
    await _prefs?.setInt(_taughtKey, taughtGuide + n);
  }

  // -------------------------------------------------------------------------
  // What is open (one-time unlock; no ads, no subscription, no accounts)
  // -------------------------------------------------------------------------

  /// True once the grown-up has bought the one-time unlock.
  ///
  /// Google Play holds the real purchase and can restore it on another phone.
  /// This flag mirrors it so the app opens fully unlocked while offline.
  bool get ownsFull => _prefs?.getBool(_ownsFullKey) ?? false;

  Future<void> setOwnsFull(bool value) async {
    await _prefs?.setBool(_ownsFullKey, value);
    notifyListeners();
  }

  /// The packs bought one at a time, by pack id.
  Set<String> get ownedPacks =>
      (_prefs?.getStringList(_packsKey) ?? const <String>[]).toSet();

  Future<void> addOwnedPack(String id) async {
    final packs = ownedPacks..add(id);
    await _prefs?.setStringList(_packsKey, packs.toList()..sort());
    notifyListeners();
  }

  /// True when this pack may be played: either it was bought on its own or
  /// the grown-up bought everything.
  bool ownsPack(String id) => ownsFull || ownedPacks.contains(id);

  /// What a free device may open. One place only, so the offer is easy to
  /// change without touching a screen.
  static const Set<String> freeSubjectIds = {'maths', 'gk', 'pictures'};
  static const Set<String> freeGameIds = {'fruit', 'memory'};
  static const Set<String> freeThemeIds = {'meadow'};
  static const int freeIslandCount = 3;

  /// True when every level may be played. A free device plays Little only.
  bool get hasAllLevels => ownsFull;

  bool isSubjectUnlocked(String id) => ownsFull || freeSubjectIds.contains(id);

  bool isGameUnlocked(String id) => ownsFull || freeGameIds.contains(id);

  /// [id] is the look's enum name, such as `meadow` or `night`.
  bool isThemeUnlocked(String id) => ownsFull || freeThemeIds.contains(id);

  /// [index] is the island's place on the map, starting at 0.
  bool isIslandUnlocked(int index) => ownsFull || index < freeIslandCount;

  /// True when the library (poems and stories) may be opened.
  bool get isLibraryUnlocked => ownsFull;

  // Local counters, so the offer can be judged later without any analytics.

  int get unlockOffersSeen => _prefs?.getInt(_offerSeenKey) ?? 0;

  Future<void> recordUnlockOfferSeen() async {
    await _prefs?.setInt(_offerSeenKey, unlockOffersSeen + 1);
  }

  int get unlockTaps => _prefs?.getInt(_unlockTapsKey) ?? 0;

  Future<void> recordUnlockTap() async {
    await _prefs?.setInt(_unlockTapsKey, unlockTaps + 1);
  }

  int get purchasesOk => _prefs?.getInt(_purchasesKey) ?? 0;

  Future<void> recordPurchaseOk() async {
    await _prefs?.setInt(_purchasesKey, purchasesOk + 1);
  }

  /// How many fruit games the child has finished.
  int get gamesPlayed => _prefs?.getInt(_gamesKey) ?? 0;

  Future<void> recordGame() async {
    await _prefs?.setInt(_gamesKey, gamesPlayed + 1);
  }

  // -------------------------------------------------------------------------
  // Times tables (a part of Maths)
  // -------------------------------------------------------------------------

  /// True once the child has finished a quiz on this table at least once.
  bool isTableDone(int table) => _prefs?.getBool(_tableDoneKey(table)) ?? false;

  /// The best score out of seven this table has ever had, or 0.
  int bestTableStars(int table) => _prefs?.getInt(_tableBestKey(table)) ?? 0;

  /// How many of [tables] have been finished at least once.
  int tablesDoneCount(Iterable<int> tables) => tables.where(isTableDone).length;

  /// Saves one finished table quiz.
  ///
  /// A table is marked done the first time it is finished, and the best score
  /// is kept even if a later try goes worse, so a child always sees their own
  /// best. Returns true the first time the table is finished.
  Future<bool> recordTableResult(int table, int stars) async {
    final prefs = _prefs;
    if (prefs == null) return false;
    final first = !isTableDone(table);
    await prefs.setBool(_tableDoneKey(table), true);
    if (stars > bestTableStars(table)) {
      await prefs.setInt(_tableBestKey(table), stars.clamp(0, 7));
    }
    notifyListeners();
    return first;
  }

  // -------------------------------------------------------------------------
  // Poems and stories (the library)
  // -------------------------------------------------------------------------

  /// The ids of every poem and story the child has finished, so a tick can be
  /// shown beside it. Ids are stable, so an update never loses a tick.
  Set<String> get readItems => {...?_prefs?.getStringList(_readKey)};

  /// True when this poem or story has already been finished once.
  bool isRead(String id) => readItems.contains(id);

  /// How many poems and stories the child has finished.
  int get readCount => readItems.length;

  /// Marks a reading as finished. Returns true only the first time, so a
  /// child who reads the same story again is not counted twice.
  Future<bool> markRead(String id) async {
    final prefs = _prefs;
    if (prefs == null) return false;
    final all = readItems;
    if (!all.add(id)) return false;
    final sorted = all.toList()..sort();
    await prefs.setStringList(_readKey, sorted);
    notifyListeners();
    return true;
  }

  // -------------------------------------------------------------------------
  // This season (screen-free things done at home)
  // -------------------------------------------------------------------------

  /// The ids of the seasonal activities the child has ticked off. Ids are
  /// stable, so an update that reorders the ideas never loses a tick.
  Set<String> get doneActivities => {...?_prefs?.getStringList(_seasonDoneKey)};

  /// True when this home activity has been ticked off.
  bool isActivityDone(String id) => doneActivities.contains(id);

  /// How many seasonal activities have been done, across every season.
  int get doneActivityCount => doneActivities.length;

  /// Ticks or un-ticks one activity. Returns true when it is now done.
  Future<bool> toggleActivity(String id) async {
    final prefs = _prefs;
    if (prefs == null) return false;
    final all = doneActivities;
    final nowDone = !all.contains(id);
    if (nowDone) {
      all.add(id);
    } else {
      all.remove(id);
    }
    final sorted = all.toList()..sort();
    await prefs.setStringList(_seasonDoneKey, sorted);
    notifyListeners();
    return nowDone;
  }

  /// The outfit Milo is wearing. Outfits are earned with stars, never bought.
  MiloOutfit get miloOutfit {
    final saved = _prefs?.getString(_outfitKey);
    for (final outfit in MiloOutfit.values) {
      if (outfit.id == saved) return outfit;
    }
    return MiloOutfit.none;
  }

  Future<void> setMiloOutfit(MiloOutfit outfit) async {
    await _prefs?.setString(_outfitKey, outfit.id);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Language and guide
  // -------------------------------------------------------------------------

  /// The language picked by a grown-up. English until they change it.
  AppLanguage get language {
    final saved = _prefs?.getString(_languageKey);
    for (final value in AppLanguage.values) {
      if (value.code == saved) return value;
    }
    return AppLanguage.english;
  }

  Future<void> setLanguage(AppLanguage language) async {
    await _prefs?.setString(_languageKey, language.code);
    notifyListeners();
  }

  /// The friend shown on the home screen (chosen on first launch).
  BuddyCharacter get homeBuddy {
    final saved = _prefs?.getString(_buddyKey);
    for (final buddy in BuddyCharacter.values) {
      if (buddy.name == saved) return buddy;
    }
    return BuddyCharacter.milo;
  }

  /// True once the child has picked a guide at least once.
  bool get hasChosenBuddy => _prefs?.containsKey(_buddyKey) ?? false;

  Future<void> setHomeBuddy(BuddyCharacter buddy) async {
    await _prefs?.setString(_buddyKey, buddy.name);
    notifyListeners();
  }

  /// The grown-up's own recording for one short spoken line.
  ///
  /// Saved as `voice_clip_<id>` with the value `"<language>|<file name>"`, so a
  /// recording made in Gujarati is never played while the app shows English.
  /// The file itself lives in the app documents folder; see
  /// `lib/data/voice_clips.dart`. Null means the phone's voice is used.
  String? voiceClip(String id) => _prefs?.getString('voice_clip_$id');

  /// Saves a recording for one line, or removes it when [value] is null.
  Future<void> setVoiceClip(String id, String? value) async {
    if (value == null) {
      await _prefs?.remove('voice_clip_$id');
    } else {
      await _prefs?.setString('voice_clip_$id', value);
    }
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Sound, voice and comfort (Settings tab)
  // -------------------------------------------------------------------------

  /// Short sounds for correct and wrong answers.
  bool get soundsOn => _prefs?.getBool(_soundsKey) ?? true;

  Future<void> setSoundsOn(bool on) async {
    await _prefs?.setBool(_soundsKey, on);
    notifyListeners();
  }

  /// A gentle buzz when an answer is right. Uses the phone's own motor, so
  /// there is no package and no permission.
  bool get hapticsOn => _prefs?.getBool(_hapticsKey) ?? true;

  Future<void> setHapticsOn(bool on) async {
    await _prefs?.setBool(_hapticsKey, on);
    notifyListeners();
  }

  /// Questions and feedback are read aloud. The words always stay on screen.
  bool get voiceOn => _prefs?.getBool(_voiceKey) ?? true;

  Future<void> setVoiceOn(bool on) async {
    await _prefs?.setBool(_voiceKey, on);
    notifyListeners();
  }

  /// Speaks a little slower for a child who needs more time.
  bool get slowVoice => _prefs?.getBool(_slowVoiceKey) ?? false;

  Future<void> setSlowVoice(bool on) async {
    await _prefs?.setBool(_slowVoiceKey, on);
    notifyListeners();
  }

  /// Multiplied into every character's speaking rate.
  ///
  /// Calm mode slows every friend down a little more than the slow-voice
  /// setting, because it is meant for a child who finds the usual pace busy.
  double get speechRateFactor {
    if (calmMode) return 0.75;
    return slowVoice ? 0.8 : 1.0;
  }

  /// One switch for a quieter, stiller app: slower voice, no motion, no
  /// sounds or buzzes and no celebration banner.
  ///
  /// It never changes the learning rules. The grown-up's own sound, motion and
  /// voice settings are kept underneath, so turning calm mode off restores
  /// exactly what was there before.
  bool get calmMode => _prefs?.getBool(_calmKey) ?? false;

  Future<void> setCalmMode(bool on) async {
    await _prefs?.setBool(_calmKey, on);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // The grown-up's own questions
  // -------------------------------------------------------------------------

  /// The saved questions as one JSON string, or an empty string.
  ///
  /// Kept as text so `Backup` carries it like every other setting. Read it
  /// through `CustomQuestions.instance`, which knows the shape.
  String get customQuestionsJson =>
      _prefs?.getString(_customQuestionsKey) ?? '';

  Future<void> setCustomQuestionsJson(String value) async {
    await _prefs?.setString(_customQuestionsKey, value);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // The storyteller voice
  // -------------------------------------------------------------------------

  /// The phone voice a grown-up picked for [locale], or null when they have
  /// not picked one yet (the app then shares out the phone's voices).
  ///
  /// Saved per language, so an English voice never replaces the Gujarati one.
  String? voiceFor(String locale) => _prefs?.getString('tts_voice_$locale');

  /// The saved value for "use the phone's own voice", as opposed to a named
  /// voice or no choice at all.
  static const String phoneVoiceValue = '__phone__';

  Future<void> setVoiceFor(String locale, String? name) async {
    final key = 'tts_voice_$locale';
    if (name == null) {
      await _prefs?.remove(key);
    } else {
      await _prefs?.setString(key, name);
    }
    notifyListeners();
  }

  /// True when sounds should play: the sound setting is on and calm mode is
  /// off.
  bool get soundsActive => !calmMode && soundsOn;

  /// True when the phone may buzz: haptics are on and calm mode is off.
  bool get hapticsActive => !calmMode && hapticsOn;

  /// True when motion should be kept to a minimum, from either setting.
  bool get motionReduced => calmMode || reduceMotion;

  /// Calm animations: the background stops moving and transitions are short.
  bool get reduceMotion => _prefs?.getBool(_reduceMotionKey) ?? false;

  Future<void> setReduceMotion(bool on) async {
    await _prefs?.setBool(_reduceMotionKey, on);
    notifyListeners();
  }

  /// Text size multiplier: 1.0 normal, 1.15 large, 1.3 extra large.
  double get textScale {
    final saved = _prefs?.getDouble(_textScaleKey) ?? 1.0;
    return saved.clamp(1.0, 1.3);
  }

  Future<void> setTextScale(double scale) async {
    await _prefs?.setDouble(_textScaleKey, scale.clamp(1.0, 1.3));
    notifyListeners();
  }

  /// Roomier letters, words and lines for a child who finds reading hard.
  ///
  /// The phone's own font is kept, because the app must work offline and a
  /// bundled Latin-only font would make Gujarati change face. Off by default,
  /// so a child who reads comfortably sees the usual storybook text.
  bool get highLegibility => _prefs?.getBool(_highLegibilityKey) ?? false;

  Future<void> setHighLegibility(bool on) async {
    await _prefs?.setBool(_highLegibilityKey, on);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Theme (the look of the whole app)
  // -------------------------------------------------------------------------

  /// The look a grown-up picked: Meadow Light, Night Garden or Sunset Pop.
  /// Meadow Light until they change it.
  AppTheme get appTheme => AppTheme.fromId(_prefs?.getString(_themeKey));

  Future<void> setAppTheme(AppTheme theme) async {
    // Set the active palette before notifying, so every screen rebuilds with
    // the new colours in the same frame.
    AppThemes.activate(theme);
    await _prefs?.setString(_themeKey, theme.id);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Daily reminder (local notification)
  // -------------------------------------------------------------------------

  bool get remindersOn => _prefs?.getBool(_reminderOnKey) ?? false;

  int get reminderHour => _prefs?.getInt(_reminderHourKey) ?? 18;

  int get reminderMinute => _prefs?.getInt(_reminderMinuteKey) ?? 0;

  Future<void> setReminder({required bool on, int? hour, int? minute}) async {
    await _prefs?.setBool(_reminderOnKey, on);
    if (hour != null) await _prefs?.setInt(_reminderHourKey, hour);
    if (minute != null) await _prefs?.setInt(_reminderMinuteKey, minute);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Stickers
  // -------------------------------------------------------------------------

  /// One sticker is earned for every 5 unlock stars across the whole app.
  ///
  /// The same per-subject and bonus caps as the map apply here, so a sticker
  /// page still means the child tried different things rather than repeating
  /// one easy subject. Subjects are found from their saved `stars_` keys, so a
  /// subject removed from a later update can never leave stars behind.
  int get stickerCount {
    var total = unlockBonusStars;
    for (final key in _prefs?.getKeys() ?? const <String>{}) {
      if (key.startsWith('stars_')) {
        total += (_prefs?.getInt(key) ?? 0).clamp(0, subjectStarCap);
      }
    }
    return total ~/ 5;
  }

  /// Used by the grown-ups screen to start again from zero.
  Future<void> resetStars(Iterable<String> subjectIds) async {
    for (final id in subjectIds) {
      await _prefs?.remove(_starsKey(id));
    }
    await _prefs?.remove(_bonusKey);
    await _prefs?.remove(_outfitKey);
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Daily time limit
  // -------------------------------------------------------------------------

  /// Minutes allowed each day. 0 means no limit.
  int get dailyLimitMinutes => _prefs?.getInt(_limitKey) ?? 0;

  Future<void> setDailyLimitMinutes(int minutes) async {
    await _prefs?.setInt(_limitKey, minutes);
    notifyListeners();
  }

  /// Seconds played today, across every subject.
  int get todaySeconds => _prefs?.getInt(_usageKey(_today())) ?? 0;

  /// Extra minutes a grown-up gave for today.
  int get todayExtraMinutes => _prefs?.getInt(_extraKey(_today())) ?? 0;

  /// The limit in seconds for today, or 0 when there is no limit.
  int get todayLimitSeconds =>
      dailyLimitMinutes == 0 ? 0 : (dailyLimitMinutes + todayExtraMinutes) * 60;

  /// True when today's play time is used up.
  bool get timeIsUp =>
      dailyLimitMinutes > 0 && todaySeconds >= todayLimitSeconds;

  /// Adds play time to today's total (called when a session closes).
  Future<void> addPlaySeconds(int seconds) async {
    if (seconds <= 0) return;
    await _prefs?.setInt(_usageKey(_today()), todaySeconds + seconds);
  }

  /// Gives the child more time for today only.
  Future<void> addExtraMinutes(int minutes) async {
    await _prefs?.setInt(_extraKey(_today()), todayExtraMinutes + minutes);
  }

  // -------------------------------------------------------------------------
  // Daily goal
  // -------------------------------------------------------------------------

  /// How many activities a grown-up hopes for each day. Three until changed.
  int get dailyGoal => (_prefs?.getInt(_goalKey) ?? 3).clamp(1, 5);

  Future<void> setDailyGoal(int goal) async {
    await _prefs?.setInt(_goalKey, goal.clamp(1, 5));
    notifyListeners();
  }

  /// Finished sessions today. A session only counts when at least one
  /// question was answered, so opening and closing a screen earns nothing.
  int get todaySessions => _prefs?.getInt(_daySessionsKey(_today())) ?? 0;

  /// True when today's goal has been reached.
  bool get goalMet => todaySessions >= dailyGoal;

  /// How many sessions were finished on each of the last seven days, oldest
  /// first, with the weekday label the weekly report already uses.
  List<int> get weekSessions {
    final today = DateTime.now();
    return [
      for (var daysAgo = 6; daysAgo >= 0; daysAgo--)
        _prefs?.getInt(
              _daySessionsKey(_dayKey(today.subtract(Duration(days: daysAgo)))),
            ) ??
            0,
    ];
  }

  /// The last seven days of play time, oldest first.
  List<DayUsage> lastSevenDays() {
    final today = DateTime.now();
    return [
      for (var daysAgo = 6; daysAgo >= 0; daysAgo--)
        () {
          final day = today.subtract(Duration(days: daysAgo));
          return DayUsage(
            label: _weekdays[day.weekday - 1],
            seconds: _prefs?.getInt(_usageKey(_dayKey(day))) ?? 0,
          );
        }(),
    ];
  }

  /// The last seven days of play time, stars and answers, oldest first.
  WeekReport weekReport() {
    final today = DateTime.now();
    return WeekReport([
      for (var daysAgo = 6; daysAgo >= 0; daysAgo--)
        () {
          final day = today.subtract(Duration(days: daysAgo));
          final key = _dayKey(day);
          return DayReport(
            label: _weekdays[day.weekday - 1],
            date: DateTime(day.year, day.month, day.day),
            stars: _prefs?.getInt(_dayStarsKey(key)) ?? 0,
            answered: _prefs?.getInt(_dayAnsweredKey(key)) ?? 0,
            seconds: _prefs?.getInt(_usageKey(key)) ?? 0,
          );
        }(),
    ]);
  }

  // -------------------------------------------------------------------------
  // Practice statistics
  // -------------------------------------------------------------------------

  int sessionsFor(String subjectId) =>
      _prefs?.getInt(_sessionsKey(subjectId)) ?? 0;

  int secondsFor(String subjectId) =>
      _prefs?.getInt(_secondsKey(subjectId)) ?? 0;

  /// Questions the child finished in this subject.
  int answeredFor(String subjectId) =>
      _prefs?.getInt(_answeredKey(subjectId)) ?? 0;

  /// Wrong taps in this subject.
  int missesFor(String subjectId) => _prefs?.getInt(_missesKey(subjectId)) ?? 0;

  /// How many answers were right, between 0.0 and 1.0.
  /// Returns null when the subject has not been practised yet.
  double? accuracyFor(String subjectId) {
    final answered = answeredFor(subjectId);
    final misses = missesFor(subjectId);
    if (answered == 0) return null;
    return answered / (answered + misses);
  }

  /// Saves one finished session (or the part played before leaving).
  /// [answered] is how many questions were completed.
  Future<void> recordSession({
    required String subjectId,
    required int seconds,
    required int answered,
  }) async {
    final prefs = _prefs;
    if (prefs == null) return;
    if (seconds > 0) {
      await prefs.setInt(
        _secondsKey(subjectId),
        secondsFor(subjectId) + seconds,
      );
      await addPlaySeconds(seconds);
    }
    if (answered > 0) {
      await prefs.setInt(_sessionsKey(subjectId), sessionsFor(subjectId) + 1);
      await prefs.setInt(
        _answeredKey(subjectId),
        answeredFor(subjectId) + answered,
      );
      final dayKey = _dayAnsweredKey(_today());
      await prefs.setInt(dayKey, (prefs.getInt(dayKey) ?? 0) + answered);
      final sessionKey = _daySessionsKey(_today());
      await prefs.setInt(sessionKey, (prefs.getInt(sessionKey) ?? 0) + 1);
      notifyListeners();
    }
  }

  /// Called on every wrong tap so the dashboard can spot weak topics.
  Future<void> recordMiss(String subjectId, String topic) async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setInt(_missesKey(subjectId), missesFor(subjectId) + 1);

    final all = _readWeakTopics();
    final key = '$subjectId|$topic';
    final old = all[key];
    all[key] = {
      'subject': subjectId,
      'topic': topic,
      'misses': (old?['misses'] as int? ?? 0) + 1,
    };
    await prefs.setString(_weakKey, jsonEncode(all));
  }

  /// The questions or skills with the most wrong taps, worst first.
  List<WeakTopic> weakTopics({int max = 5}) {
    final all = _readWeakTopics();
    final list = [
      for (final entry in all.values)
        WeakTopic(
          subjectId: entry['subject'] as String? ?? '',
          topic: entry['topic'] as String? ?? '',
          misses: entry['misses'] as int? ?? 0,
        ),
    ]..sort((a, b) => b.misses.compareTo(a.misses));
    return list.take(max).toList();
  }

  /// Clears play time, practice statistics, weak topics and the finished
  /// readings, but keeps stars.
  Future<void> resetStats() async {
    final prefs = _prefs;
    if (prefs == null) return;
    for (final key in prefs.getKeys().toList()) {
      final isStat =
          key.startsWith('sessions_') ||
          key.startsWith('seconds_') ||
          key.startsWith('answered_') ||
          key.startsWith('misses_') ||
          key.startsWith('usage_') ||
          key.startsWith('extra_minutes_') ||
          key.startsWith('day_stars_') ||
          key.startsWith('day_answered_') ||
          key.startsWith('day_sessions_') ||
          key.startsWith('table_done_') ||
          key.startsWith('table_best_') ||
          key == _weakKey ||
          key == _bestStreakKey ||
          key == _taughtKey ||
          key == _gamesKey ||
          key == _readKey;
      if (isStat) await prefs.remove(key);
    }
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Backup and restore
  // -------------------------------------------------------------------------

  /// The settings keys that do not belong to a subject or a day.
  static const Set<String> _fixedKeys = {
    _levelKey,
    _limitKey,
    _weakKey,
    _languageKey,
    _buddyKey,
    _reminderOnKey,
    _reminderHourKey,
    _reminderMinuteKey,
    _bonusKey,
    _bestStreakKey,
    _taughtKey,
    _gamesKey,
    _outfitKey,
    _soundsKey,
    _hapticsKey,
    _voiceKey,
    _slowVoiceKey,
    _reduceMotionKey,
    _textScaleKey,
    _highLegibilityKey,
    _themeKey,
    _readKey,
    _seasonDoneKey,
    _goalKey,
    _calmKey,
    _customQuestionsKey,
    _ownsFullKey,
    _packsKey,
    _offerSeenKey,
    _unlockTapsKey,
    _purchasesKey,
  };

  /// Keys that belong to one subject or one day, so a new subject or a new day
  /// needs no change here.
  static const List<String> _keyPrefixes = [
    'stars_',
    'sessions_',
    'seconds_',
    'answered_',
    'misses_',
    'usage_',
    'extra_minutes_',
    'day_stars_',
    'day_answered_',
    'day_sessions_',
    'table_done_',
    'table_best_',
    'voice_clip_',
    'tts_voice_',
  ];

  /// True when [key] is one of the app's own preferences. A restore only ever
  /// writes these keys, so a backup file can never touch another app's data.
  static bool ownsKey(String key) =>
      _fixedKeys.contains(key) ||
      _keyPrefixes.any((prefix) => key.startsWith(prefix));

  /// Every saved value the app owns, ready to be written to a backup file.
  Map<String, Object?> snapshot() {
    final prefs = _prefs;
    final values = <String, Object?>{};
    if (prefs == null) return values;
    for (final key in prefs.getKeys()) {
      if (!ownsKey(key)) continue;
      values[key] = prefs.get(key);
    }
    return values;
  }

  /// Replaces the app's saved values with the ones from a backup.
  ///
  /// The file has already been checked by `Backup`; keys the app does not own
  /// are still ignored here as a second guard. The level and the look are
  /// cached, so they are reloaded before the app is told to redraw.
  Future<void> restore(Map<String, Object?> values) async {
    final prefs = _prefs;
    if (prefs == null) return;
    for (final key in prefs.getKeys().where(ownsKey).toList()) {
      await prefs.remove(key);
    }
    for (final entry in values.entries) {
      if (!ownsKey(entry.key)) continue;
      final value = entry.value;
      if (value is String) {
        await prefs.setString(entry.key, value);
      } else if (value is bool) {
        await prefs.setBool(entry.key, value);
      } else if (value is int) {
        await prefs.setInt(entry.key, value);
      } else if (value is double) {
        await prefs.setDouble(entry.key, value);
      } else if (value is List) {
        final strings = value.whereType<String>().toList();
        if (strings.length == value.length) {
          await prefs.setStringList(entry.key, strings);
        }
      }
    }
    await load();
    notifyListeners();
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  Map<String, Map<String, dynamic>> _readWeakTopics() {
    final raw = _prefs?.getString(_weakKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return {};
      return {
        for (final entry in decoded.entries)
          '${entry.key}': Map<String, dynamic>.from(entry.value as Map),
      };
    } catch (_) {
      // A broken value should never stop the app from opening.
      return {};
    }
  }

  static String _dayKey(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  static String _today() => _dayKey(DateTime.now());
}
