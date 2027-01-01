# Milo's Learning Club — Full Project Summary

**From the first idea to today's build.**
Living document: update it as the app grows. Written for research, planning and
hand-over, not for children.

Last updated: 8 November 2026

---

## 1. Snapshot

| Item | Value |
| --- | --- |
| App name | Milo's Learning Club |
| Project folder | `body_buddies_v2` |
| Package | `com.dhruvapps.kidslearning` (permanent) |
| Version | `1.0.0+1` |
| Platform | Android only (`minSdk 24`, `targetSdk 36`) |
| Framework | Flutter 3.47.8 / Dart 3.13.7 |
| Audience | Children aged 3 to 9 |
| Languages | English, Gujarati and Hindi (content and voice) |
| Network | App works fully offline; no accounts, ads, analytics or cloud. The one-time unlock uses Google Play's own billing sheet on the phone |
| Code size | 99 Dart files in `lib` |
| Tests | 44 test files; **428 pass, 3 skipped** (see the gate output at the end) |
| Content | 13 subjects × 3 levels × 40 questions + Know your country 3 × 20 = **1,620 fixed questions** + random maths + 35 seasonal + 90 story questions |
| Readings | **60** library poems and stories, **14** island episodes and **10** festival stories, English + Gujarati |
| Translations | **4,881** English → Gujarati and **4,886** English → Hindi entries |
| Interface strings | about **600** phrases in `strings.dart`, each with English, Gujarati and Hindi |
| Games | **11** (Catch the fruit, Memory Pairs, Pattern Parade, Odd One Out, Listen & Find, Bubble Count, Beat Echo, Milo's Market, Flag Match, Sorting Baskets, Rhyme Time) |
| Voice | 4 short lines the grown-up can record (greeting, right answer, try again, well done), plus a picker for the phone's own offline voices |
| World | **14** islands, **36** stickers over three pages |
| Outfits | 7 (none, cap, scarf, crown, glasses, bow tie, party hat), earned with stars |
| Sounds | 3 short WAV files (cheer, oops, pop) |
| Debug APK | ~184 MB (debug, all ABIs); release size not yet measured |
| Device used for checks | Realme RMX3844, Android, serial `946b3013` |

Quality gates at this moment:

```text
dart format lib test tool   → no changes
flutter analyze             → No issues found
flutter test --concurrency=1 → 428 passed, 3 skipped
flutter build apk --debug   → APK builds
```

The three skipped tests are developer tools, not broken tests (see §8).

---

## 2. The idea

Most early-learning apps for Indian children are either English-only, full of
ads, or need a fast internet connection. Many families who want Gujarati
medium content have almost nothing offline that a 3-year-old can use alone.

The idea behind Milo's Learning Club:

> A calm, offline storybook world where a small child taps pictures, hears every
> question read aloud in their own language, and earns stars and stickers by
> learning — never by paying, waiting or watching an ad.

Design consequences that shaped everything:

1. **Tap only.** No typing, no drag-and-drop, no reading required to start.
2. **Everything is spoken.** Every prompt, option and feedback line has TTS.
3. **Gentle feedback.** Wrong answers get a soft retry, never a red X. After two
   misses the right answer is shown, so the child always ends on a win.
4. **Short sessions.** Seven questions, then a summary. A child can finish.
5. **Earned, never bought.** Stars, stickers, islands and outfits come from play.
6. **Offline by construction.** Translation happens at build time; the phone
   never calls a server.
7. **Grown-ups behind a gate.** A small maths question keeps children out of
   settings and progress data.

---

## 3. What a child can do today

### 3.1 Home screen

- Milo greets the child by voice; the greeting follows the chosen language.
- Three level cards: **Little** (3–5), **Middle** (6–7), **Big** (8–9).
  The level is saved and used by every subject and game. Each card centres its
  emoji and its two lines, both on a phone (emoji above the words) and on a
  tablet (emoji beside them), so the three tabs line up with each other;
  `test/layout_test.dart` checks the centring at 360, 411 and 1024 dp.
- Fourteen subject tiles, each showing its own star count. On the free tier the
  other eleven show a padlock and ask for a grown-up (see 3.24).
- Big buttons for **teaching the guide**, **Play Park**, **Challenge** and **Milo's
  World**, plus **Grown-ups** in the corner.
- The chosen friend stands in the header. Tapping the friend opens the guide
  picker, which lists all thirteen friends with their animal names.
- Below the fixed header the whole page scrolls as one list: level cards,
  actions, Challenge, daily goal, review and the subject grid. The cards never
  freeze above a separately scrolling grid, so the subjects stay reachable on a
  small phone.
- A time-up banner appears when the daily limit is reached.

### 3.2 A session

- Seven questions from the chosen subject and level, shuffled with
  `List.of()` so the const source lists are never mutated.
- The question is spoken automatically. Tapping the prompt replays it.
- Answer cards are large, with optional emoji above the label.
- First-try correct → cheer sound, praise, star. If the grown-up has recorded
  their own "right answer" line in the current language, that plays instead of
  the guide's voice.
- Wrong → gentle "try again" wording, card shakes softly, no red X. A grown-up's
  "try again" recording is used the same way.
- Second miss → the correct card is highlighted and the answer is revealed.
- End screen: stars earned, a friendly line from the guide, and a way back. A
  grown-up's "well done" recording plays first, then the guide still speaks the
  star count so the reward is never lost.
- The lesson grows with the child (§3.13): Little sees three bigger cards and
  counts in lights, Middle keeps the familiar lesson, Big sees four denser
  cards, the question number, the topic name and a short line of working after
  the answer is revealed.
- A lesson is one screen, never a scroll. `LevelStyle.fitted(height:, textScale:)`
  tightens the prompt, picture, card, guide and podium sizes together on a short
  phone or with the phone's large text, and the answer cards use a computed grid
  (up to three in a row, four as two rows of two, one row on a tablet) instead of
  a `Wrap`, so a picture the child is asked to tap is never stranded below the
  feedback bar. A star is drawn only once the answer is in, so it does not
  reserve room while a question is open. `test/lesson_layout_test.dart` guards
  this at three phone sizes and two text sizes.
- A picture on an answer card is drawn by `lib/widgets/emoji_picture.dart`. The
  phone's emoji font lays a picture out in a box about a quarter wider than its
  font size, and it does not always paint the picture in the middle of that box,
  so the widget fits the size to the room the card really has and measures each
  picture once offscreen to put its own ink in the middle. A card with a word
  under its picture keeps the font's own placement.

### 3.3 Stars and bonus stars

| Pool | Earned from | Spends on |
| --- | --- | --- |
| Subject stars | First-try correct answers in a subject | Subject tiles, islands, outfits, games locks, Challenge unlock |
| Bonus stars | Streaks, teaching the guide, games | Stickers, islands, outfits — **never** a subject score |

- A streak of 3 and a streak of 6 first-try answers each give one bonus star.
  A broken streak simply restarts; nothing is taken away.
- Play Park games cap at **3 bonus stars per play**; the fruit game caps at
  **5** in its 20-second round.
- Bonus stars are stored separately in `shared_preferences`.
- **Stars that open things are capped** so one easy subject cannot carry the
  whole map: each subject contributes at most **30** unlock stars and bonus stars
  at most **40**. `unlockStarsFor`, `unlockBonusStars`, `totalStars` and
  `stickerCount` use the capped numbers; `earnedStars` and each subject tile keep
  the real total. With fourteen subjects the ceiling is 14 × 30 + 40 = 460, so
  the last island (130 stars) stays reachable. Grown-ups → Progress shows both
  totals and explains the difference.

### 3.4 Teach the guide

- Five rounds where Milo "guesses" an answer and the child corrects him.
- One bonus star per corrected answer.
- Uses the same question banks, localized, with Milo's own voice.

### 3.5 Play Park

| Game | Skill | Unlock | Bonus stars |
| --- | --- | --- | --- |
| Catch the Fruit | Reaction, hand-eye | Always open | up to 5 (20-second round) |
| Memory Pairs | Memory | Always open | max 3 |
| Pattern Parade | Sequencing | Always open | max 3 |
| Odd One Out | Categorising | 15 stars | max 3 |
| Listen & Find | Listening, vocabulary | 25 stars | max 3 |
| Bubble Count | Counting | 35 stars | max 3 |
| Beat Echo | Rhythm, memory | 45 stars | max 3 |
| Milo's Market | Money, adding | 55 stars | max 3 |
| Flag Match | Flags, countries | 65 stars | max 3 |
| Sorting Baskets | Categorising | 75 stars | max 3 |
| Rhyme Time | Listening, phonics | 85 stars | max 3 |

All games are tap only, spoken, built with built-in Flutter animations, respect
the daily limit, and record one play in the grown-ups stats. On the free tier
only Catch the Fruit and Memory Pairs are open; every other game also needs the
one-time unlock (3.24), and its star lock still applies on top.

Flag Match paints a flag from its bands and emblem (12 countries in
`lib/data/flags.dart`) and asks the child to tap the country it belongs to. Five
flags per play, one bonus star per solved flag up to 3, no timer. After two
misses the first letter of the country's name appears; the answer itself is
never given away. Flags are painted, never loaded as pictures, so the game stays
offline and crisp.

Sorting Baskets (`lib/games/sorting_baskets_screen.dart`, data in
`lib/data/sorting.dart`) shows one thing at a time and two baskets. Three rounds
of three things per play; a finished round earns one bonus star up to 3. A wrong
basket is gentle, and after two misses the right basket glows green without
writing out the answer. Each level has its own rounds, from fruit and animals for
Little to living/non-living and flying/swimming for Big.

Rhyme Time (`lib/games/rhyme_time_screen.dart`, data in `lib/data/rhymes.dart`)
hears a word and asks for the word that rhymes. It reuses `QuizGameScreen` for
three rounds, one bonus star per right answer up to 3, a repeatable prompt and
the same gentle retry. The rhyme words stay in English because the ending sound
is what matters; only the prompt is translated (`QuizRound.englishOnly`).

### 3.6 Poems and stories (the library)

- A ninth tile on the home screen opens the library.
- Ten poems and ten stories for each age group, **sixty in all**, written by
  hand in English and Gujarati. A rhyme and a rhythm do not survive machine
  translation, so every poem has its own Gujarati version instead of a
  word-for-word copy.
- A child picks Poems or Stories, then Little, Middle or Big.
- The reader speaks **one line at a time** and highlights the line it is
  reading, so the words and the voice stay together. Tapping any line starts
  from there, a language button swaps the whole reading, Previous and Next move
  through the list, and a short moral ends each one.
- Finishing a reading earns a tick and a spoken word of praise. The count is
  saved on the phone and shown in the grown-ups Progress tab.
- Reading counts towards the daily time limit and is blocked when it is up.
- The library needs the one-time unlock (3.24); on the free tier its card asks
  for a grown-up, while island and festival stories that are already open still
  read normally.
- The first card in the library is **This week's story**. It changes every
  Monday in a fixed order through the ten stories for the chosen age group, so
  no story repeats until all ten have had a turn. It opens in the normal reader,
  and a finished weekly story shows a friendly tick.
- Every island also has **one short story episode** (`lib/data/island_stories.dart`),
  five lines in English and Gujarati, starring the friend who leads that island.
  A book button on an open island card reads it in the same reader. Episodes and
  festival stories save their ticks in the same list, but they are not part of
  the library, so the "x of 60" count uses `libraryReadCount()`.

### 3.7 Challenge round

- Opens at **60 stars**.
- Seven questions, one from each of seven different subjects drawn from all
  fourteen, all at Big level.
- Gives **bonus stars only** — never a subject's score.
- Ends with a Champion badge.

### 3.8 Milo's World

Fourteen storybook islands, each leading to its subject:

| Island | Stars | Subject |
| --- | --- | --- |
| Maths Meadow | 0 | Maths |
| Story Bay | 10 | English |
| Weather Peak | 20 | Science & Body |
| Puzzle Cove | 30 | Reasoning |
| Knowledge Grove | 40 | General Knowledge |
| Robot Ridge | 50 | Coding |
| Music Shore | 60 | Music |
| Explorer Isle | 70 | Geography |
| Green Grove | 80 | Environment |
| Space Station | 90 | Science & Body (deeper) |
| Celebration Cove | 100 | Culture |
| Treasure Isle | 110 | Geography (deeper) |
| Time Cliffs | 120 | History |
| Circuit City | 130 | Computers |

- **36 stickers**, one per 5 stars. Page 1 holds 16; page 2 opens with ten more
  once page 1 is full, and page 3 opens with the last ten once page 2 is full.
- Islands and stickers count bonus stars, so play in games still moves the map.
- On the free tier the first three islands (Maths Meadow, Story Bay, Weather
  Peak) are open; the rest also need the one-time unlock (3.24), and their star
  total still applies on top.
- In the three days either side of a festival, a **festival pack** card appears
  above the season card (`lib/data/festivals.dart`): a hand-written story in the
  normal reader plus three screen-free home ideas. Packs exist for Makar
  Sankranti, Republic Day, Holi, Eid, Independence Day, Ganesh Chaturthi,
  Navratri, Diwali, Children's Day and Christmas, with dates written down for
  2026 to 2028. Nothing is downloaded; a year without dates shows no card.

### 3.9 Outfits

Milo's outfit is earned, never bought:

| Outfit | Total stars |
| --- | --- |
| None | 0 |
| Cap | 15 |
| Scarf | 35 |
| Crown | 60 |
| Glasses | 80 |
| Bow tie | 110 |
| Party hat | 150 |

### 3.10 Grown-ups area

Behind a maths gate, with two tabs.

**Progress**

- Stars per subject, bonus stars, best streak, games played, things taught to
  Milo.
- **Stars that open things**: the capped unlock total beside the real earned
  total, with a short explanation that each subject adds at most 30 and bonus
  stars at most 40, so one easy subject cannot carry the map.
- Poems and stories read, out of the sixty in the library.
- Weak topics: questions missed, grouped by subject, with a miss count.
- **This week**: stars earned, questions answered and days played over the last
  seven days, with a small bar for each day. It compares the child only with
  their own week.
- Reward summary (outfits, stickers, islands).

**Settings**

- Sound effects, vibration, spoken questions, slower voice.
- Calm animations (reduce motion) and text size.
- Level, language (English / Gujarati / Hindi), guide character.
- Daily time limit, extra minutes, daily reminder time.
- **Your voice**: record the greeting, right answer, try again and well done in
  the grown-up's own voice. A take is used only in the language it was recorded
  in and while its file exists; otherwise the phone's voice says the same words.
  A refused microphone is explained, a take shorter than 0.7 seconds never
  replaces a good one, and the "well done" clip plays first at the end of a
  session before the guide speaks the star count.
- **Storyteller voice**: pick which voice already installed on the phone speaks
  the friends' lines, or keep the phone's own choice. Only voices that work
  offline are listed, the clearest and quickest come first, and tapping a row
  saves it and reads a short sample straight away. The choice is saved per
  language as `tts_voice_<locale>`; a phone with a single voice keeps its own and
  the friends are told apart by their gentle pitch and speed.
- **Your own questions**: write extra questions for one subject and level. A
  session uses at most two of them and the app asks its own for the rest; they
  are always read in English and they travel in a backup.
- **One-time unlock**: the free tier in plain words, the store's own localised
  price when the phone can fetch it, "Unlock everything" and "Restore purchase".
  There are no ads and no subscription; one purchase opens every subject, level,
  game, island, the library and the two extra looks for ever. A phone that
  already had progress before the unlock existed stays fully open, and an
  explicit saved `false` is never overwritten. Once bought, the card says
  "Everything is already open on this device."
- **Backup**: save `milo-progress.json` to the app's documents folder, or
  restore it. The file stays on the phone; a restore asks first and reports what
  happened.
- A note with install steps if the phone has no Gujarati voice.
- Reset with a confirmation dialog, and About.

### 3.11 Worksheets

- Choose subject + level → a PDF with ten questions and an answer key. The sheet
  always follows the subject picker, so an English sheet holds English
  questions. A quiet line under the pickers says exactly what will print.
- Every sheet offers **Print** and **Save as PDF** side by side. Printing goes
  through the `printing` package (the Android spooler also offers "Save as PDF");
  saving opens the phone's own file picker through a small `milo/pdf` channel in
  `MainActivity.kt` using `ACTION_CREATE_DOCUMENT`, so the grown-up chooses the
  folder and file name. Neither route needs a permission or a new package, and
  both use the same bytes.
- **Times tables (Maths only)**: the table booklet appears in the card only while
  Maths is selected, labelled with the tables for the chosen level. It stays a
  separate booklet rather than being mixed into the subject sheet.
- **Follows the app language**: English uses the PDF's built-in font; Gujarati
  and Hindi use small Noto faces bundled in `assets/fonts/`, so nothing is
  downloaded at print time. Picture, emoji and body-outline questions are
  skipped so every word prints.
- **Print practice sheet** in the Progress tab builds a ten-question sheet from
  the child's weakest topics (`reviewQuestions(level)`), keeps the paper-friendly
  questions in their weak-first order and prints or saves it with the same
  language and fonts. When there is nothing to practise yet it says so instead of
  printing a blank page.

### 3.12 Daily reminder

- One local notification per day at a chosen time.
- Uses `flutter_local_notifications` + `timezone`, survives reboot.
- Asks for Android 13+ notification permission.
- Nothing leaves the phone.

### 3.13 The lesson grows with the child

The three age groups share one lesson screen, but not one layout. The rules
live in `lib/theme/level_style.dart` (`LevelStyle.of(level)`), so no screen
tests the level itself.

| | Little (3–5) | Middle (6–7) | Big (8–9) |
| --- | --- | --- | --- |
| Answer cards | 3, bigger | 4 | 4, denser |
| Question number | no, lights only | yes | yes |
| Topic name | no | no | yes |
| Working line after a reveal | no | no | yes |
| Streak dance | spoken star only | yes | yes |
| Corners | softer | theme default | crisper |

- The correct answer is always kept when Little's extra wrong choices are
  dropped, so the card set never hides the answer.
- The working line is numeric (`3 + 4 = 7`), so it needs no translation. A
  content test keeps letters out of it.
- The guide has six faces: happy, thinking, cheering, encouraging, sleepy and
  proud. It listens (`thinking`) while a question is read and looks `proud` on
  the summary; `sleepy` marks the used-up time banner.
- Calm animations now stop the guide's bounce and zero the fade durations, not
  just the bigger celebrations.

### 3.14 Roomier letters (high legibility)

- A switch in Grown-ups → Settings, under Text size, for a child who finds
  reading hard.
- Adds 0.5 px between letters, 1.6 px between words, a 1.45 line height and one
  extra point of size to the theme's text.
- It deliberately does **not** bundle a font: `google_fonts` downloads at
  runtime, and a Latin-only bundled font would make Gujarati change face
  mid-sentence. The phone's own font is kept.
- Saved as `high_legibility`, off by default.

### 3.15 This season (home activities and a bonus quiz)

- A "This season" card in Milo's World opens the current season: spring,
  summer, monsoon, autumn or winter, picked from today's date.
- Six screen-free ideas per season (a nature walk, a kitchen helper, a story to
  tell) can be ticked off. Ticks are saved and never expire.
- A short quiz gives **bonus stars only**. It never changes a subject score, so
  a child cannot lose ground by joining in.
- In the three days either side of a festival, a **festival pack** card appears
  above the season card (`lib/data/festivals.dart`): a hand-written story read in
  the normal reader, plus three screen-free ideas ticked in the same saved list.
  Ten packs cover Makar Sankranti, Republic Day, Holi, Eid, Independence Day,
  Ganesh Chaturthi, Navratri, Diwali, Children's Day and Christmas. Dates for
  2026 to 2028 are written down because the lunar festivals move; nothing is
  downloaded, and a year without dates simply shows no card.

### 3.16 Hints after a first miss

- After the first gentle miss, a clue appears under the question and is spoken.
- Most clues are built from the answer itself (its first letter, a nearby
  number); a few questions have a hand-written hint where that would confuse.
- The hint appears only after a miss, never on the first try, and never says the
  answer.

### 3.17 Maths tools

- A tap-only counting strip and number line open from the maths session.
- They stay in a sheet over the question, so the child can count without losing
  the question. Nothing is solved automatically.
- The sheet fits 320×568 and 411×891 with large text.

### 3.18 Local backup and restore

- Grown-ups → Settings → Backup writes `milo-progress.json` to the app's
  documents folder. It holds stars, ticks, season activities, settings and the
  weekly counters.
- Restore validates the app name, format and every value before writing
  anything. A missing, foreign, empty or malformed file changes nothing.
- No share sheet, no upload, no new permission: the file stays on the phone and
  a grown-up copies it over USB if they want a copy elsewhere.

### 3.19 Times tables (under Maths)

- The Maths home tile and the Maths Meadow island open a small hub with
  **Practice sums** (the normal 7-question session) and **Times tables**.
- Little learns tables 1–5 and 10, Middle 1–12 and Big 1–30, each table from
  ×1 to ×10. The learning card reads one line at a time; a line is tapped to
  hear it again.
- **Quiz me** asks 7 questions from that table, and **Mixed tables** takes 7
  pairs from every table the level knows without repeating a pair.
- A finished quiz saves its stars, misses and time under Maths, never as a new
  subject, and keeps the best score. A tick marks a table that has been
  finished, and the grid counts how many are learned.
- A printable times-table worksheet is made from the same list in
  Grown-ups → Settings → Worksheets.

### 3.20 Daily goal and the last seven days

- The home screen has a goal card: how many sessions are finished today out of
  the goal (default 3, changed from 1 to 5 in Settings).
- One finished session counts once for the day. A small strip of seven dots
  shows the last week, so a child sees their own rhythm.
- The goal is spoken when the card is opened. Nothing is ever lost or scolded;
  a missed day simply has an empty dot.

### 3.21 Review with Milo

- **Review with Milo** mixes the child's weakest topics with other questions at
  their level. It is opened from the home screen and from Grown-ups → Progress
  ("Practise these").
- It gives bonus stars only and never changes a subject's score. A child with no
  history yet is simply invited to play a subject first.

### 3.22 Story questions

- Each story carries three short questions. They are asked only after the story
  has been read, never for a poem.
- The questions give bonus stars only and use the same gentle retry and reveal
  rules as a session. The story title is the topic, so the grown-ups dashboard
  can group them.

### 3.23 Calm mode

- Grown-ups → Settings → Calm mode makes the app quieter: a slower voice, a
  still background, no sounds or buzzes and no bouncing celebration dance.
- It never changes a learning rule: sessions stay 7 questions, retries stay
  gentle and the answer is still revealed after two misses.
- The separate switches (slower voice, calm animations, sound effects,
  vibration) still work on their own.

### 3.24 Free tier and the one-time unlock

- No ads, no subscription, no accounts. The app is free to start and one
  purchase opens the rest for ever, on every phone signed into the same Google
  account.
- **Free for ever:** the Little level, Maths, General Knowledge and Pictures,
  Catch the fruit and Memory Pairs, the first three islands, Meadow Light, the
  Play Park star locks, Challenge, Review with Milo, Teach the guide, the daily
  goal and printable worksheets. Nothing a child has already learned is taken
  away.
- **Opened by the unlock:** every other subject, the Middle and Big levels, every
  other game, every other island, the Poems & Stories library, the Night Garden
  and Sunset Pop looks, and every poem and story.
- A locked tile, game, island or look shows a padlock and the gentle "Ask a
  grown-up to open this one." line, spoken as well as shown, and never a price.
- The unlock card sits in Grown-ups > Settings behind the maths gate, so a child
  never reaches a price or a store sheet.
- One purchase, restorable on a new phone, and a phone that already had progress
  before the unlock existed stays fully open.
- Prices live in Play Console (₹199 in India, $3.99 abroad), never in code, and
  the app shows the store's own localised price when it can fetch it. Details and
  the store seam are in 5.1 and in the Wave 14 milestone.

---

## 4. Content library

| Subject | Guide | Little | Middle | Big | Example topics |
| --- | --- | --- | --- | --- | --- |
| Maths | Lulu the bunny | 40 | 40 | 40 | counting, adding, taking away, doubling, halves, times tables, division, rounding |
| English | Bao the panda | 40 | 40 | 40 | alphabet, vowels, beginning sounds, rhyming, opposites, spelling, punctuation, sentences |
| General Knowledge | Ollie the owl | 40 | 40 | 40 | animals, places, helpers, safety, India, the world |
| Reasoning | Tiko the turtle | 40 | 40 | 40 | shapes, picture patterns, odd one out, sequences, comparisons |
| Pictures | Tiko the turtle | 40 | 40 | 40 | picture-only matching, sorting, comparing and simple patterns for pre-readers |
| Science & Body | Pip the penguin | 40 | 40 | 40 | body parts, senses, weather, seasons, plants, animals |
| Coding | Rosie the robot | 40 | 40 | 40 | steps, order, loops, conditions, debugging without a computer |
| Music | Kiki the monkey | 40 | 40 | 40 | loud/soft, fast/slow, instruments, rhythm |
| Geography | Zuri the zebra | 40 | 40 | 40 | land, water, maps, directions, India, continents |
| Environment | Fern the deer | 40 | 40 | 40 | animals, plants, weather, habitats, food chains, climate |
| Culture | Nila the peacock | 40 | 40 | 40 | festivals, food, clothes, music, languages, respect |
| History | Coco the camel | 40 | 40 | 40 | past and present, inventions, leaders, India's story |
| Computers | Pixel the cat | 40 | 40 | 40 | parts, input/output, steps, internet safety, care |
| Know your country | Milo the puppy | 20 | 20 | 20 | flags, capitals, landmarks, continents, famous places |
| Seasonal | — | 7 per season | 7 per season | 7 per season | five seasons × seven questions, bonus stars only |

- Every list lives in `lib/data/questions/<subject>.dart`; `lib/data/subjects.dart`
  only points at the lists and mixes in Maths' random sums.
- Builders: `q(...)` for text options, `qi(...)` for emoji + label, `qb(...)` for
  "tap the body part" questions. The correct answer is shuffled once at startup.
- Every generated question carries a short `topic` so the dashboard can group
  misses (for example "Adding numbers").
- Maths also creates questions at runtime with a number inside the sentence.
  Those use the helpers in `content_language.dart`, never a lookup table.

### 4.1 Poems and stories

| Age group | Poems | Stories |
| --- | --- | --- |
| Little (3 to 5) | 10 | 10 |
| Middle (6 to 7) | 10 | 10 |
| Big (8 to 9) | 10 | 10 |

- One file per age group in `lib/data/readings/`: `little.dart`, `middle.dart`
  and `big.dart`. Each entry is built with `poem(...)` or `story(...)` from
  `lib/data/reading_model.dart`.
- Every entry has an English and a Gujarati title, line list and moral. Both line
  lists are the same length, because the reader speaks and highlights one line
  at a time.
- Ids look like `little-poem-moon` and are stable, so a finished reading keeps
  its tick across updates.
- `lib/data/readings.dart` gathers all sixty and provides `poemsFor`,
  `storiesFor`, `readingsFor` and `readingById`.

---

## 5. How the app is built

### 5.1 Layers

```text
lib/main.dart
  loads saved progress, builds the theme, applies the text scale
        │
        ├── lib/screens/     home, session, world, season, festival, grown-ups,
        │                    teaching the guide, Play Park, library and reader, maths hub,
        │                    tables, table learning, the grown-up's own questions
        ├── lib/games/       the eleven Play Park games + shared game pieces
        ├── lib/widgets/     chunky cards, scene background, Buddy/Milo, body outline,
        │                    guide picker, maths tools
        │   └── buddy/       the shared full-body rig: body, head, palette, pose, moods
        └── lib/theme/       kid_theme.dart (colours, depth, typography),
                             level_style.dart (one layout per age group)
                │
                └── lib/data/
                      models.dart           Level, Option, Question, Subject, characters, outfits
                      subjects.dart         the fourteen subjects + Challenge
                      questions/*.dart      the question banks (one file per subject)
                      questions/seasonal.dart  seven questions per season
                      seasons.dart          the season, its home activities and quiz
                      hints.dart            a clue built from the answer
                      progress.dart         saved stars, streaks, limits, readings, settings,
                                            the free tier and its unlock helpers
                      billing.dart          the one-time unlock seam: products, outcomes, fake store
                      play_billing.dart     Google Play's billing behind that seam
                      custom_questions.dart the grown-up's own questions: model, checks, storage
                      session_questions.dart the question pool: built-in + at most two of theirs
                      backup.dart           local milo-progress.json save/restore
                      strings.dart          all interface text, English + Gujarati + Hindi
                      content_language.dart question/answer/topic localization + maths helpers
                      questions/translations_gu.dart   generated Gujarati map
                      questions/translations_hi.dart   generated Hindi map
                      tables.dart           times tables, level ranges, quiz questions
                      review.dart           Review with Milo: weak topics + fillers
                      story_quiz.dart       the three questions asked after a story
                      reading_model.dart    Reading, ReadingKind, poem/story builders
                      readings/*.dart       ten poems + ten stories per age group
                      readings.dart         all sixty, filtered by level and kind, weekly story
                      island_stories.dart   one short story episode per island
                      festivals.dart        festival packs and their date windows
                      speech.dart           text-to-speech, script-aware voice choice
                      voice_clips.dart      the grown-up's own recordings + TTS fallback
                      flags.dart            12 painted flags for Flag Match
                      sorting.dart          Sorting Baskets rounds, baskets and items
                      rhymes.dart           Rhyme Time families and round builder
                      sounds.dart           short WAV playback
                      haptics.dart          gentle vibration respecting the setting
                      stickers.dart         stickers, pages, islands
                      worksheet.dart        printable PDF builder
                      pdf_saver.dart        "Save as PDF" through the phone's file picker
                      reminders.dart        local daily notification
```

### 5.2 State

- One `Progress` singleton, a `ChangeNotifier`, backed by
  `shared_preferences`.
- `main.dart` wraps the app in a `ListenableBuilder`, so a language, level,
  text-size or star change rebuilds the tree without a state-management package.
- Screens use `setState` for local UI state (selected answer, animation flags).
- The one-time unlock adds a second, tiny singleton: `Billing.instance`, the
  seam in `lib/data/billing.dart`. Screens ask it to buy or restore and never
  import a store package, so tests drop in `FakeBilling`; the real store is
  `PlayBilling` in `lib/data/play_billing.dart`, created once in `main.dart`.
  A purchase only ever changes saved state through
  `Progress.instance.setOwnsFull(true)`.

### 5.3 A question's journey

```text
English prompt in questions/<subject>.dart
   → LocalizedQuestion.promptText        (content_language.dart)
   → Gujarati text if the language is Gujarati, else English
   → Text on screen
   → Speech.speakContent(text)           (speech.dart)
   → voice chosen from the script of the text
   → correct/wrong → stars or bonus stars → Progress → shared_preferences
```

### 5.4 Look and feel

- 2.5D storybook diorama: soft sky gradients, layered hills, chunky cards with
  painted depth and a warm ink outline.
- Shared pieces, never ad-hoc styling:
  `lib/theme/kid_theme.dart`, `lib/widgets/scene_background.dart`,
  `lib/widgets/chunky.dart`, `lib/widgets/kid_scaffold.dart`.
- Characters: Milo the puppy, Lulu the bunny, Bao the panda, Pip the penguin,
  Rosie the robot, Tiko the turtle, Ollie the owl, Kiki the monkey, Zuri the
  zebra, Fern the deer, Nila the peacock, Coco the camel and Pixel the cat.
  Original characters only.
- Every friend is a whole character, not a floating head. A shared rig in
  `lib/widgets/buddy/` draws the head, body, arms, legs, feet and tail, with
  per-character traits (bunny ears, panda patches, penguin flippers, turtle
  shell, peacock train, camel hump, zebra stripes, cat whiskers and so on).
  `lib/widgets/milo.dart` runs the built-in controllers: breathing with blinks
  and a tail sway, a pop-up entrance from behind the mound, a mouth flap while
  that friend's own voice plays, and a cheer hop. `flutter_tts` exposes no
  phoneme data, so the mouth is an approximation, not a true lip-sync.
- From 72 px up a friend is a full body; the guide picker and the grown-ups
  corner keeps the head portrait because a whole body would be too small to
  read.
- Each character has a fixed TTS pitch and rate, so children can tell who is
  speaking.
- Short sounds only: `assets/sounds/cheer.wav`, `oops.wav`, `pop.wav`.
- Built-in Flutter animations only (no animation packages).

### 5.5 Three looks (added after the supplied design)

The supplied `milo_theme.dart` / `milo_widgets.dart` described three looks. They
are now a real, saved feature instead of a restyle:

| Look | Background | Ink | Accent | Feel |
| --- | --- | --- | --- | --- |
| Meadow Light | `#EEF6E8` | `#1F3B2C` | `#3E9B5A` | the original soft green storybook day |
| Night Garden | `#14213D` | `#F4F1E8` | `#2EC4B6` | dark sky, stars, a moon, deeper press |
| Sunset Pop | `#FFF1E6` | `#3D1F2E` | `#FF5E5B` | warm peach paper, bolder depth, rounder shapes |

- `lib/theme/app_theme.dart` holds one `KidPalette` per look: papers, ink,
  twelve subject colours, the notice/ok/alert panels, locked tiles, `pressDepth`,
  `radius`, and a `SceneTone` for each scene mood. `SceneMood` moved here and is
  re-exported by `scene_background.dart`, so screens import one file.
- `lib/theme/kid_theme.dart` keeps the old vocabulary (`KidColors.ink`,
  `KidColors.card`, `KidColors.lift(...)`, `KidColors.tileGradient(...)`) but the
  values are runtime getters read from `AppThemes.active`. Screens changed almost
  nothing; they just lost `const` on colour-bearing widgets.
- `SceneBackground` is fully palette-driven: cloud alpha, hill rim, bokeh, water
  and a night sky with stars and a moon. `shouldRepaint` compares the tone too.
- Every hard-coded light panel in the app was replaced with a token: `card`,
  `notice`, `panelEdge`, `okSoft`, `okEdge`, `okInk`, `warmInk`, `alertInk`,
  `lockedGradient`, `warmGradient`, `cardGradient`, `track`, `cardBorder`. Only
  translucent black shadows and the character art keep literal colours.
- The choice lives in `shared_preferences` under `app_theme`, is read in
  `Progress.load()`, and is applied by `Progress.setAppTheme()`; the app then
  rebuilds from `main.dart` with `KidTheme.of(Progress.instance.appTheme)`.
- `KidColors.readableOn(base)` compares the WCAG contrast of white and a fixed
  dark ink (`#2F3E46`) and only picks dark when it is clearly better (>1.2×).
  White-on-green stays; bright orange and teal subject tiles get dark text.
- `test/theme_test.dart` includes a contrast guard: 4.5:1 for body text on every
  paper/panel, 3:1 for bold labels, accent text and subject names, in all three
  looks. Screenshots cannot be inspected by the tooling here, so this guard plus
  the widget tests are the visual check.
- No font package: `google_fonts` downloads fonts at runtime (breaks offline, and
  is not an approved package). Bundled Latin-only fonts would leave Gujarati on
  an inconsistent system fallback. The looks differ by colour, scenery, depth and
  shape instead, which also keeps Gujarati rendering identical everywhere.
- `tool/fix_const.dart` is a one-off developer script that removes the `const`
  keyword around each analyzer `invalid_constant` error, which is how the ~75
  now-runtime colour expressions were migrated quickly.

---

## 6. Localization and voice — the deep dive

This was the biggest recent piece of work. The goal:

> If the language is not English, the **questions and answers** must change too,
> and the voice must sound like a local speaker — with the same pattern reusable
> for any other language later. Gujarati and Hindi both use it today.

### 6.1 Two different jobs

| Job | Lives in | Keyed by |
| --- | --- | --- |
| Interface text (buttons, titles, feedback) | `lib/data/strings.dart` | a getter per phrase, English + Gujarati + Hindi written by hand |
| Learning content (prompts, options, topics) | `translations_gu.dart`, `translations_hi.dart` | the English sentence itself |

Interface text is small (about 400 phrases) and worth writing by hand. Content
is large (1,440 questions × options), so rewriting every question in three
languages would have been slow and error-prone.

### 6.2 Why an English-keyed map

- One source of truth: the question files stay readable English.
- A missing translation falls back to English instead of showing a blank.
- Adding another language means adding `translations_hi.dart` (or
  `translations_<code>.dart`) and one line in a switch — no screen changes.
- The map is compiled into the app, so the app stays offline.

### 6.3 The translation pipeline (build time only)

```text
test/content_dump_test.dart            (DUMP_CONTENT=1)
   writes build/content_en.json        every prompt, answer label and topic
        │
tool/translate_content.dart gu|hi      resumable, 6 workers, saves every 25
   calls translate.googleapis.com      writes build/content_<code>.json
        │
tool/build_translations.dart gu|hi
   writes lib/data/questions/translations_gu.dart
   and    lib/data/questions/translations_hi.dart
        │
flutter analyze + flutter test + flutter build
```

- The phone never translates anything. Only the developer machine talks to the
  translation service, once, while new content is being added.
- The job is resumable: stop it, start it again, and finished strings are kept.
  `tool/seed_content.dart gu|hi` refills `build/` from the checked-in maps, so a
  fresh checkout only asks for strings that are genuinely new.
- Interface text in `strings.dart` is filled the same way with
  `tool/hindi_ui.dart`, which adds the Hindi argument to each `t(...)` call.
- 6 strings are intentionally left in English because they are letters or
  fragments: `K2`, `b`, `becose`, `c`, `ch`, `wh`.
- The generated file is Dart code, reviewed like code, and checked by tests.
- `teacher_questions_for_review.xls` in the project folder is the teacher's copy
  of every question, with English, Gujarati and Hindi side by side. It is
  rebuilt with `powershell -File tool/teacher_xls.ps1`: the dump test writes
  `build/teacher_questions.json`, then `tool/teacher_xls.py` writes the
  workbook with `xlwt`. Missing translations are red and marked `MISSING`.
  Emoji are kept, because the teacher checks the same pictures the child sees:
  `teacher_xls.py` patches xlwt's shared-string splitter so a long string is
  never cut between the two halves of a UTF-16 surrogate pair. Without that
  guard the whole picture column and every emoji option came out blank. The
  build then reads the workbook back with `xlrd` (when it is installed) and
  stops if any cell differs from the dump.
  `teacher_questions_for_review_checked.xlsx` keeps the teacher's 2026-11-07
  pass (✓ / ⚠ / ✗ and comments) and
  `teacher_questions_for_review_1_checked.xlsx` the 2026-11-14 pass over the
  Pictures-inclusive workbook; every ✗ in both has since been fixed and the
  workbook rebuilt, so the current file carries the corrected words.

### 6.4 Rules that keep the content sensible

**The English subject stays English in every language.**
Spelling, phonics, rhyming and punctuation questions stop being those questions
if translated. `Question.englishOnly` marks the whole subject, and
`Question.keepEnglish` builds the lists. In Gujarati mode the English session
still shows "What is the opposite of wet?" with English options, while the
buttons around it are Gujarati. Verified on the phone.

**Number-in-the-sentence questions use helpers.**
"What is double 7?" cannot live in a lookup table. `content_language.dart`
writes both versions in one place: `mathsAfter`, `mathsBefore`, `mathsNext`,
`mathsDouble`, `mathsHalf`, `mathsRoundTen`.

**Weak topics stay language-neutral.**
Progress saves the English `topicLabel`; the dashboard translates it for
display. Switching language never rewrites saved data.

**Some words must stay English even inside a translated sentence.**
A letter a child is asked to match ("Tap the letter A"), the two letters that
make one sound (`ch`, `sh`, `th`, `wh`), and the Western music notes
(`Do Re Mi Fa So La Ti`) lose their point if translated. A machine pass once
turned "Do" into the Gujarati verb "કરો" and the Hindi "करना", and "ch" into a
surname, so a child was asked to pick a music note and shown "KARO".
`lib/data/questions/keep_english.dart` lists those tokens and `contentTextFor`
leaves them in Latin script in every language while the rest of the sentence is
translated. Music prompts were reworded to the plain word for a note (સૂર / सुर)
so the surrounding sentence still reads naturally, and ordinary short words such
as "Hen", "Even" and "Maps" are translated normally.
`test/keep_english_test.dart` guards the table.

**Guide wording follows the friend the child picked.**
`Strings.guide` reads `Progress.instance.homeBuddy`, and every sentence that
means "the guide" uses it — the review card and its spoken intro, the time-up
banner, the reminder and its permission line, the voice and storyteller lines, and
the about text and worksheet footer. Feature names keep their own name whoever is
picked (Milo's World, Milo's Market), teaching follows the guide, and the outfit cards still say
Milo because they draw him. `test/guide_strings_test.dart` checks all thirteen
friends in all three languages.

### 6.5 The voice follows the words

`lib/data/speech.dart` picks a voice from the script of the text being spoken:

| Text contains | Voice |
| --- | --- |
| Gujarati (`\u0A80–\u0AFF`) | `gu-IN` |
| Devanagari (`\u0900–\u097F`) | `hi-IN` |
| Latin letters | `en-US` |
| Only numbers / emoji | the chosen interface language |

- This means a Gujarati question is read in Gujarati even if the interface is
  English, and an untranslated English fallback is never read with a Gujarati
  voice.
- If the phone lacks the voice, the app falls back to English and remembers the
  missing voice, so it does not ask the platform again for every question.
- The Settings tab shows `voiceMissingNote` with Android install steps when the
  chosen language has no voice.

### 6.6 Verified on the device

Logcat from the Realme phone, Gujarati mode:

```text
I GoogleTTSServiceImpl: currentLocale = gu-IN
I GoogleTTSServiceImpl: For default lang gu-in is name gu-IN-language (gu-in-x-guc-server)
I GoogleTTSServiceImpl: Synthesis request for locale guj-IND and name gu-IN-language
I AudioTrack: stop(...) called with 49680 frames delivered
```

So the phone has the Gujarati pack, the app requests it, and audio really plays.
On screen: `કયà«ં પà«રાણી નથી?` with `બિલાડી / કૂતરો / ખà«રશી / ગાય`.

---

## 7. Saved data

Stored with `shared_preferences`, all on the device:

- subject stars, bonus stars, best streak
- level, language, chosen guide, Milo's outfit
- play time per day, daily limit, extra minutes granted today
- weak topics (English key + miss count)
- things taught to Milo, games played
- the ids of finished poems and stories (`read_items`), so their ticks come back
- the ids of finished seasonal home activities (`season_activities`)
- per-day stars, answers and finished sessions (`day_stars_<date>`,
  `day_answered_<date>`, `day_sessions_<date>`) for the weekly report, next to
  `usage_<date>` for play time
- the daily goal (`daily_goal`, 1 to 5, default 3)
- the tables finished and their best score (`table_done_<n>`, `table_best_<n>`)
- sound, haptics, spoken questions, slower voice, calm animations, calm mode
  (`calm_mode`), text size, roomier letters (`high_legibility`)
- the chosen look (`app_theme`: meadow, night or sunset)
- the grown-up's voice clips (`voice_clip_<id>` = `<language>|<file name>`, with
  the audio file in the app documents folder)
