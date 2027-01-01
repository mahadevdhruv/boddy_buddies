# Expansion plan: more questions, more levels, mini games, settings

Status: built. Phases 0 to 6 are in the app and the test suite is green. Phase 7
(build, install, logcat) is done except for the on-phone check, which needs a
connected Android device. Section 9's steps 1 to 17 are built, including
trilingual worksheets, Milo's Market, Know your country, island story episodes,
festival packs, the grown-up's own voice recordings, the cap on stars that open
things, Flag Match (65 stars), the practice sheet, Sorting Baskets (75) and
Rhyme Time (85), three more outfits and sticker book page 3.
Target: keep every existing rule (offline, tap only, TTS, 7-question sessions,
approved packages only, gentle feedback, TalkBack and large-text layouts).

---

## 1. Where the app is today

| Subject | Little | Big | Notes |
| --- | ---: | ---: | --- |
| Maths | 15 | 15 | plus random generators, so sessions already vary |
| English | 15 | 15 | |
| General Knowledge | 15 | 15 | |
| Reasoning | 15 | 15 | |
| Science & Body | 20 | 20 | |
| Coding | 15 | 15 | |
| Music | 15 | 15 | |
| Geography | 15 | 15 | |
| **Total** | **125** | **125** | 250 questions |

A 7-question session from a 15-question list repeats after two sessions, which
is what makes the app feel small. Levels are two (`Level.little`,
`Level.big`). Settings are one card at the bottom of the grown-ups area
(level, language, daily limit, reset). There is no sound toggle, no vibration,
no motion or text-size control. Games are teaching the guide and Catch the Fruit only.

---

## 2. More questions (all eight subjects)

**Goal:** 40 questions in every subject list, so each subject has 5 full
sessions before anything repeats.

- 8 subjects x 2 levels x 40 = **640 questions** (390 new).
- If a third level is added: 8 x 3 x 40 = **960 questions** (710 new).

**File layout.** `lib/data/subjects.dart` is already 2 100 lines; 640+
questions would make it unreadable. Split it:

```
lib/data/questions/maths.dart        _mathsLittle, _mathsMiddle, _mathsBig
lib/data/questions/english.dart
lib/data/questions/gk.dart
lib/data/questions/reasoning.dart
lib/data/questions/science.dart
lib/data/questions/coding.dart
lib/data/questions/music.dart
lib/data/questions/geography.dart
lib/data/subjects.dart               keeps the Subject list + random maths builders
```

`AGENTS.md` / `CLAUDE.md` / `README.md` line about "all questions live in
subjects.dart" gets updated to point at `lib/data/questions/`. Nothing else in
the app reads the lists directly, so this is a safe move.

**Content brief per subject** (so new questions are not just more of the same):

- **Maths** – counting to 20, add/subtract within 10 then 20, doubles, halves,
  shapes, patterns, comparing sizes and numbers, ordinal numbers, skip counting
  by 2/5/10, simple word problems, o'clock time, money.
- **English** – letter sounds, beginning/ending sounds, rhyming, opposites,
  plurals, prepositions, sight words, capital letters and full stops, spelling
  patterns, short comprehension lines, sentence order.
- **General Knowledge** – days, months, seasons, animal homes and sounds,
  community helpers, transport, national symbols, festivals, safety, healthy
  habits, directions.
- **Reasoning** – patterns, odd one out, sequences, analogies, sorting,
  spatial reasoning, size ordering, cause and effect, simple logic grids.
- **Science & Body** – body parts and senses, hygiene, plants, animals,
  weather, materials, magnets, water cycle, healthy food, life cycles, safety.
- **Coding** – sequences, loops, conditionals, debugging, algorithms, sorting,
  robot directions, events, functions, binary basics.
- **Music** – instruments and families, loud/soft, fast/slow, high/low,
  rhythm, Indian instruments, singing, note names.
- **Geography** – continents, oceans, Indian states and cities, landforms,
  maps and directions, climate, landmarks, rivers, mountains, flags.

**Guardrails for new content**

- Every question keeps a `topic:` label so the grown-ups dashboard can group
  mistakes ("Adding numbers", "Rhyming words").
- Four options (or two for Little compare questions), one clearly correct
  answer, distractors that are plausible but never also correct.
- Little questions use pictures/emoji and one idea per question; Big questions
  can use two steps.
- No new emoji in worksheet-usable text - worksheets skip picture, emoji and
  body-outline questions, and `isPaperFriendly(q, language)` now checks the
  translated words, so Gujarati and Hindi sheets skip anything their bundled
  font cannot draw.
- `content_quality_test.dart` is tightened: every list must have **40**
  questions (Know your country 20) and every level must still have at least 7
  usable worksheet questions in each language.

---

## 3. More levels

### Recommended: three age bands

| Level | Ages | Emoji | Feel |
| --- | --- | --- | --- |
| Little | 3 to 5 | 🐣 | pictures, one idea, 2-4 options |
| Middle | 6 to 7 | 🦊 | reading words, simple two-step |
| Big | 8 to 9 | 🦉 | reading sentences, why/how, harder numbers |

How it works without losing content:

1. Add `Level.middle` to `models.dart` (label, ages, emoji, and a `LevelInfo`
   extension with `isEasy`, `next`, `starsPerSession`).
2. Re-tag the current Big questions: the easier half becomes Middle, the
   harder half stays Big. Nothing is deleted.
