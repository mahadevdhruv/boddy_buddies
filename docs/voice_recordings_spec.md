# Voice recordings spec

Status: **spec only**. The app ships with the phone's own text-to-speech (TTS)
voice. This document describes how a grown-up can add a local, recorded voice
pack later without changing the app's offline promise.

## 1. Why

TTS is free, tiny and always available, but it sounds robotic and its quality
changes from phone to phone. A recorded human voice is warmer for young
children and makes the nine friends sound like real characters. The app must
still work with no recordings at all, so recordings are an optional layer on
top of the current `lib/data/speech.dart` path.

## 2. Rules the pack must keep

- **Offline.** No download, no streaming, no analytics. Files are copied onto
  the phone by a grown-up.
- **TTS fallback.** A missing, unreadable or out-of-date recording never makes
  the app silent; the same words are spoken by TTS.
- **Text always on screen.** A recording never replaces the written prompt,
  option or feedback.
- **Same controls.** The voice on/off switch and the "slower voice" setting
  still apply. A recording is fixed in pace, so the app skips recordings while
  "slower voice" is on and uses TTS instead.
- **No new permissions.** Reading files from the app's own folder needs no
  runtime permission.
- **No new packages without approval.** Playback uses `audioplayers`, already
  in the app. Finding the folder uses `path_provider`, already approved for
  backup/restore.

## 3. What gets recorded

Record the words a child hears most, in this order. Each item is one file.

| Tier | Content | Approximate count | Notes |
| --- | --- | --- | --- |
| 1 | Feedback and praise ("Well done!", "Try once more") | 20 | Heard in every session |
| 2 | Question prompts, all subjects, all levels | ~1,440 | 12 subjects × 3 levels × 40 |
| 3 | Answer option labels | ~5,000 | Many repeat, so de-duplicate by text |
| 4 | Buddy names, subject names, island names, buttons | ~120 | Short and reused |
| 5 | Poems and stories, line by line | ~1,000 lines | Largest and most expensive |

Tier 1 alone makes the app feel human. Tiers 1–2 are the recommended first
delivery. Tier 5 is a separate project and can wait.

Duplicate text is recorded **once**. The manifest is keyed by the exact text,
not by question id, so "Which one is a fruit?" is shared by every question that
uses it.

## 4. Folder layout

```text
<app documents>/voice_packs/
  manifest.json
  en/
    <hash>.ogg
  gu/
    <hash>.ogg
```

- One folder per TTS locale (`en`, `gu`). A line is played from the folder that
  matches the script of the text, using the same rule as `_contentLocale` in
  `speech.dart` (Gujarati letters → `gu`, Devanagari → `hi`, Latin → `en`,
  numbers only → the chosen interface language).
- `<hash>` is the first 16 hex characters of the SHA-1 of the **exact** text,
  after trimming and collapsing runs of spaces. The text itself is stored in
  the manifest, so a hash collision is detected at import time.
- On Android the documents folder is the app's private files directory. A
  grown-up reaches it over USB, or through a future "Import voice pack" button
  that opens the system file picker. No file-picker package is approved yet,
  so the first version is a USB copy.

## 5. Manifest format

`manifest.json` is UTF-8, one object, no comments:

```json
{
  "format": 1,
  "pack": "milo-voice-en-gu",
  "version": "2026-11-01",
  "locale": ["en", "gu"],
  "recordedBy": "Name of the voice artist",
  "files": {
    "en": {
      "Well done!": "3f9c1a77b2e04d51.ogg",
      "Which one is a fruit?": "9a02ce41d7b38f60.ogg"
    },
    "gu": {
      "શાબાશ!": "c41d0f9a7b2e3851.ogg"
    }
  }
}
```

- `format` lets a future app version reject an old pack instead of misplaying
  it.
- `version` is shown in Grown-ups > Settings so a grown-up knows what is
  installed.