- the storyteller voice picked per language (`tts_voice_<locale>`; the value
  `__phone__` means "use the phone's own voice")
- the grown-up's own questions as one JSON string (`custom_questions`)
- the one-time unlock mirrored offline (`owns_full`; Google Play holds the real
  purchase), packs bought one at a time (`owned_packs`), and the local-only
  `unlock_offers_seen`, `unlock_taps` and `purchases_ok` counters
- reminder on/off, hour, minute
- whether the guide has been chosen

There is no account and no server copy. Clearing app data resets everything.
A grown-up can also write all of the above to `milo-progress.json` in the app's
documents folder (Grown-ups → Settings → Backup) and restore it later. The file
never leaves the phone unless a grown-up copies it over USB.

---

## 8. Testing and quality

| File | What it protects |
| --- | --- |
| `content_test.dart` | enough questions per subject and level, answers point at real options, body targets exist, a guide per subject (Pictures shares Tiko), fourteen subjects present |
| `progress_test.dart` | daily limit, saved stats, weak topics, bonus stars, streaks, outfits, settings, clearing, weekly report |
| `backup_test.dart` | backup payload, save/restore round trip, stale values replaced, missing/foreign/empty/bad files refused, foreign keys untouched |
| `hints_test.dart` | a clue after the first miss, never before, and it never gives the answer |
| `maths_tools_test.dart` | the counting strip and number line open from maths, fit a small phone, and never solve the question |
| `seasons_test.dart` | five seasons with six activities each, seven questions per season, stable activity ids, bonus-only quiz |
| `island_stories_test.dart` | one episode per island, ids never clash with the library, both languages with matching line counts, island stories excluded from the library count, and the island book button as its own spoken stop that opens the reader |
| `festivals_test.dart` | festival packs are complete and unique, every pack has dates for 2026–2028, the three-day window (Diwali found on its day), story ids outside the library, and a saved activity tick |
| `features_test.dart` | Gujarati and Hindi strings, stickers and islands, saved settings, PDF worksheets, world layout, teaching the guide, fruit game, outfits, reward stats, TalkBack labels |
| `games_test.dart` | Play Park locks and all eleven games: gentle retries, no red X, three-bonus-star cap, one recorded play |
| `flag_match_test.dart` | the painted flags: right country earns a star, two misses show only the first letter, a finished play gives bonus stars and records one play, the game sits behind 65 stars |
| `sorting_test.dart` | three rounds per level with both baskets used, a full play earning one bonus star and one recorded play, the two-miss basket hint, the 75-star lock |
| `rhyme_test.dart` | three rounds per level with one rhyming answer, a correct tap earning a star, the gentle two-miss reveal, English words staying English in Gujarati, the 85-star lock |
| `voice_clips_test.dart` | how a recording is saved and read back, malformed values ignored, file names, backup owns the keys, a wrong-language take falls back to the phone, every recordable line has a name and words |
| `custom_questions_test.dart` | the saved shape of a grown-up's question, broken entries skipped, gentle validation messages, add/update/remove order, subject and level filtering, the `custom_questions` key in a backup, the 100-question cap, at most two per session with seven still asked, the list screen saving a first question, and the form's "Add an answer" button adding an answer rather than a question |
| `pictures_test.dart` | the Pictures subject: 40 picture-only questions per level, a picture and a word on every answer card, no repeated picture in one question, a pattern answer that belongs in its pattern, a hint that points at the pictures instead of a letter, no paper worksheet, and the lesson screen drawing the picture but hiding the word while keeping it for TalkBack |
| `session_length_test.dart` | every subject and level still asks seven questions, including Pictures, whose questions share only a handful of prompts; the Challenge asks seven different questions by `questionKey`, because two subjects may legitimately share a prompt ("What comes next?" is in Reasoning and Pictures) |
| `keep_english_test.dart` | the words that must stay in Latin script in every language: a letter, the two letters that make one sound, and the music notes; ordinary short words such as "Hen" are still translated |
| `guide_strings_test.dart` | all thirteen friends name themselves in every guide sentence in all three languages, no guide sentence falls back to Milo, and feature names such as Milo's World do not move |
| `billing_test.dart` | the free tier (three subjects, two games, three islands, one look, Little only), grandfathering an existing install, an explicit saved `false` never overwritten, the unlock surviving a restart offline, the local-only counters, the seam's outcomes including `sync()`, the unlock keys travelling in a backup, the free Play Park, locked tiles showing a padlock and asking for a grown-up, and the unlock card buying, restoring, explaining a missing store, a cancelled sheet, a pending purchase and a restore that finds nothing |
| `lesson_layout_test.dart` | a lesson is one screen: three pictures, a picture pattern, four pictures and four words keep every answer card inside the screen at 320×568, 360×640 and 360×804 dp, at text 1.0 and 1.3, and every picture keeps clear of its card's edges and sits in the middle of it |
| `print_voice_test.dart` | the `milo/pdf` save channel (saved, cancelled, failed, other platform), the subject-named print button and "Will print" line in all three languages, times tables only under Maths, offline-only voice filtering with the clearest first, and every friend's pitch, speed and voice slot staying gentle |
| `library_test.dart` | sixty readings with ten poems and ten stories per age group, unique ids, both languages with matching line counts, real Gujarati script, short poem lines, kind/level filters, list switching, read tick and count, reader highlight/stop, line tap, language toggle, Previous/Next, home tile, small-phone and tablet layouts |
| `localization_test.dart` | every fixed prompt/answer outside English has a Gujarati entry, no blank or untranslated entries, English subject rule, maths helpers in both languages |
| `hindi_test.dart` | every fixed prompt/answer has a Hindi entry with Devanagari, no blank or English left, maths and table helpers in Hindi, interface words in Hindi, readings fall back to English, Hindi code/voice/label, Settings chip |
| `tables_test.dart` | level table ranges, every table ×1–×10, four unique numeric options, mixed quiz never repeats a pair, table stars save under maths, learned tick and best score, Hindi topic name |
| `learning_extras_test.dart` | daily goal and week dots, Review with Milo (weak topics first, bonus only), calm mode effective getters, table completion, worksheet for tables |
| `story_quiz_test.dart` | three questions per story only, none for poems, bonus stars only, asked after reading, English subject rule, translated through the pipeline |
| `challenge_test.dart` | mixed Challenge questions, bonus-only scoring, 60-star lock, two new islands, sticker pages 2 and 3 |
| `flows_test.dart` | parent gate, time-up banner, weekly report card, local backup buttons |
| `theme_test.dart` | the three looks: default, saved choice, unknown-id fallback, listener notification, palette completeness, Material theme, names in both languages, Settings picker, home in all three, contrast guard (4.5:1 body, 3:1 bold labels and subject names), roomier letters (saved, spacing, Settings switch), level corner radius |
| `buddy_test.dart` | all thirteen friends at five sizes, full-body/portrait switch and forced styles, entrance completes, only the speaking friend moves its mouth, calm mode stays still but keeps a small mouth, cheer hop, every mood and outfit, large text does not change the art box |
| `colour_test.dart` | the checked-in `docs/colour_check.md` table matches the real palettes, every pair of subject tiles stays ≥6 ΔE apart for protan/deutan/tritan eyes, every tile name keeps 3:1 |
| `layout_test.dart` | home, session, world, grown-ups, teaching the guide, fruit game, Play Park, all eleven games and Challenge summary on a phone, a small phone and a tablet with large text; the three level cards centring their words and emoji at 360, 411 and 1024 dp; the grown-up's own questions list and form on a small phone and a tablet with large text; the Maths hub, times-table grid and a table lesson on a small phone with large text; plus each level's lesson: Little's three cards and no question number, Middle's four cards, Big's topic and working line after two misses |
| `content_dump_test.dart` | **developer tool**, skipped unless `DUMP_CONTENT=1`; writes `build/content_en.json` for the translator |
| `icon_gen_test.dart` | **developer tool**, skipped unless `ICON_GEN=1`; paints `mipmap-*/ic_launcher.png`, `mipmap-*/ic_launcher_foreground.png` and `drawable-nodpi/launch_icon.png` from the buddy painter |
| `teacher_review_dump_test.dart` | **developer tool**, skipped unless `TEACHER_CSV=1`; writes `docs/teacher_review_new_subjects.csv` |
| `teacher_xls_dump_test.dart` | **developer tool**, skipped unless `TEACHER_XLS=1`; writes `build/teacher_questions.json`, which `tool/teacher_xls.py` turns into `teacher_questions_for_review.xls` |

