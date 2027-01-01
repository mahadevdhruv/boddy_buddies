# Accessibility check

Milo's Learning Club is used by children who cannot read well yet, often with
one hand and sometimes with a screen reader on. Every screen is checked against
the four points below before a hand-off. This page records what exists, where it
lives and which test protects it.

## 1. TalkBack labels

Every tappable picture, card and button carries a spoken label. A picture that
only decorates is hidden so TalkBack never stops on it.

- `lib/widgets/chunky.dart` gives `ChunkyCard` and the round buttons a
  `Semantics(label: ...)` wrapper and hides the painted children with
  `ExcludeSemantics`, so a card is read once, not four times.
- Subject tiles read the subject name and the star count.
- Answer tiles read the answer text. A wrong answer is never announced as an X;
  the gentle line (`tryAgain`, then `greenAnswer`) is spoken by the voice as
  well. A picture-only card (Pictures) hides its word on screen but keeps it in
  `Semantics`, so TalkBack still says the answer once.
- Island, sticker, table, game and reading cards all pass a label built from the
  same `strings.dart` text the screen shows.
- `lib/widgets/milo.dart` and the background scenery are decorative and are
  excluded from the reading order.
- The grown-up's own questions (`lib/screens/custom_questions_screen.dart`) use
  the same cards and plain text buttons, so a saved question is read once with
  its prompt, subject and level, and the form's fields and choices keep their
  normal labels.
- Tests: `features_test.dart` (labels and tap actions in place) and the
  per-screen widget tests, which find each card by its label.

## 2. Large text

- The system text scale is clamped to 1.0–1.3 in `lib/main.dart`, so a child can
  ask for bigger words without a layout falling apart.
- Grown-ups > Settings also has a text-size choice (Normal, Large, Extra large)
  saved in `Progress.textScale`.
- "Roomier letters" (`Progress.highLegibility`) adds letter and word spacing and
  taller lines. The phone keeps its own font, so Gujarati and Hindi render the
  same as the rest of the system.
- `lib/theme/level_style.dart` holds one `LevelStyle` per level, so the lesson
  layout grows with the level instead of being hard-coded in a screen.
  `LevelStyle.fitted(height:, textScale:)` tightens that same style so a lesson
  stays on one screen, and the answer cards use a computed grid (up to three in a
  row, four as two rows of two, one row on a tablet) instead of a `Wrap`, so no
  card is ever stranded below the feedback bar.
- Tests: `layout_test.dart` runs home, session, world, grown-ups, Teach Milo,
  the fruit game, the Play Park, all eleven games and Challenge on a phone, a
  small phone (320×568) and a tablet with large text, the Maths hub, times-table
  grid and a table lesson on the small phone, and the grown-up's own questions
  list and form on a small phone and a tablet with large text;
  `lesson_layout_test.dart` checks every answer card stays on screen at 320×568,
  360×640 and 360×804 dp with text at 1.0 and 1.3;
  `library_test.dart` covers the library and reader; `theme_test.dart` checks the
  roomier-letters switch.

## 3. Calm mode and motion

`Progress.calmMode` (Grown-ups > Settings) is for children who find sound and
movement overwhelming. It never changes a learning rule: sessions stay 7
questions, retries stay gentle and the answer is still revealed after two
misses.

When calm mode is on, the effective getters in `progress.dart` take over:

| Setting | Raw key | Effective getter | Calm mode |
| --- | --- | --- | --- |
| Sounds | `sounds_on` | `soundsActive` | off |
| Haptics | `haptics_on` | `hapticsActive` | off |
| Motion | `reduce_motion` | `motionReduced` | on |
| Voice speed | `slow_voice` | `speechRateFactor` | slower |
| Celebration dance | — | `motionReduced` | hidden |

- `lib/data/sounds.dart`, `lib/data/haptics.dart`, `lib/widgets/milo.dart`,
  `lib/widgets/scene_background.dart` and `lib/screens/session_screen.dart` read
  the effective getters, never the raw ones.
- The full-body friends follow `motionReduced`: the entrance, breathing, blink,
  tail sway and cheer hop stop. Only a small mouth movement stays while that
  friend's voice is playing, so the child can still tell who is talking.
- The separate "Calm animations", "Slower voice", "Sound effects" and
  "Vibration" switches still work on their own; calm mode just turns all of them
  down at once.
- Tests: `learning_extras_test.dart` (calm mode effective getters and the
  Settings switch) and `buddy_test.dart` (calm mode keeps the body still but
  leaves the mouth moving; every friend, mood and size paints).

## 4. Contrast

- Colours come from the active look's palette in `lib/theme/app_theme.dart`.
  Text on a coloured tile uses `KidColors.readableOn(base)`.
- Body text keeps 4.5:1 and bold labels keep 3:1 in every look, at every text
  size.
- Subject tiles also stay at least 6 ΔE apart for protan, deutan and tritan eyes
  (see `docs/colour_check.md`), and every tile carries its name, so colour is
  never the only clue.
- Tests: `theme_test.dart` (contrast guard for all three looks) and
  `colour_test.dart` (colour-blind distance and tile-name contrast).

## What still needs a device

The checks above are automated or by inspection. Before release, run once on a
real phone with TalkBack on: pick a subject, answer a question, open the world,
open the library and read a story, and open Grown-ups behind the parent gate.
Switch to Gujarati and then Hindi and hear one question in each. Confirm the
reading order matches the visual order and that the voice and the screen reader
do not talk over each other. Also check the newer grown-up flows once: save a
worksheet through "Save as PDF" (the phone's own file picker), write one own
question and meet it in a session, and tap a voice in Settings → Storyteller
voice to hear its sample.