- A file named in the manifest but missing on disk is skipped with a TTS
  fallback; the pack is not rejected as a whole.
- Unknown extra keys are ignored, so a pack can be extended without a new app
  build.

## 6. Audio format

| Property | Value |
| --- | --- |
| Container / codec | Ogg with Opus (`.ogg`), mono |
| Sample rate | 24 kHz |
| Bitrate | 24–32 kbps |
| Loudness | −16 LUFS integrated, true peak ≤ −1 dBTP |
| Lead-in / tail | 100 ms silence at the start, 200 ms at the end |
| Background | None; no music, no room noise |
| Filename | 16 hex characters + `.ogg` |

At 24 kbps a 3-second line is about 9 KB. Tiers 1–2 are roughly 1,460 files,
about 15–25 MB. Tier 3 adds 30–60 MB. The pack is copied, not bundled, so it
never grows the APK.

## 7. Recording direction

- One adult voice artist, warm and unhurried, around 140–160 words per minute.
- The nine friends keep their current character: Milo (bright puppy), Lulu
  (soft bunny), Bao (calm panda), Pip (quick penguin), Rosie (crisp robot),
  Tiko (slow turtle), Ollie (gentle owl), Kiki (playful monkey), Zuri (steady
  zebra). The app already gives each a pitch and rate; the recording should
  match that personality, not the exact pitch.
- Smile on praise lines. Never sound disappointed on a wrong answer; the
  wording is already gentle and the voice must match it.
- Gujarati pronunciation is checked by a Gujarati-speaking teacher before the
  pack is accepted. English loanwords inside Gujarati lines are read the
  Gujarati way, as the TTS voice does today.
- Read numbers as words in the pack's language ("seven", "સાત") so the same
  file works for every screen. Do not record digits.
- No character voices for interface labels such as "Grown-ups" or "Settings".
  Use the neutral adult voice.
- Each file starts and ends cleanly; no breaths, clicks or page turns.

## 8. How playback would work

`Speech` gains one small lookup before it calls the platform TTS:

1. Trim the text and compute its SHA-1.
2. Ask the pack for a file for the current script's locale.
3. If a file exists, play it with `audioplayers` and wait for completion,
   exactly as `speakLines` waits for TTS today.
4. Otherwise call TTS as it does now.

The lookup is a pure function (`VoicePack.fileFor(locale, text)`), so it can be
unit-tested with a fake folder and no real audio. Stopping a line, switching
language and the 45-second guard keep working the same way.

Readings use the same path line by line, so a poem can be half recorded and
still work: recorded lines play, the rest fall back to TTS.

## 9. Grown-ups screen

A small "Voice pack" row in Settings shows:

- "Not installed" with a short note on how to copy one, or
- the pack name, version and language count, with a "Remove" button.

The row never downloads anything and never asks for a permission. Removing a
pack only deletes the copied files; progress is untouched.

## 10. Quality checks before a pack is accepted

- Manifest parses and `format` is 1.
- Every hash matches its text, with no collisions.
- Every listed file exists, opens and is Opus mono at 24 kHz.
- No file is longer than 30 seconds; no file is silent.
- Loudness and peak are within the table above (checked with a one-off script).
- A sample of 20 lines per language is listened to by a teacher.
- The app is tested with: no pack, English only, both languages, a corrupted
  file, a missing file and an old `format`.

## 11. Licensing and privacy

- A signed release from the voice artist covers the app, future updates and
  every language in the pack.
- No celebrity or impersonated voices.
- Recordings contain no child's voice, name or personal data.
- The pack is never uploaded anywhere by the app.

## 12. Open questions

1. Is a USB copy acceptable for grown-ups, or is a system file picker worth a
   new approved package?
2. Should tier 3 (option labels) be recorded at all, given how often labels
   repeat?
3. Do we want per-character packs, or one narrator plus TTS for the friends?
4. How large a pack will grown-ups tolerate on a 32 GB phone?