At this hand-off: **428 passed, 3 skipped** (the developer tools above; the icon
painter returns early without the variable rather than being marked skipped).

Quality gates used before every hand-off:

```powershell
dart format lib test tool
flutter analyze
flutter test --concurrency=1
flutter build apk --debug
```

Note: `flutter build apk --debug` exits with code 1 on this machine only because
the `flutter_tts` Kotlin Gradle plugin warning is printed to stderr. The APK is
valid and installs.

---

## 9. Build, install, run

```powershell
flutter pub get
flutter run                      # phone connected over USB
flutter build apk --debug
flutter build appbundle          # release; needs android/key.properties
```

A release build signs with the upload key from `android/key.properties` and
stops with a clear message when that file is missing, rather than falling back
to the debug key. `docs/RELEASE.md` has the Android Studio recipe, the version
rules and the Play Console checklist.

Device helpers used during testing (adb is not on PATH):

```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb devices -l
& $adb install -r build\app\outputs\flutter-apk\app-debug.apk
& $adb shell am start -n com.dhruvapps.kidslearning/.MainActivity
& $adb logcat -d | Select-String "GoogleTTSServiceImpl|currentLocale"
```

### Icon, splash and privacy

The launcher icon, the adaptive-icon foreground and the splash picture are drawn
from the app's own buddy painter by `test/icon_gen_test.dart`, run with
`ICON_GEN=1`; changing Milo's head art or the meadow palette means re-running it.
The splash uses the meadow sky colour in `values/colors.xml` and a
`values-v31/styles.xml` for Android 12 and newer.
`docs/privacy_policy.md` is the parent-facing policy and the source for the Play
data-safety answers. The support address in it is still a placeholder.