3. Write the new Middle questions and the new harder Big questions (section 2).
4. Saved progress: the stored value stays `little` / `big`; add `middle`.
   An unknown or old value still falls back to Little, so existing installs
   upgrade cleanly.

Screens that change:

- `home_screen.dart` - three level cards. On a 320 px phone a `Row` of three
  would be cramped, so use `Wrap` with `minWidth` cards, or a single
  segmented control. A new small-phone test locks this down.
- `parent_screen.dart` - level chips now show three options.
- `session_screen.dart`, `worksheet.dart` - pick the right list, title pill
  shows the level.
- `strings.dart` - `levelLabel`, `levelAges` for three levels in English and
  Gujarati.
- Tests: `features_test` semantics labels, `content_test` loop,
  `layout_test` home row, `progress_test` round-trip.

### Also proposed: a star-gated Challenge round

A fourth card on the home screen that unlocks at 60 stars: 7 questions pulled
from the hardest questions across all eight subjects, one per subject, with a
"Champion" badge on the summary. It reuses `SessionScreen` with a mixed
subject list, so it is cheap to build and gives older children something to
aim at.

### Milo's World gets deeper too

- Two new islands after Explorer Isle: **Space Station** (90 stars) and
  **Treasure Isle** (110 stars).
- Six new stickers, and a "sticker book page 2" once page 1 is full.

---

## 4. Mini games