### Checked on the phone

The lesson was audited on the device (360×804 dp, text at 1.15×, calm mode on)
through the accessibility tree (`adb shell uiautomator dump`), which reports the
exact bounds of every card. A screenshot cannot show whether a card is clipped;
the bounds can.

- The home header reads "Rosie's Learning Club" and the review card "Review with
  Rosie" while Rosie is the chosen guide, so the guide wording follows the
  child's friend on the phone and not only in the tests.
- A full seven-question Pictures session at Big level stepped through
  "Question 1 of 7" to "Question 7 of 7", so a session really is seven questions
  again.
- Every answer card in that session sat inside 16..344 dp across and 337..578 dp
  down, with the feedback line, the hint button and the next button below them.
- A four-answer Geography question and the four-answer Reasoning questions laid
  their cards out as two rows of two (34.7..174.7 and 185.3..325.3 dp), both rows
  fully visible, instead of three plus a stranded fourth.
- Little (three larger cards, 311..585 dp down) and Middle (three cards,
  356..602 dp down) were walked the same way. Little shows no question counter by
  design; it counts in lights.
- The pictures really paint, which a widget test cannot prove. Counting plainly
  coloured pixels inside a card's inner area found 7,052 blue in the Big
  "Blue circle" card and 7,941 red in the "Square" card, where the card's own
  gradient is warm; 3,372 purple in the "Grapes" card at Little; 8,322 blue in
  the Middle "Blue circle" card; and 6,756 red plus 9,553 blue in the pattern
  line above the cards on a "What comes next?" question.
- The picture really is in the middle of its card. Measuring the painted pixels
  inside each card (skipping the card's own border and rounded corners) found a
  12.7 dp gap on the left and 12.3 dp on the right at Little, where the same card
  measured 22.3 dp and 4.0 dp before the fix, and 18.0 dp and 18.3 dp at Big;
  above and below it was 29.3 dp and 30.0 dp. Eighteen pictures were measured
  across the three levels, including a Reasoning "What comes next?" pattern, and
  every one was within 0.7 dp of the middle across and 0.8 dp down.

Content workflow when new questions are added:

```powershell
$env:DUMP_CONTENT='1'; flutter test test/content_dump_test.dart
Remove-Item Env:\DUMP_CONTENT
dart run tool/translate_gu.dart
dart run tool/build_translations.dart
flutter analyze
flutter test
```

Android manifest:

- Release manifest has **no INTERNET permission**. Only the debug manifest adds
  it, because Flutter needs it for hot reload.
- Permissions: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `RECORD_AUDIO`
  (only for the grown-up's own voice clips).
- `<queries>` includes `TTS_SERVICE` so Android 11+ can find the voice engine.

---

## 10. Milestones

### Wave 1 — first playable app
Home screen, subject tiles, stars, two levels, teaching the guide, Catch the Fruit,
English/Gujarati interface, TTS with a voice per character, saved progress.

### Wave 2 — the expansion
- Three levels (Little / Middle / Big) with 40 questions each.
- Eight subjects, each with its own guide and question file.
- Grown-ups area rebuilt with Progress and Settings tabs.
- Play Park with eight games and star locks.
- Challenge round at 60 stars.
- Space Station and Treasure Isle; sticker book page 2.
- Calm animations, text size, daily limit, reminder, worksheets.

### Wave 3 — real Gujarati
- Content localization map (4,568 entries then, 4,881 today) generated at
  build time.
- English-keyed design, fallback to English, reusable for Hindi.
- English subject marked to stay English.
- Maths prompt helpers for numbers in sentences.
- Script-aware TTS (`gu-IN` / `hi-IN` / `en-US`) with missing-voice cache.
- Settings note for installing a missing voice.
- New `localization_test.dart`; docs updated; on-device Gujarati check passed.

### Wave 4 — three looks
- `AppTheme` enum saved on the device; Meadow Light stays the default.
- `lib/theme/app_theme.dart` with three `KidPalette`s and a `SceneTone` per mood.
- `KidColors` turned into palette-backed getters; every light panel replaced by
  a token; night stars and a moon in `SceneBackground`.
- Settings theme picker with live previews; the look is spoken when chosen.
- `test/theme_test.dart` with a contrast guard; analyzer clean, 114 tests pass.

### Wave 5 — poems and stories
- A library of 60 readings: ten poems and ten stories for each age group,
  written by hand in English and Gujarati.
- `Reading` model with stable ids and matching line lists.
- A reader that speaks one line at a time, highlights it, and can start from any
  tapped line; language toggle, Previous/Next, moral card.
- Finished readings earn a tick and are saved (`read_items`); the count appears
  in the library, on the home tile and in the grown-ups Progress tab.
- A ninth home tile, daily-limit blocking and play-time counting.
- `Speech.speakLines` with start/completion/cancel handling and a per-line
  timeout; `test/library_test.dart` with content and layout tests.

### Wave 6 — the second expansion
- Level styles, roomier letters and a colour-blindness check (step 1).
- Hints after a first miss and tap-only maths tools (steps 2–3).
- Four new subjects — Environment, Culture, History and Computers — with four
  new guides, 480 questions, four islands and translation coverage (step 4).
- Five seasons with six screen-free home activities each and a bonus-only
  seasonal quiz (step 5).
- A seven-day weekly report for grown-ups (step 6).
- A weekly story card at the top of the library (step 7).
- Written specs for local voice packs and local child profiles (step 8).
- Local backup and restore through `milo-progress.json` (step 9).
- 185 automated tests passing at the end of this wave (2 skipped developer
  tools), analyzer clean, debug APK built.

### Wave 7 — tables, practice and Hindi
- Times tables under Maths: a hub, a learning card, a 7-question quiz per table
  and a mixed quiz, with learned ticks, best scores and a printable worksheet.
- A daily goal (1 to 5 sessions, default 3) with a home card and seven-day dots.
- Review with Milo: the weakest topics plus fillers, bonus stars only.
- Three comprehension questions after each story, asked after reading and
  giving bonus stars only.
- Calm mode: slower voice, still background, no sounds, buzzes or celebration
  dance, with every learning rule unchanged.
- Hindi as a third language: interface, questions, answers, topics, maths and
  table helpers, plus a Settings chip; readings fall back to English until a
  teacher writes Hindi lines.
- New tests (`tables_test.dart`, `learning_extras_test.dart`,
  `story_quiz_test.dart`, `hindi_test.dart`), accessibility record and docs.
- 241 automated tests passing (2 skipped developer tools), analyzer clean,
  debug APK built.

### Wave 8 — worksheets, money and world stories
- Trilingual printable worksheets: Gujarati and Hindi sheets use four small Noto
  faces bundled in `assets/fonts/`; English keeps the PDF's built-in font, and
  the paper-friendly filter checks the translated words.
- Milo's Market: a tap-only money game with level-appropriate coins, exact
  payment, take-back, a gentle refusal for overpaying and a hint after two
  misses.
- Know your country: a thirteenth subject with 60 questions (20 per level).
- Progress-driven printable certificates and cosmetic badges translated in all
  three languages.
- One short story episode per island, and ten festival packs shown around their
  date.
- `content_quality_test.dart`, `worksheet_language_test.dart`, `market_test.dart`,
  `certificate_test.dart`, `island_stories_test.dart` and `festivals_test.dart`.
- 292 automated tests passing (3 skipped developer tools), analyzer clean,
  debug APK built.

### Wave 9 — parent voice, star cap and Flag Match
- The grown-up can record four short lines in their own voice (greeting, right
  answer, try again, well done) in Grown-ups → Settings → Your voice. A take is
  used only in the language it was recorded in and while its file exists,
  otherwise the phone's voice says the same words. The `record` package and the
  `RECORD_AUDIO` permission are used only for this.
- Stars that open things are capped: each subject adds at most 30 unlock stars
  and bonus stars at most 40, while the real totals stay on the tiles and in
  Grown-ups. The ceiling (14 × 30 + 40 = 460) keeps every island reachable.
- Flag Match: a ninth Play Park game at 65 stars, with 12 painted flags, five
  flags per play, one bonus star per solved flag up to 3 and a first-letter hint
  after two misses.
- `flag_match_test.dart` and `voice_clips_test.dart`; cap-aware updates to the
  Challenge and game tests.
- 304 automated tests passing (3 skipped developer tools), analyzer clean,
  debug APK built.

### Wave 10 — practice sheet, two games and deeper rewards
- **Print practice sheet** in Grown-ups → Progress: a ten-question sheet built
  from the child's weakest topics (`reviewQuestions(level)`) with
  `WorksheetBuilder.buildPractice`, keeping the weak-first order, skipping
  picture/emoji questions and printing in the app's language. An empty weak-topic
  list shows a friendly message instead of a blank sheet.
- **Sorting Baskets**: a tenth Play Park game at 75 stars. Three rounds of three
  things, one thing at a time and two baskets; one bonus star per finished round
  up to 3, a gentle wrong-basket line and a green basket hint after two misses.
- **Rhyme Time**: an eleventh Play Park game at 85 stars. Three rounds over
  `QuizGameScreen`, one bonus star per right answer up to 3, a repeatable prompt,
  and English answer words kept English (`QuizRound.englishOnly`) so the rhyme
  still works in Gujarati and Hindi.
- **Three more outfits**: glasses (80 stars), bow tie (110) and party hat (150),
  all painted in the existing buddy head rig.
- **Sticker book page 3**: ten more stickers (36 total). Page 2 holds ten and
  opens at 16 stickers; page 3 holds the last ten and opens at 26.
- `sorting_test.dart` and `rhyme_test.dart`; the Challenge sticker test now
  checks pages 2 and 3.
- 325 automated tests passing (3 skipped developer tools), analyzer clean,
  debug APK built.

### Wave 11 — sheets that follow the subject, save-as-PDF, own questions, calmer voices
- **The worksheet card follows the subject picker.** It used to print the maths
  tables whatever subject was chosen; now the main button is named after the
  subject ("Print English worksheet"), a quiet line says "Will print: English ·
  Middle level", and the times-tables block only appears while Maths is picked,
  labelled "Times tables (Maths only)" with the tables for that level.
- **Save as PDF beside Print.** Every sheet on the card — subject worksheet,
  times tables, certificate and the practice sheet — now offers Print and Save
  as PDF. Saving opens the phone's own file picker through a new `milo/pdf`
  `MethodChannel` in `MainActivity.kt` (`ACTION_CREATE_DOCUMENT`), so the
  grown-up picks the folder and file name; no permission and no new package. The
  Dart side is `lib/data/pdf_saver.dart`, and a cancel is a quiet message rather
  than an error.
- **Your own questions** (Grown-ups → Settings): a list with add, edit and
  delete, one subject and level per question, 2 to 4 answers, a marked right
  answer and an optional hint. The button inside the form adds an **answer**
  ("Add an answer"), so it is never mistaken for a second question. Gentle
  validation names the problem without losing what was typed. A session mixes in
  at most two of them and still asks seven; they are always read in English
  (`englishOnly`), join subject worksheets and Teach the guide, and stay out of the
  Challenge, Review and weak-topic statistics. Saved as `custom_questions` and
  carried by a backup.
- **Calmer voices.** Each friend's pitch is narrowed to about 0.9–1.15 and speed
  to 0.34–0.46, and each friend has a `voiceSlot` so the phone's several offline
  voices are shared out between them instead of one voice being shifted far from
  its natural pitch. A new **Storyteller voice** card in Settings lists only
  voices that work offline, best first, saves the choice per language
  (`tts_voice_<locale>`) and reads a sample on tap. A phone with one voice keeps
  exactly the old behaviour.
- `custom_questions_test.dart` and `print_voice_test.dart`, plus large-text
  layout checks for the new questions screen.
- 357 automated tests passing (3 skipped developer tools), analyzer clean,
  debug APK built.

### Wave 12 — picture play and picture-pattern Reasoning
- **Pictures**, a fourteenth subject for children who cannot read yet. Its answer
  cards show a picture only, never a word, so a pre-reader can answer by looking
  and listening. The word is kept in the app for TalkBack, the answer index,
  hints and the grown-ups dashboard. 40 questions per level (matching, sorting,
  comparing, simple patterns). Data in `lib/data/questions/pictures.dart`, built
  with the new `qip()` helper and flagged by `Question.picturesOnly`.
- **Picture-pattern Reasoning.** 22 Reasoning questions were replaced one-for-one
  (6 Little, 8 Middle, 8 Big) with series, repeating-pattern and odd-one-out
  questions drawn from pictures, so the subject still has exactly 40 per level
  and now has picture patterns beside its word questions.
- **Picture-only answers never print.** `Subject.paperWorksheets` (false for
  Pictures) and the `worksheetSubjects` list keep the subject out of the
  grown-ups worksheet picker, and `WorksheetBuilder.isPaperFriendly` rejects a
  picture-only question. `test/pictures_test.dart` and updates to the content,
  worksheet and dump tests.
- The star-cap ceiling moves to 14 × 30 + 40 = 460 (still well past the last
  island at 130).
- Checked on a real phone (device 946b3013): the home grid shows a fourteenth
  "Pictures" tile; a Little Pictures session ran and completed (the tile moved to
  7 stars and the daily goal counted it); the answer cards are reachable by their
  TalkBack word labels; a wrong tap said "Hmm, try again!" and offered "Hear a
  little hint"; Pictures appears in the grown-ups per-subject stats; and the
  worksheet subject dropdown lists thirteen subjects with Pictures absent.
- 365 automated tests passing (3 skipped developer tools), analyzer clean,
  debug APK built and installed.

### Wave 13 — four device bug fixes
- **Session length.** A session reported "Question 1 of 4" on Pictures because
  `questionPool` de-duplicated by prompt alone and 40 picture questions share a
  few prompts. It now de-duplicates with `questionKey` (prompt, every answer, the
  visual line, the body target), so lookalike questions stay distinct while a
  grown-up's own question still suppresses a built-in it repeats.
  `test/session_length_test.dart`.
- **Words that must stay English.** A letter a child is asked to match, the
  two-letter sounds `ch`/`sh`/`th`/`wh`, and the music notes `Do Re Mi Fa So La Ti`
  were being translated: "Do" became the Gujarati verb "કરો", so a child was shown
  "KARO". `lib/data/questions/keep_english.dart` lists them and `contentTextFor`
  leaves them in Latin script in every language; music prompts were reworded to
  સૂર / सुर so the sentence around them still translates.
  `test/keep_english_test.dart`.
- **Guide wording.** The header said "Rosie's Learning Club" while cards still
  said "Review with Milo". `Strings.guide` now reads the chosen friend, and every
  sentence that means the guide uses it. Feature names stay fixed (Milo's World,
  Milo's Market), teaching follows the guide, and the outfit cards still say Milo because they draw
  him. The reminder's notification channel keeps its id but its phone-visible
  label became the neutral "Learning reminders". `test/guide_strings_test.dart`.
- **One-screen lesson.** Four Big answer cards wrapped onto two rows and the last
  row hid under the feedback bar, leaving the blank gap reported on Pictures and
  Reasoning. `LevelStyle.fitted(height:, textScale:)` tightens the same per-level
  style, `_options` uses a computed grid (three in a row, four as two rows of
  two, one row on a tablet), and the feedback star no longer reserves 44 dp while
  a question is open. `test/lesson_layout_test.dart` checks three phone sizes at
  text 1.0 and 1.3.
- 427 automated tests passing (3 skipped developer tools), analyzer clean.

### Wave 14 - free tier and the one-time unlock
- **No ads, no subscription.** The app is free to start and one purchase opens
  the rest for ever. The free tier is written down once in `Progress`:
  `freeSubjectIds` (Maths, General Knowledge, Pictures), `freeGameIds` (Catch the
  fruit, Memory Pairs), `freeThemeIds` (Meadow Light), `freeIslandCount` (3) and
  the Little level. Screens ask `isSubjectUnlocked`, `isGameUnlocked`,
  `isThemeUnlocked`, `isIslandUnlocked`, `isLibraryUnlocked` and `hasAllLevels`.
- **A locked thing never shows a price.** Home tiles, level cards, Play Park
  cards, islands and looks show a padlock and the child-friendly
  `S.askAGrownUp` line, and a tap opens that gentle message instead of the
  screen. Printables, Challenge, Review with Milo and Teach the guide stay open
  on purpose, so nothing already learned is taken away.
- **The unlock card** sits in Grown-ups > Settings behind the maths gate. It
  shows the body, the free-tier note, the store's own localised price when it can
  be fetched, "Unlock everything", "Restore purchase" and the restore hint; once
  bought it says "Everything is already open on this device."
- **Billing seam.** `lib/data/billing.dart` holds the product ids, the outcomes
  (bought, restored, alreadyOpen, pending, nothingToRestore, unavailable,
  cancelled) and `Billing.instance`. `lib/data/play_billing.dart` implements it
  on `in_app_purchase`, created in `main.dart` on Android only; it owns the
  purchase stream, acknowledges a purchase once saved, never acknowledges a
  pending one, treats a slow sheet as pending and a quiet restore as
  nothingToRestore. `unawaited(billing.sync())` checks the account at start-up in
  the background, so a phone with no Play Store still opens at once.
- **Grandfathering.** `_grandfatherUnlock()` sets `owns_full` when the key is
  absent and the phone has played before, so an existing install opens fully
  unlocked after the update; an explicit saved `false` is never overwritten.
- **Saved keys:** `owns_full`, `owned_packs`, and the local-only
  `unlock_offers_seen`, `unlock_taps` and `purchases_ok`, all in `Progress.ownsKey`
  so backup and restore keep working.
- **Manifest:** `com.android.vending.BILLING` is the only added permission. There
  is no AD_ID and no INTERNET permission in the release manifest.
- **TalkBack:** `ChunkyButton` now sets `container: true` on its semantics, so
  the unlock button is its own TalkBack stop instead of the whole card being read
  as one button.
- 427 automated tests passing (3 skipped developer tools), analyzer clean, debug
  APK built and checked on the phone in both the free and unlocked states.

### Wave 15 - the level tabs centred

- **Report:** the three age tabs on the home screen looked misaligned.
- **Cause, measured:** each level card is wider than its words, and the `Stack`
  inside `_LevelCard` kept its default `Alignment.topStart`. The card gives the
  `Stack` a tight width, so the `Column` (`mainAxisSize: min`) was laid out
  against the left edge: on the phone the ages line had 18 px of room on its
  left and 84 px on its right, and every line sat about 31 px (10 dp) left of
  the card's middle. The cards themselves were already equal (304x291 px, 16 dp
  margins, 12 dp gaps), so the row was never the problem.
- **Fix:** `Stack(alignment: Alignment.center)` in `_LevelCard`. The lock icon
  stays `Positioned(top: 0, right: 0)` and is far from the centred content.
- **Checked on the phone** (360x804 dp): the gaps around the ages line went from
  18/84 px to 49/53 px, and the emoji from 81/143 px to 112/112 px. The three
  cards keep identical line heights (name 613-648 px, ages 678-709 px), so the
  tabs line up with each other as well as inside themselves.
- `test/layout_test.dart` now checks the centring at 360, 411 and 1024 dp, for
  the stacked phone layout and the side-by-side tablet layout.
- 427 automated tests passing (3 skipped developer tools), analyzer clean.

---

## 11. What is done vs what is still open

### Done and verified
- Full offline app for Android, installs and runs.
- 1,620 fixed questions + random maths + 35 seasonal, three levels, thirteen
  base subjects, plus Know your country (Pictures is the fourteenth, picture
  only).
- Eleven games, Challenge, fourteen islands, 36 stickers, seven outfits.
- Grown-ups area behind a gate with progress, weak topics, a weekly report and
  settings.
- Hints after a first miss, tap-only maths tools and level-specific lesson
  layouts that fit one screen, so every answer card stays visible on a short
  phone or with large text.
- Pictures, a picture-only subject for pre-readers, and picture-pattern Reasoning.
- Wording that follows the guide the child picked, and words such as a letter
  name or a music note that stay in English in every language.
- Worksheets, daily reminder, local-only saved data and local backup/restore.
- Worksheets follow the chosen subject and offer Print or Save as PDF through the
  phone's own file picker.
- A grown-up can write their own questions, and can pick the storyteller voice
  from the phone's offline voices. Checked on a real phone: a saved English/Little
  question was asked as question 6 of a 7-question session, and a
  "Save as PDF" round trip wrote a 2-page PDF to Downloads through the phone's
  own file picker.
- Times tables under Maths, a daily goal with seven-day dots, Review with Milo
  and three story questions per story.
- Calm mode for quieter sound and motion.
- Hindi interface, questions and voice with English readings fallback.
- Sixty poems and stories for the three age groups, in English and Gujarati,
  with a line-by-line reader and saved read ticks.
- A weekly story card that rotates through the ten stories for the age group.
- Five seasons with home activities and a bonus-only quiz.
- One short story episode per island, and ten festival packs with a story and
  home ideas shown around the festival date.
- Gujarati interface and Gujarati questions, answers and topics.
- Gujarati speech confirmed on a real phone (voice pack present).
- English subject correctly stays English in Gujarati mode.
- Three looks (Meadow Light, Night Garden, Sunset Pop) with a saved choice, a
  Settings picker and a contrast guard.
- The grown-up's own voice for greetings and praise, with a language-checked
  fallback to the phone's voice.
- Stars that open things capped per subject and for bonus stars, so one easy
  subject cannot carry the map.
- Free tier plus a one-time unlock, with no ads and no subscription: three
  subjects, two games, three islands, the Little level and Meadow Light stay
  free, and one purchase opens the rest. The unlock card lives behind the maths
  gate, restores on a new phone, and grandfathers an existing install. Checked on
  the phone in both the free and unlocked states.
- Written specs for optional voice packs and local child profiles.
- 427 automated tests passing (3 skipped developer tools), analyzer clean, debug
  APK built.

### Open — content and language
1. **Teacher review** of the machine-made translations (Gujarati and Hindi).
   This is the main quality gap before release.
   `teacher_questions_for_review.xls` lists every question in English,
   Gujarati and Hindi for a teacher to tick, and marks the 43 rows that still
   fall back to English.
2. Hindi poems and stories fall back to English until a teacher writes Hindi
   lines by hand.
3. Regional vocabulary choices (school Gujarati vs home Gujarati) not decided.
4. A few old saved weak-topic entries from earlier builds still display in
   English because the prompt changed; new data is fine.

### Open — product
5. Multi-child profiles are designed (`docs/profiles_spec.md`) but not built;
   siblings still share one progress file.
6. Full recorded voice packs for every prompt are designed
   (`docs/voice_recordings_spec.md`) but not built; only the grown-up's four
   short lines can be recorded today, and everything else uses the phone's TTS.
7. The remaining games from the plan are not built (the Play Park has eleven).
8. No recorded audio stories; all reading uses the phone's TTS.
9. Tablet and landscape layouts work but are not specially designed.
10. A grown-up's own questions are English only, are not translated, and are
    left out of the Challenge, Review and weak-topic statistics. A second
    language for them is a possible later step.
11. On a phone with many installed voices the Storyteller voice card is a long
    list (about forty rows on the test phone), so "Your own questions" and the
    cards below it sit far down the Settings page. Folding the list behind a
    "Show all voices" row would shorten it; nothing is broken today.

### Open — release and operations
12. The package id is `com.dhruvapps.kidslearning` and the launcher icon and
    splash are drawn from the buddy painter; the support address in the privacy
    policy is still a placeholder.
13. Release signing is wired to `android/key.properties` (see `docs/RELEASE.md`);
    the upload keystore itself still has to be made in Android Studio, and no App
    Bundle has been uploaded yet.
14. No git repository; all work lives in this folder only.
15. No CI; tests are run by hand.
16. The privacy policy and the Play data-safety answers are written in
    `docs/privacy_policy.md`; they still need a real support address, a public
    URL and the Families declaration submitted in Play Console.
17. Release APK size and low-end performance not measured.
18. Play Console is not set up: the `unlock_all` and `seasonal_pack` products,
    their prices and licence testers still need creating there, so a live
    purchase and a live restore have not been tested on a real account. The free
    tier, the locked screens, the unlock card and the store-missing path were all
    checked on the phone.
19. The seasonal pack (`seasonal_pack`) has its product id in the seam but no
    screen sells it yet, and the ₹49 workbook pack is a phase-two idea; neither is
    part of the v1 unlock.

---

## 12. Research agenda — how to take this further

Grouped by the questions that need answers before building.

### A. Learning design and content quality

1. **Curriculum mapping.** Which standards should each level follow — Gujarat
   GSEB, NCERT/ECCE, CBSE early years, or a blend? Map every topic to a
   standard so a teacher can sign off.
2. **Item difficulty.** 40 items per level is enough for variety, but not
   calibrated. Research simple offline difficulty estimation (Elo or Bayesian)
   from first-try accuracy, then use it to sequence questions.
3. **Adaptive practice.** Should the app serve easier items after two misses
   and harder items after streaks? How does that interact with the "reveal after
   two misses" rule?
4. **Spaced repetition.** Weak topics are already tracked. Research a simple
   offline schedule (Leitner boxes) to bring them back after 1, 3 and 7 days.
5. **Distractor design.** Move from random wrong options to misconception-based
   distractors (e.g. for `7 × 3`, include `7 + 3`).
6. **Assessment validity.** Are 7-question sessions a reliable signal for the
   dashboard? Consider a separate low-stakes check-in instead of inferring from
   play.
7. **Teacher review workflow.** Design a review tool: export English + Gujarati
   side by side (CSV or a small local web page), let a teacher edit, import back,
   keep a signed-off version. Decide who signs off and how changes are tracked.
8. **Gujarati medium vs English medium.** Families differ. Research whether
   Gujarati should use formal textbook words or everyday spoken words, and
   whether a third "Gujarati + English terms" mode is needed.
9. **English phonics in an Indian context.** Should phonics follow British,
   American or Indian classroom practice? Rhymes and letter names vary.
10. **Fact review.** Science, body and geography facts need a subject teacher,
    not only a language teacher.

### B. Language, voice and speech

11. **Voice availability survey.** How many target phones actually have `gu-IN`?
    Test Google TTS, Samsung TTS, and budget-device engines. If many lack it,
    the fallback experience matters more than the happy path.
12. **Bundled neural TTS.** Research on-device engines that can ship with the
    app (size, licence, quality, Gujarati support). This trades APK size for
    consistency across phones.
13. **Recorded human voice packs.** A local speaker reading the 1,440 prompts and
    option labels would sound warmer than TTS. The design is written
    (`docs/voice_recordings_spec.md`); next is recording cost, file size
    (Opus/AAC) and a real pilot pack.
14. **Pronunciation scoring / speech input.** If children should speak answers,
    research offline ASR: Vosk, sherpa-onnx, whisper.cpp, Android
    `SpeechRecognizer` with an offline pack. Key unknowns: Gujarati accuracy,
    child speech, model size, latency, microphone permission, privacy. Any new
    package needs approval under the project rules.
15. **Marathi / Tamil expansion.** Hindi proved the language pattern end to
    end. Estimate translation volume and review effort per new language, check
    script detection, font coverage and TTS locale availability. The code path is
    ready; the content pipeline is the cost.
16. **Code-mixing.** Gujarati sentences often contain English words ("ball",
    "bus"). The current rule sends the whole line to the Gujarati voice. Test
    whether Google TTS pronounces loanwords acceptably or whether prompts should
    be split by script.
17. **Numerals.** Test Gujarati digits (૧૨૩) vs Arabic digits (123) in prompts
    and options: which does the voice read correctly, and which do children
    recognise from school?
18. **Voice tuning for children.** Research ideal rate/pitch, loudness
    normalisation across phones, and whether the "slower voice" setting is
    enough for 3-year-olds.
19. **Translation quality.** Compare machine output with a human translator on
    a sample. Build a glossary so terms (e.g. "vowel", "subtract") stay
    consistent across subjects.

### C. Product, engagement and safety

20. **What motivates which age.** Stars vs stickers vs outfits vs island
    progress. Without analytics, research through short parent surveys and
    classroom pilots.
21. **Session length by age.** Is 7 right for Little, or should 3–5-year-olds
    get 5? Test fatigue and completion.
22. **Multi-child profiles.** Siblings sharing one phone is common. The design
    is written (`docs/profiles_spec.md`): up to four local profiles, separate
    progress, no accounts. Next is building and testing the migration.
23. **Backup and transfer.** A local `milo-progress.json` export/import now
    exists in Settings. Still open: Android auto-backup, and moving a file to a
    new phone without a share sheet.
24. **Gujarati worksheets.** Research bundling a Gujarati font (Noto Sans
    Gujarati) with the `pdf` package, subsetting to keep size down, and shaping
    correctness.
25. **More games.** The plan still lists Shadow Match, Shape Builder, Milo's
    Shopping and Story Sequence. Research which teach the most per unit of work.
26. **Audio stories.** Short Gujarati read-along stories with tap-to-hear words
    could extend the app beyond questions. Needs content, voice and a new screen.
27. **Accessibility.** Research dyslexia-friendly fonts, colour-blind-safe
    palettes, switch access, and TalkBack reading order in Gujarati.
28. **Tablet / Chromebook.** Decide whether to support landscape and larger
    screens properly, and whether Chromebooks are a school channel.
29. **Offline engagement loop.** A daily goal ("one session a day") with a
    gentle streak, without pushy notifications or dark patterns.

### D. Distribution, policy and sustainability

30. **Play Families policy.** Confirm every SDK is Families-approved, complete
    the Data safety form, declare the child audience, and check the ads/analytics
    declarations (the app has neither).
31. **Privacy law.** Even with no data collection, research COPPA / GDPR-K
    wording, a short privacy policy, and parental consent expectations.
32. **Device floor and size.** Decide minSdk, target RAM, and acceptable download
    size. Measure a release build with split ABIs.
33. **Branding.** Name, icon, screenshots, store text in English and Gujarati,
    and a short demo video. The current icon and package name are placeholders.
34. **Funding model.** Decided and built: free to start, one one-time unlock
    (₹199 / $3.99) with no ads, no subscription and no accounts, and a smaller
    seasonal pack as a second option. Still to research: whether a ₹49 workbook
    pack is worth adding, and whether school/NGO licensing or CSR sponsorship
    fits the Gujarati-medium market better than the consumer unlock.
35. **Pilots.** Run a small classroom or family pilot to measure completion,
    favourite subjects, and where children get stuck.

### E. Engineering

36. **Content as data.** Consider moving question banks to JSON assets so
    teachers can edit without Dart. Trade-off: type safety and tests vs easier
    review.
37. **State management.** The singleton + `ListenableBuilder` approach is fine
    at this size. Revisit only if multi-profile or sync arrives.
38. **CI.** GitHub Actions running format check, analyze, test and a debug
    build on every change.
39. **Versioned saved data.** Add a schema version and migrations before
    changing any stored key.
40. **Golden/screenshot tests.** Especially for Gujarati shaping and large text,
    where widget tests cannot see glyphs.
41. **Crash visibility without analytics.** Decide whether to stay blind or add
    an opt-in, local-only crash log the parent can share.
42. **Git and release signing.** Initialise a repository, tag releases, and set
    up a keystore before the first store upload.

---

## 13. Suggested next three phases

**Phase 1 — release-ready language quality (2–3 weeks)**
- Teacher review of Gujarati and Hindi content, starting from
  `docs/teacher_review_new_subjects.csv` (515 rows) and then the older subjects.
- Bundle a Gujarati and Devanagari font and enable translated worksheets.
- Write Hindi lines for the poems and stories by hand.
- Initialise git, add CI, set a real package name and icon.
- Install on the real phone and walk the nine steps by hand.

**Phase 2 — deeper learning (4–6 weeks)**
- Difficulty calibration and spaced repetition for weak topics.
- Build the local child profiles from `docs/profiles_spec.md`, including the
  one-child migration and its tests.
- Two or three new games from the plan.
- Classroom/family pilot with a short parent survey.

**Phase 3 — voice and scale (research first)**
- Record a pilot voice pack against `docs/voice_recordings_spec.md` and compare
  it with TTS on the same phone.
- Prototype offline speech input for pronunciation, if research shows it is
  feasible on target phones.
- Android auto-backup next to the existing local `milo-progress.json`.
- Prepare the Play Store listing, privacy policy and Families paperwork.

Already finished ahead of these phases: hints, maths tools, the four new
subjects, seasons and home activities, the weekly report, the weekly story,
both specs and local backup/restore.

---

## 14. Appendix

### 14.1 Key files

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | entry point, theme, text scale, progress load |
| `lib/data/models.dart` | levels, options, questions, subjects, characters, outfits |
| `lib/data/subjects.dart` | the fourteen subjects, maths session, Challenge |
| `lib/data/questions/*.dart` | question banks, one file per subject |
| `lib/data/questions/seasonal.dart` | seven questions per season, bonus stars only |
| `lib/data/questions/helpers.dart` | `q`, `qi`, `qb` builders |
| `lib/data/questions/translations_gu.dart` | generated Gujarati map |
| `lib/data/questions/translations_hi.dart` | generated Hindi map |
| `lib/data/content_language.dart` | localization lookup, `LocalizedQuestion`, maths helpers |
| `lib/data/strings.dart` | all interface text, English + Gujarati + Hindi |
| `lib/data/speech.dart` | TTS, script-aware voice, fallback, voice check, `speakingAs` for the moving mouth |
| `lib/data/voice_clips.dart` | the grown-up's recordings, language check, TTS fallback, recorder wrapper |
| `lib/data/flags.dart` | 12 painted flags and their emblems for Flag Match |
| `lib/data/sorting.dart` | Sorting Baskets rounds, baskets and items |
| `lib/data/rhymes.dart` | Rhyme Time word families and round builder |
| `lib/data/progress.dart` | saved data, stars, limits, settings, read ticks, daily goal, weekly report, backup keys, and the free tier with its unlock helpers |
| `lib/data/billing.dart` | the one-time unlock seam: product ids, outcomes and the default no-store implementation |
| `lib/data/play_billing.dart` | Google Play's billing behind that seam: purchase stream, acknowledge, restore, start-up check |
| `lib/data/backup.dart` | local `milo-progress.json` save and validated restore |
| `lib/data/hints.dart` | a clue built from the answer when no hint is written |
| `lib/data/seasons.dart` | the season for today, its home activities and quiz subject |
| `lib/data/tables.dart` | times tables, level ranges, learn lines and quiz questions |
| `lib/data/review.dart` | Review with Milo: weak topics first, then fillers |
| `lib/data/story_quiz.dart` | the three questions asked after a story |
| `lib/data/reading_model.dart` | `Reading`, `ReadingKind`, poem/story builders |
| `lib/data/readings/*.dart` | ten poems + ten stories per age group |
| `lib/data/readings.dart` | all sixty readings, filtered by level and kind, plus `weeklyStory` |
| `lib/data/stickers.dart` | stickers, pages, islands |
| `lib/data/worksheet.dart` | PDF worksheet builder |
| `lib/data/reminders.dart` | local daily notification |
| `lib/screens/*.dart` | home, session, world, season, grown-ups, teaching the guide, Play Park, fruit game, library, reader, maths hub, tables |
| `lib/games/*.dart` | the eleven Play Park games and shared pieces |
| `lib/widgets/*.dart` | chunky cards, scene, Buddy/Milo, body outline, guide picker, maths tools |
| `lib/widgets/buddy/*.dart` | shared full-body rig: body, head, palette, pose and moods |
| `lib/theme/kid_theme.dart` | palette-backed colours, depth, typography, Material theme, `levelRadius`, `highLegibility` |
| `lib/theme/app_theme.dart` | the three looks: palettes, scene tones, subject colours |
| `lib/theme/level_style.dart` | the per-level lesson table: sizes, card count, topic, working line, corners |
| `tool/translate_content.dart` | resumable build-time translator for `gu` or `hi` |
| `tool/build_translations.dart` | writes the Dart translation map for `gu` or `hi` |
| `tool/seed_content.dart` | refills `build/` from the checked-in maps |
| `tool/hindi_ui.dart` | adds the Hindi argument to each `t(...)` call |
| `tool/colour_check.dart` | CVD/contrast checker that writes `docs/colour_check.md` |
| `tool/fix_const.dart` | one-off helper that removed `const` from now-runtime colours |
| `test/content_dump_test.dart` | `DUMP_CONTENT=1` content extractor |
| `test/teacher_review_dump_test.dart` | `TEACHER_CSV=1` review-CSV writer |
| `test/hints_test.dart` | a clue after the first miss, never before, never the answer |
| `test/maths_tools_test.dart` | the counting strip and number line |
| `test/seasons_test.dart` | seasons, home activities and the bonus-only quiz |
| `test/backup_test.dart` | backup round trip and every refusal path |
| `test/theme_test.dart` | the three looks, saved choice, picker, contrast guard, roomier letters, level corners |
| `test/colour_test.dart` | palette/table sync, colour-blind separation, tile contrast |
| `test/library_test.dart` | poems and stories content, weekly rotation, reader behaviour and layouts |
| `test/flag_match_test.dart` | painted flags, right country, first-letter hint, bonus stars, 65-star lock |
| `test/sorting_test.dart` | sorting rounds, full play stars/play count, two-miss basket hint, 75-star lock |
| `test/rhyme_test.dart` | rhyme rounds, correct answer star, gentle reveal, English words in Gujarati, 85-star lock |
| `test/voice_clips_test.dart` | saved clip shape, malformed values, backup keys, language fallback |

### 14.2 Documents in the repo

| File | Role |
| --- | --- |
| `REQUIREMENTS.txt` | the original brief and the rules the app must keep |
| `PLAN.md` | the expansion plan and what was built from it |
| `README.md` | how to run, add content, add a language, and what the tests cover |
| `AGENTS.md` / `CLAUDE.md` | short rules for AI coding agents working on the app |
| `PROJECT_SUMMARY.md` | this document |
| `docs/colour_check.md` | generated subject-colour table: CVD distances and tile contrast |
| `docs/accessibility_check.md` | TalkBack labels, large text, calm mode and contrast record |
| `docs/voice_recordings_spec.md` | optional local voice pack: layout, manifest, Opus settings, TTS fallback, licensing |
| `docs/profiles_spec.md` | up to four local child profiles: key namespacing, migration, UI, privacy |
| `docs/teacher_review_new_subjects.csv` | 515 new-subject and seasonal questions with both languages, ready to tick |

### 14.3 Glossary

- **Little / Middle / Big** — the three age levels (3–5, 6–7, 8–9).
- **Subject stars** — first-try correct answers in a subject; they unlock
  islands, outfits, games and the Challenge.
- **Bonus stars** — a separate pool from streaks, teaching the guide and games; they
  count towards stickers, islands and outfits but never change a subject score.
- **Unlock stars** — the capped stars that open islands, games, stickers and
  outfits: each subject adds at most 30 and bonus stars add at most 40, while
  the real totals stay on the tiles and in Grown-ups.
- **Guide** — the character that greets the child and reads interface text.
- **Weak topic** — a question or topic the child has missed, grouped in the
  grown-ups Progress tab.
- **Content map** — `translations_gu.dart`, English sentence → Gujarati.
- **Script-aware voice** — choosing the TTS locale from the letters in the text
  instead of from a setting.

### 14.4 One-line pitch

> Milo's Learning Club is a calm, offline, tap-and-listen learning world for
> children aged 3 to 9, with real Gujarati questions and a Gujarati voice,
> built so another Indian language can be added without rewriting a screen.