Rules for every game: tap only, 20-60 seconds, spoken instructions, built-in
Flutter animation only, no new packages, no new assets, bonus stars only
(never a subject's score), respects the daily time limit, `recordGame()` on
finish, result card with replay and home, never a red X.

### New shared shell

```
lib/games/game_shell.dart      HUD (stars, timer), back button, time-limit guard,
                               result card, bonus-star award, TalkBack labels
lib/games/game_card.dart       chunky card used by the hub
lib/screens/games_hub_screen.dart   "Play Park": grid of games, locked ones show
                               their star cost
```

The home screen's single fruit button becomes a **Games** button that opens the
hub (Catch the Fruit moves into it).

### The twelve candidates

| # | Game | What the child does | Skills | Bonus stars | Build |
| --- | --- | --- | --- | --- | --- |
| 1 | **Memory Pairs** | Flip two cards, find matching animals/shapes/letters | memory, naming | 1 per board, max 3 | wave 1 |
| 2 | **Pattern Parade** | See 🔴🔵🔴🔵❓ and tap what comes next | patterns, sequencing | 1 per 3 right, max 3 | wave 1 |
| 3 | **Odd One Out** | Three pictures, tap the one that does not belong | reasoning, vocabulary | 1 per 3 right, max 3 | wave 1 |
| 4 | **Listen & Find** | Voice says a word, tap the matching picture | listening, English | 1 per 3 right, max 3 | wave 2 |
| 5 | **Bubble Count** | Pop floating bubbles, then answer how many | counting, motor | 1 per 3 right, max 3 | wave 2 |
| 6 | **Beat Echo** | Four pads light in order, tap the order back | music, memory | 1 per round, max 3 | wave 2 |
| 7 | **Sorting Baskets** | Tap an item, then tap the right basket (fruit/veg, hot/cold) | categories | 1 per 3 right, max 3 | **built, 75 stars** |
| 8 | **Shadow Match** | Match an animal to its painted silhouette | visual matching | 1 per 3 right, max 3 | wave 3 |
| 9 | **Shape Builder** | Tap shapes into a slot to finish a picture | shapes, spatial | 1 per picture, max 3 | wave 3 |
| 10 | **Rhyme Time** | Pick the word that rhymes (voice reads both) | phonics | 1 per 3 right, max 3 | **built, 85 stars** |
| 11 | **Milo's Shopping List** | Remember 3 items, tap them in the right order | working memory | 1 per round, max 3 | wave 4 |
| 12 | **Colour Mix** | Pick the two colours that make green/orange/purple | science, art | 1 per 3 right, max 3 | wave 4 |

**Recommended first release: games 1-6** (they cover memory, pattern, logic,
listening, counting and music, and none of them need a single new asset).

Each game gets a difficulty tier from the current level: Little = 3 pairs /
3-step patterns / 4 bubbles; Middle = 5; Big = 6-8 plus shorter time.

---

## 5. Settings

### Where it lives

The grown-ups area gets two tabs behind the same maths gate:

- **Progress** - everything on the screen today (today, week, subjects,
  fun stats, weak topics, worksheets, reminder).
- **Settings** - the new settings tab.

`parent_screen.dart` becomes a `DefaultTabController` with `TabBar` +
`TabBarView`; both tabs stay behind the existing gate, and the `ListView` that
tests look for stays inside the Progress tab.

### The settings tab

| Setting | Control | Default | Stored key |
| --- | --- | --- | --- |
| Look | Three live previews: Meadow Light / Night Garden / Sunset Pop | Meadow Light | `app_theme` |
| Sound effects | Switch (+ "try it" button) | on | `sounds_on` |
| Vibration on a correct answer | Switch (+ "try it" button) | on | `haptics_on` |
| Spoken questions | Switch | on | `voice_on` |
| Slower voice | Switch (applies a 0.8 speed factor) | off | `slow_voice` |
| Calm animations (less motion) | Switch | off | `reduce_motion` |
| Text size | Segmented: Normal / Large / Extra large | Normal | `text_scale` |
| Level | Three chips | Little | `level` (exists) |
| Language | Two chips | English | `language` (exists) |
| Daily play limit | Chips 0/15/30/45/60 min | 0 (off) | `daily_limit_minutes` (exists) |
| Daily reminder | Switch + time | off | `reminder_*` (exists) |
| Reset progress | Button + confirm dialog | - | `resetStats()` (exists) |
| About | Version, "works offline", credits | - | - |

### How the settings reach the app

- `progress.dart` gains getters/setters for the new keys, and `Progress`
  becomes a `ChangeNotifier` so a settings change repaints immediately.
- `main.dart` wraps the app in a `ListenableBuilder` that applies text scale
  and passes `reduceMotion` down.
- `sounds.dart` checks `soundsOn` inside `_play`, so every existing call site
  is covered with no edits.
- New `lib/data/haptics.dart`: `Haptics.correct()` (medium impact),
  `Haptics.tap()` (selection click), `Haptics.success()`. Uses
  `HapticFeedback` from `package:flutter/services` - no package, no permission.
  Called from `session_screen`, `teach_guide_screen`, `fruit_game_screen` and
  every new game on a correct answer.
- `scene_background.dart` stops its controller when calm animations is on or
  the phone asks for reduced motion.
- `speech.dart` multiplies the rate by the slow-voice factor and skips
  speaking when spoken questions are off (text still shows).
- Text size applies through `MediaQuery.textScaler`, so all existing large-text
  layout work is reused.
- The look is applied by `Progress.setAppTheme()`: it saves the id, updates
  `AppThemes.active` and notifies listeners, and `main.dart` rebuilds with
  `KidTheme.of(Progress.instance.appTheme)`. Colours are read through
  `KidColors` at build time, so every screen follows without extra plumbing.

---

## 6. Phases

| Phase | Work | Done when |
| --- | --- | --- |
| 0 | Split questions into `lib/data/questions/`, add `Level.middle`, three-band plumbing, docs | `flutter test` green, three levels pickable |
| 1 | Maths + English + GK content to 40 per list | content tests pass at 40 |
| 2 | Reasoning + Science + Coding + Music + Geography content to 40 per list | all lists at 40 |
| 3 | Settings tab, haptics, sound/voice/motion/text-size, About, reset confirm | settings persist across restart, verified on device |
| 4 | Game shell + Play Park hub + Memory Pairs, Pattern Parade, Odd One Out | three games playable, bonus stars correct |
| 5 | Listen & Find, Bubble Count, Beat Echo | six games in the hub |
| 6 | Challenge round, two new islands, six new stickers | unlocks at 60 / 90 / 110 stars |
| 7 | Tests (content, features, layout, progress, flows), analyze, build, install, logcat | 0 overflow warnings on the phone |

Games 7 and 10 are now built. Games 8, 9, 11 and 12 stay listed here as a later
wave; nothing in the shell needs to change to add them.

**Built:** phases 0 to 6 (content split, three levels, Settings tab, Play Park
and six games, Challenge round, Space Station and Treasure Isle, sticker book
page 2). The suite has 133 tests plus one skipped developer tool. `flutter
analyze` is clean and the debug APK builds; the on-phone overflow check still
needs a connected device.

**Also built since:** Gujarati question content. Prompts, answer labels and
topic names are translated by a build-time tool into
`lib/data/questions/translations_gu.dart` and looked up by
`lib/data/content_language.dart`, so the app stays offline. The English subject
keeps its English words on purpose (letters, sounds, spelling and rhymes), and
questions with a number inside are written in both languages by the maths
helpers. TTS picks the voice from the letters in the text, so Gujarati is read
with the phone's Gujarati voice. The translations are machine made and still
need a teacher's review.

---

## 7. Risks and how they are handled

- **File size** - split content per subject before adding questions.
- **Three levels on a 320 px phone** - `Wrap`/segmented control plus a layout
  test at 320x568 with 1.3 text.
- **Saved level values** - old `little`/`big` values keep working; `middle` is
  the only new string, and anything unknown falls back to Little.
- **Haptics on Android** - `HapticFeedback` needs no permission and silently
  does nothing on phones without a motor; the switch stays honest with a
  "try it" button.
- **Test churn** - `features_test` pins some exact strings and semantics
  labels; they are updated in the same commit as the code, never loosened.
- **Bonus-star balance** - every game caps at 3 stars per play and never
  touches subject scores, so island and outfit pacing stays intact.
- **No new packages** - games use `AnimationController`, `CustomPainter`,
  `GestureDetector` and the three existing WAV files only.

---

## 8. Poems and stories (built)

- New `Reading` model in `lib/data/reading_model.dart`, with 60 hand-written
  readings in `lib/data/readings/` (ten poems and ten stories per age group,
  English and Gujarati).
- Library hub in `lib/screens/library_screen.dart`: Poems/Stories switch, the
  same three age groups, a read count and a tick on finished titles. It opens
  from a ninth home tile and respects the daily limit.
- Reader in `lib/screens/reader_screen.dart`: speaks one line at a time and
  highlights it, starts from any tapped line, switches language, ends with a
  moral, and has Previous/Next. A finished reading is saved in
  `Progress.readItems`.
- `Speech.speakLines` speaks a list line by line with start/completion/cancel
  handling and a per-line timeout, so a stop never hangs the reader.
- `test/library_test.dart` covers the content rules, the library and reader
  behaviour, and small-phone/tablet layouts.

---

## 9. Expansion after the library (in progress)

This second expansion is being built one numbered step at a time, with a review
after each. The order below is the agreed work order.

| Step | Work | State |
| --- | --- | --- |
| 1 | Design tuning: level styles (1.1), high legibility (1.5), colour check (1.3), guide moods (1.4) | **built, reviewed** |
| 2 | Hints (2.1) | **built** |
| 3 | Maths tools (2.2) | **built** |
| 4 | Four new subjects: Environment, Culture, History, Computers | **built** |
| 5 | Seasonal content and home activities | **built** |
| 6 | Weekly report for grown-ups | **built** |
| 7 | A weekly story in Story Bay | **built** |
| 8 | Specs: voice recordings (2.3), local profiles | **built (docs)** |
| 9 | Local backup and restore (2.8B) | **built** |
| 10 | Trilingual printable worksheets | **built** |
| 11 | Milo's Market money game | **built** |
| 12 | Know your country subject, certificates and badges | **built** |
| 13 | Island story episodes | **built** |
| 14 | Festival packs | **built** |
| 15 | Print a practice sheet from weak topics | **built** |
| 16 | Sorting Baskets and Rhyme Time games | **built** |
| 17 | Three more outfits and sticker book page 3 | **built** |
| 18 | Sheets that follow the subject, Save as PDF, own questions, calmer voices | **built** |
| 19 | Picture play and picture-pattern Reasoning | **built** |
| 20 | Device bug fixes: session length, kept-English words, guide-aware wording, one-screen lesson | **built** |

### Step 1 — design tuning (built)

- **1.1 Level styles.** `lib/theme/level_style.dart` holds one `LevelStyle` per
  age group: prompt, answer and emoji sizes, card widths, spacing, podium and
  guide size, progress light height, corner boost, `maxAnswerCards` (3/4/4),
  `showProgressText`, `showStreakCelebration`, `showTopicLine` and
  `showAnswerExplanation`. The session screen asks for a style and never tests
  the level. Little sees three bigger cards (the correct answer is always
  kept), counts in lights only and hears the streak star without the dance.
  Middle keeps the familiar lesson. Big gets four denser cards, the question
  number, the topic name and a numeric working line after the reveal.
- **1.3 Colour check.** `tool/colour_check.dart` simulates protan, deutan and
  tritan eyes with the Machado (2009) matrices in linear light, measures CIELAB
  ΔE and tile contrast, and writes `docs/colour_check.md`. Three subject tiles
  per look were changed to keep every pair ≥6 ΔE (Meadow gk/coding, Night
  science/coding/geography, Sunset science/coding/geography). `colour_test.dart`
  keeps the table and the real palettes in step.
- **1.4 Guide moods.** `BuddyMood` grows from four faces to six: `sleepy` (used
  by the time-up banner) and `proud` (the session summary). The painter draws
  closed/lifted eyelids and a yawn/wide smile with no new assets. Calm
  animations now stop the bounce and zero the fades.
- **1.5 High legibility.** A Settings switch adds letter, word and line spacing
  plus one point of size on the phone's own font. No font is bundled: a
  Latin-only font would break Gujarati mid-sentence, and `google_fonts`
  downloads at runtime. Saved as `high_legibility`.
- **1.2 Calm night look — skipped.** Night Garden already covers the dark look.
- New explanations are numeric only (`3 + 4 = 7`), so they need no translation
  entry; `content_test.dart` enforces that.

### Step 2 — hints (built)

- `Question.hint` holds an optional hand-written nudge; `lib/data/hints.dart`
  builds a sensible clue from the answer when none is written (first letter,
  nearby number, or the answer's shape), so 1,400 prompts did not need 1,400
  hints.
- A hint appears only after the first miss, never before, so it cannot give the
  answer away on the first try. The prompt and hint are spoken.
- Hints are translated through the same table as prompts; the teacher review
  list marks the hand-written ones.

### Step 3 — maths tools (built)

- `lib/widgets/maths_tools.dart` is a tap-only counting strip and number line.
  It opens from the maths session only, keeps the question visible and never
  auto-solves anything.
- The sheet is tested at 320×568 and 411×891 with large text.

### Step 4 — four new subjects (built)

- Environment, Culture, History and Computers each have 40 questions for
  Little, Middle and Big, with their own guide and sticker.
- The content follows the same `q` / `qi` / `qb` builders, keeps answers to four
  options and gives every question a topic.
- Fourteen islands now cover the new subjects. The new prompts, labels and
  topics went through the translation pipeline and the teacher review CSV.

### Step 5 — seasons and home activities (built)

- `lib/data/seasons.dart` picks the season from today's date (spring, summer,
  monsoon, autumn, winter), holds six screen-free home activities per season
  and a bonus-only quiz subject.
- `lib/data/questions/seasonal.dart` has seven questions per season.
- `lib/screens/season_screen.dart` is opened from the "This season" card in
  Milo's World. Activities can be ticked off; ticks are saved in
  `season_activities` and survive updates.
- The seasonal quiz gives bonus stars only and never changes a subject score.

### Step 6 — weekly report (built)

- `Progress.weekReport()` returns seven `DayReport`s (stars, answers, seconds,
  date) from `day_stars_<date>`, `day_answered_<date>` and `usage_<date>`.
- The grown-ups Progress tab shows three totals, a small bar per day and a
  friendly empty state. It compares the child only with their own week, never
  with another child.

### Step 7 — weekly story (built)

- `weeklyStory(level, date)` in `lib/data/readings.dart` rotates through the ten
  stories for an age group in a fixed order, one per week, using only the date.
- The library shows "This week's story" as its first card. Tapping it opens the
  normal reader at that story, so Previous and Next still work.
- The card shows a friendly tick once the story is finished.

### Step 8 — voice and profile specs (built as documents)

- `docs/voice_recordings_spec.md` describes an optional local voice pack:
  folder layout, manifest, Opus settings, recording direction, fallback to TTS,
  licensing and the checks before a pack is accepted. No download and no new
  package.
- `docs/profiles_spec.md` describes up to four local child profiles, the key
  namespacing, migration from today's single child, the grown-ups UI, backup
  format and privacy. Nothing is built yet; the document is the agreed design.

### Step 9 — local backup and restore (built)

- `lib/data/backup.dart` writes `milo-progress.json` to the app's documents
  folder with `path_provider`. There is no share sheet and no network call.
- The file names the app and a format number, and holds only keys the app owns.
  A restore validates every value first, then replaces those keys in one go;
  a missing, foreign, empty or malformed file changes nothing.
- Grown-ups → Settings → Backup has "Save a backup" and "Restore a backup",
  with a confirmation before a restore and a plain message afterwards.
- `Progress.snapshot()` / `Progress.restore()` keep the list of owned keys in
  one place, and `test/backup_test.dart` covers the round trip, the refusals
  and the untouched foreign keys.

### Step 10 — trilingual printable worksheets (built)

- `lib/data/worksheet.dart` takes the app language: `build(..., language:)` and
  `buildTables(level, language:)`. English keeps the PDF's built-in Helvetica;
  Gujarati and Hindi use four small Noto faces bundled in `assets/fonts/` and
  loaded once through a cache. Nothing is fetched at print time.
- `WorksheetBuilder.isPaperFriendly(q, language)` checks the *translated* words,
  so a sheet never contains a glyph the chosen font cannot draw. Body outlines,
  picture questions and emoji questions are skipped as before.
- The grown-ups screen passes `Progress.instance.language`, and the PDF filename
  names the language. `test/worksheet_language_test.dart` covers all three.

### Step 11 — Milo's Market money game (built)

- `lib/games/market_screen.dart`, opened from the Play Park at 55 stars.
- Coins are 1, 2 and 5 for Little, plus 10 for Middle, plus 20 and 50 for Big.
  Five items per play; tap a coin to add it and tap a paid coin to take it back.
  Overpaying is refused gently, a hint arrives after two misses, and one star is
  earned per solved item up to three.
- `MarketScreen({items})` lets a test fix the stall; `test/market_test.dart`
  covers payment, take-back, overpay and the star cap.

### Step 12 — Know your country, certificates and badges (built)

- `lib/data/questions/country.dart` is a thirteenth subject: 20 questions per
  level (60 in all), registered in `subjects.dart` and translated through the
  normal pipeline.
- `lib/data/certificates.dart` builds a printable English certificate from real
  progress (readings, maths stars, total stars), so the sheet says something
  true about the child.
- `lib/data/badges.dart` adds cosmetic badges (`streak3`, `stars10`, `maths`,
  `reader`, `explorer`, `stars100`). Badges never unlock anything and never
  change star pacing; the emoji lives on the badge and the name comes from
  `Strings.badgeTitle`.

### Step 13 — island story episodes (built)

- `lib/data/island_stories.dart` holds one short five-line episode per island,
  written in English and Gujarati by hand, starring the friend who leads it.
- An unlocked island card shows a small book button beside the play arrow. It
  opens the library reader with that one episode and the "Island story" label
  instead of an age pill (`ReaderScreen(badgeLabel:)`).
- Episodes save their ticks in `read_items`, so `libraryReadCount()` is used for
  the "x of 60" count and `readCount` never includes them.

### Step 14 — festival packs (built)

- `lib/data/festivals.dart` holds ten packs (Makar Sankranti, Republic Day,
  Holi, Eid, Independence Day, Ganesh Chaturthi, Navratri, Diwali, Children's
  Day, Christmas), each with a hand-written English/Gujarati story and three
  screen-free home ideas.
- `activeFestival()` picks the pack whose window contains today: three days
  either side of the main day. Dates are written down for 2026 to 2028 because
  the lunar festivals move; a year without dates shows no card rather than a
  guessed one.
- `lib/screens/festival_screen.dart` reads the story in the normal reader with
  the "Festival story" label and ticks ideas in the same saved list as the
  seasonal ideas. The world map shows the card above the season card.
- `test/festivals_test.dart` covers the content, the window and a saved tick.

### Step 15 — practice sheet (built)

- `WorksheetBuilder.buildPractice(questions, level, {language})` reuses the
  shared sheet builder, keeps the order it is given, skips paper-unfriendly
  questions and caps the sheet at ten questions.
- Grown-ups → Progress has a **Print practice sheet** button beside "Practise
  these". It feeds `reviewQuestions(level)` (weakest topic first) into the
  builder and prints through `Printing.layoutPdf`, so it uses the same offline
  fonts and language as the other worksheets.
- With no weak topics yet it shows a friendly message instead of printing a
  blank sheet. `test/worksheet_language_test.dart` builds a practice sheet in
  each language.

### Step 16 — Sorting Baskets and Rhyme Time (built)

- `lib/data/sorting.dart` holds three rounds per level, each with two baskets
  and three things. `lib/games/sorting_baskets_screen.dart` shows one thing at a
  time, takes a basket tap, gives one bonus star per finished round up to 3, and
  glows the right basket after two misses. Play Park entry at 75 stars.
- `lib/data/rhymes.dart` holds four English word families per level and builds
  three rounds. `lib/games/rhyme_time_screen.dart` reuses `QuizGameScreen` with a
  repeatable prompt; `QuizRound.englishOnly` keeps the answer words in English so
  the rhyme still works in Gujarati and Hindi. Play Park entry at 85 stars.
- `test/sorting_test.dart` and `test/rhyme_test.dart` cover the data, a full
  play, the gentle hints and the star locks.

### Step 17 — more outfits and sticker page 3 (built)

- `MiloOutfit` gains glasses (80 stars), a bow tie (110) and a party hat (150),
  all painted in `lib/widgets/buddy/buddy_head.dart` with translated names.
- `lib/data/stickers.dart` gains ten stickers (36 in all). Page 2 holds ten and
  opens at 16 stickers; page 3 holds the last ten and opens at 26. The challenge
  test checks both pages.

### Step 18 — sheets that follow the subject, Save as PDF, own questions, calmer voices (built)

- **Worksheets follow the picker.** The card's main button is named after the
  chosen subject, a quiet line says what will print, and the times-tables block
  only appears while Maths is selected. The old `tablePrint` wording is gone.
- **Save as PDF beside Print.** `_deliverSheet` in `lib/screens/parent_screen.dart`
  backs the subject sheet, the times tables, the certificate and the practice
  sheet. Printing stays on `Printing.layoutPdf`; saving goes through
  `lib/data/pdf_saver.dart` and a `milo/pdf` MethodChannel in
  `android/.../MainActivity.kt` that launches `ACTION_CREATE_DOCUMENT` and writes
  the bytes to the picked URI. No permission and no new package; a cancel, a
  failure and an unsupported platform each get their own gentle message.
- **Your own questions.** `lib/data/custom_questions.dart` holds the model, the
  gentle validation and the JSON storage under `custom_questions`;
  `lib/screens/custom_questions_screen.dart` is the list and form;
  `lib/data/session_questions.dart` mixes at most two into a session that still
  asks seven and also feeds worksheets and Teach the guide. English only. Inside the
  form the extra-answer button says "Add an answer" (`Strings.addAnswer`), so a
  grown-up never mistakes it for a second question.
- **Calmer voices.** `voicePitch` narrowed to about 0.9–1.15, `voiceRate` to
  0.34–0.46, and a new `voiceSlot` shares the phone's several offline voices
  between the friends. `Speech.offlineVoices` lists only voices that work offline,
  best first; Settings → Storyteller voice saves the choice per language as
  `tts_voice_<locale>` and reads a sample on tap.
- `test/custom_questions_test.dart` and `test/print_voice_test.dart` cover the
  data, the channel, the wording and the voice list. 402 tests pass, 3 skipped.
- Checked on a real phone: the worksheet card follows the subject, "Save as PDF"
  wrote a 2-page `maths_little_english.pdf` to Downloads through the system
  picker, the storyteller list showed only offline voices and saved the pick, and
  a saved English/Little question was asked as question 6 of 7 in a session.

### Step 19 — picture play and picture-pattern Reasoning (built)

- **Pictures, a fourteenth subject.** `lib/data/questions/pictures.dart` holds 40
  picture-only questions for each level (matching, sorting, comparing and simple
  patterns). They are built with the new `qip()` helper in
  `lib/data/questions/helpers.dart` and carry `Question.picturesOnly`.
- **Picture-only answer cards.** `_OptionCard` in
  `lib/screens/session_screen.dart` draws the emoji larger and hides the word
  while keeping it in `Semantics`, so TalkBack, the answer index, hints and the
  grown-ups dashboard still have it. Picture-only hints use
  `S.hintLookAtPictures` instead of a letter clue.
- **Picture-pattern Reasoning.** 22 Reasoning questions were swapped one-for-one
  (6 Little, 8 Middle, 8 Big) for series, repeating-pattern and odd-one-out
  questions, so Reasoning still has exactly 40 per level and now mixes picture
  patterns with word questions.
- **No picture worksheets.** `Subject.paperWorksheets` (false for Pictures) and
  the new `worksheetSubjects` list keep the subject out of the grown-ups picker;
  `WorksheetBuilder.isPaperFriendly` also rejects a picture-only question.
- The star ceiling moves to 14 × 30 + 40 = 460. `test/pictures_test.dart` plus
  updates to the content, worksheet and dump tests cover it.

### Step 20 — device bug fixes (built)

Four problems found on a real phone after step 19, and the reason each one
happened:

- **A session said "Question 1 of 4".** `questionPool` in
  `lib/data/session_questions.dart` de-duplicated by prompt alone, and 40
  picture questions share only a handful of prompts ("Which one does not
  belong?"), so Pictures collapsed to four questions. It now de-duplicates with
  `questionKey(question)`, the whole signature (prompt, every answer, the visual
  line and the body target), so lookalike questions stay distinct while a
  grown-up's own question still suppresses a built-in one it repeats.
  `test/session_length_test.dart` checks seven questions for every subject and
  level.
- **Words that must not be translated were translated.** A child asked to match
  the letter "A", to pick the phonics pair "ch", or to read the music note "Do"
  saw Gujarati and Devanagari words for them: "Do" became the verb "કરો" (so the
  child was shown "KARO") and "करना", and "ch" became a surname.
  `lib/data/questions/keep_english.dart` holds a protected-token table (letter
  names, `ch`, `sh`, `th`, `wh`, and `Do Re Mi Fa So La Ti`) and
  `contentTextFor` leaves those tokens in Latin script in every language.
  Music prompts were also reworded to the plain word for a note (સૂર / सुर) so
  the sentence around them still translates, and ordinary short words such as
  "Hen", "Even" and "Maps" keep their proper translation.
  `test/keep_english_test.dart` guards the table.
- **The guide was named Milo whatever friend was picked.** The header said
  "Rosie's Learning Club" while the review card still said "Review with Milo".
  `Strings` gains `guide`, read from `Progress.instance.homeBuddy`, and every
  sentence that means the guide uses it: the review card and its spoken intro,
  the time-up banner, the reminder text and its permission line, the voice and
  storyteller lines, and the about text and worksheet footer (through
  `$appTitle`). Feature names stay fixed whoever is picked — Milo's World,
  Milo's Market — because they name the feature, teaching follows the guide, and the outfit
  cards still say Milo because they draw him. The notification channel keeps its
  id but its phone-visible label became the neutral "Learning reminders".
  `test/guide_strings_test.dart` checks all thirteen friends in all three
  languages.
- **A picture the child was asked to tap was not there.** The answer cards used
  a `Wrap`, so four Big cards (3 × 140 + 2 × 12 = 444 dp) wrapped onto two rows
  and the last row sat below the feedback bar — a blank gap on Pictures and on
  Reasoning's picture patterns. `LevelStyle` gains `answerPadding`, and
  `LevelStyle.fitted(height:, textScale:)` tightens prompt, picture, card, guide
  and podium sizes together so a lesson fits one screen on a short phone or with
  large text. `_options` now lays out a computed grid: up to three cards in a
  row, four as two rows of two, and one row on a tablet, each card measured from
  the room actually left. The feedback star no longer reserves 44 dp while a
  question is unsolved. `test/lesson_layout_test.dart` checks every answer card
  is on screen at 320×568, 360×640 and 360×804 dp, at text 1.0 and 1.3.

Checked on the phone afterwards (360×804 dp, text at 1.15×): a full
seven-question Pictures session at Big level stepped through "Question 1 of 7" to
"Question 7 of 7" with every card inside 16..344 dp across and 337..578 dp down,
four-answer Geography and Reasoning questions laid out as two rows of two, and
Little and Middle walked the same way. Sampling the screenshot inside a card
found 7,052 blue pixels in a "Blue circle" card and 7,941 red in a "Square" card,
so the pictures really paint and are not a blank space.

- **A picture sat low and to one side of its answer card.** On the phone the
  Pictures cards showed their picture nearer the bottom of the card, and some
  were cut off at the right edge. Two causes were measured, not guessed. The
  phone's emoji font lays a picture out in a box 1.245 times its font size
  across, while the picture inside is about one font size wide, so a card that
  sized a picture by its height alone gave it a box wider than the card: the box
  was squeezed against both edges, the picture was painted from the left of it
  and clipped on the right (a Little card measured a 22.3 dp gap on the left and
  4.0 dp on the right). The font also does not always paint a picture in the
  middle of its own box - a bus sat 13 dp low while a cat was almost centred - so
  centring the box alone was not enough. `lib/widgets/emoji_picture.dart` now
  draws every picture on an answer card: it fits the size to the room the card
  really has (`width - 2 x (padding + border)` divided by the font's 1.25 box
  ratio, 1.3 with a margin), gives a picture-only card 4 dp of side padding
  instead of 10, and measures each picture once offscreen - drawn into a small
  image, the edges of what was painted are read - so its own ink is moved into
  the middle. The measurement is remembered per picture, a picture that cannot be
  measured keeps the font's own placement, and a card with a word under its
  picture is unchanged. `test/lesson_layout_test.dart` now also checks that every
  picture keeps at least 5 dp clear of its card's edges and that its middle is
  within 1.5 dp of the card's middle.

Checked on the phone afterwards (360x804 dp, text 1.0x and 1.15x): the gap left
and right of a picture measured 12.7 and 12.3 dp at Little (it was 22.3 and 4.0
dp before), 12.7 and 13.0 at Middle and 18.0 and 18.3 at Big, and the gap above
and below 29.3 and 30.0 dp, so the picture sits in the middle of the card in both
directions. Eighteen pictures were measured across the three levels - mouse, cow,
bird, fish, butterfly, bat, balloon, star, leaf, tree, rocket, moon, watermelon,
red, blue and yellow shapes, and a Reasoning "What comes next?" pattern - and
every one was within 0.7 dp of the middle across and 0.8 dp down.



### Step 21 - free tier and the one-time unlock (built)

The app was complete and free; this step adds one way to pay for it without
ads, a subscription or an account, and keeps everything a child has already
learned open.

- **The free tier is one place.** `Progress` holds `freeSubjectIds` (Maths,
  General Knowledge, Pictures), `freeGameIds` (Catch the fruit, Memory Pairs),
  `freeThemeIds` (Meadow Light), `freeIslandCount` (3) and
  `hasAllLevels => ownsFull`, and the screens ask `isSubjectUnlocked`,
  `isGameUnlocked`, `isThemeUnlocked`, `isIslandUnlocked`, `isLibraryUnlocked`
  and `hasAllLevels`. A locked tile shows a padlock and `S.askAGrownUp`, never a
  price; the tap is gentle and spoken, exactly like a star lock.
- **Printables, Challenge, Review with Milo and Teach the guide stay open.** A
  child who already made worksheets or played the Challenge does not lose them,
  and the unlock body promises "every poem and story" instead of printables.
- **The unlock card** is in Grown-ups > Settings, behind the maths gate. It
  shows the body, the free-tier note, the store's localised price when it can be
  fetched, `S.unlockButton`, `S.restorePurchase` and `S.restoreHint`; after a
  purchase it says `S.unlockAlreadyOpen`. Prices are set in Play Console, never in
  code.
- **The seam.** `lib/data/billing.dart` holds `UnlockProducts` (`unlock_all`,
  `seasonal_pack`), the outcomes (`bought`, `restored`, `alreadyOpen`, `pending`,
  `nothingToRestore`, `unavailable`, `cancelled`), `Billing.instance` and
  `sync()`. `lib/data/play_billing.dart` implements it on `in_app_purchase`:
  it listens to the purchase stream from the first frame, acknowledges a purchase
  once it is saved, never acknowledges a pending one, waits up to five minutes
  for a slow sheet (then says pending) and fifteen seconds for a quiet restore
  (then says nothing was found). `main.dart` creates it on Android only and runs
  `unawaited(billing.sync())`, so a phone with no Play Store still opens at once.
- **Grandfathering.** `_grandfatherUnlock()` sets `owns_full = true` when the key
  is absent and the phone has played before; an explicit saved `false` is never
  overwritten, which is what makes a free-tier test possible.
- **Saved keys** `owns_full`, `owned_packs`, `unlock_offers_seen`, `unlock_taps`
  and `purchases_ok` are all in `Progress.ownsKey`, so a backup carries the
  unlock to a restored phone.
- **Manifest and TalkBack.** `com.android.vending.BILLING` is the only added
  permission (no AD_ID, no INTERNET in the release manifest), and `ChunkyButton`
  now sets `container: true` on its semantics so the unlock button is its own
  TalkBack stop instead of the whole card being read as one button.
- **Checked on the phone** (360x804 dp) in both states: free showed Middle and
  Big as "Locked", English and Reasoning as "Locked", only Catch the fruit and
  Memory Pairs open in the Play Park, the first three islands open and Puzzle
  Cove / Knowledge Grove "Locked. Ask a grown-up to open this one.", and the
  unlock card with no price because the product is not in Play Console yet.
  Restored, the card reads "Everything is already open on this device." and the
  "Unlock everything" button is its own TalkBack node.
- **Still open:** the `unlock_all` and `seasonal_pack` products, prices and
  licence testers in Play Console, which cannot be set up from the build machine,
  so a live purchase and live restore are untested on a real account.

### Step 22 - the level tabs centred (built)

Three age cards sit under the header, and they looked misaligned on the phone.
The cards themselves were already identical (304 x 291 px, 16 dp margins, 12 dp
gaps), so the row was not the cause. The content inside each card was: the
`Stack` in `_LevelCard` kept Flutter's default `Alignment.topStart`, and because
the card hands it a tight width, the `Column` (`mainAxisSize: min`) was laid out
against the left edge instead of the middle. The ages line had 18 px of room on
its left and 84 px on its right, and every line sat about 31 px (10 dp) left of
the card's middle, which is what the eye read as misalignment.

`Stack(alignment: Alignment.center)` fixes it. The lock icon stays pinned to the
top-right and is far from the centred content. Measured again on the phone
(360x804 dp): the ages line went from 18/84 px to 49/53 px and the emoji from
81/143 px to 112/112 px, while the three cards keep identical line heights
(name 613-648 px, ages 678-709 px). `test/layout_test.dart` now checks the
centring at 360, 411 and 1024 dp, for both the stacked phone layout and the
side-by-side tablet one.

### Step 23 - release identity, icon, splash and privacy (built)

Four things that are cheap now and expensive after the first upload.

- **Package id.** `com.example.body_buddies` becomes
  `com.dhruvapps.kidslearning` in `namespace`, `applicationId` and the Kotlin
  folder. Play keys an app on this string forever, and a change later would be a
  new app with no installs, no reviews and no saved progress.
- **Signing.** A release build reads `android/key.properties` and signs with an
  `upload` key. Without that file it stops with a message pointing at
  `docs/RELEASE.md`; it never falls back to the debug key, which Play rejects and
  which a real install cannot be updated over. `key.properties`, `*.jks` and
  `*.keystore` stay git-ignored. The key itself is made in Android Studio, not on
  the build machine.
- **Icon and splash.** `test/icon_gen_test.dart` (run with `ICON_GEN=1`) paints
  the five legacy PNGs, the five adaptive-foreground PNGs and a 384 px splash
  picture straight from `BuddyHeadPainter`, so the launcher shows the same friend
  the app does. The adaptive icon is declared in
  `mipmap-anydpi-v26/ic_launcher.xml` over the meadow sky colour, the launch
  drawables put that picture on that colour instead of the template white, and
  `values-v31/styles.xml` gives Android 12's own splash the same colour and icon.
- **Privacy.** `docs/privacy_policy.md` states the offline promise in plain
  words, lists every permission and every saved key, explains the microphone and
  the Google Play purchase, and says how a grown-up deletes everything. The same
  file carries the Play data-safety answers. The support address is a placeholder
  until the real one exists.

The launcher label stays "Milo's Learning Club" while `S.appTitle` follows the
picked guide; that mismatch is parked with the naming decision on purpose.
