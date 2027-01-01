# Local child profiles spec

Status: **spec only**. The app today keeps one child's progress in
`shared_preferences` through `lib/data/progress.dart`. This document describes
how to add up to four local profiles on a shared phone without accounts, cloud
storage, ads or analytics.

## 1. Why

Siblings often share one phone. Today the second child inherits the first
child's stars, level and ticks, which is unfair and confusing. A profile keeps
each child's progress separate while everything stays on the device.

## 2. Rules the feature must keep

- **Local only.** No sign-in, no email, no phone number, no cloud.
- **No comparison.** Screens never show two children side by side and never
  rank them. Each child sees only their own stars and stickers.
- **Nothing is lost.** An existing install becomes the first profile with all
  of its progress intact. A downgrade or a failed migration must not wipe data.
- **Earned, never bought.** Profiles change whose progress is shown, not how it
  is earned.
- **Offline.** Switching profiles works on a plane.
- **Tap only.** A child switches by tapping an avatar; typing a name is a
  grown-ups action behind the maths gate.

## 3. What belongs to a profile

| Per profile | Device-wide |
| --- | --- |
| Level (Little / Middle / Big) | Reminder on/off and time |
| Interface language | Notification permission state |
| Home guide (buddy) | Sound effects on/off |
| Subject stars, sessions, seconds, answers, misses | Voice on/off and slower voice |
| Bonus stars, best streak, taught Milo, games played | Reduce motion |
| Outfit | Text size and high legibility |
| Weak topics | App look (Meadow Light / Night Garden / Sunset Pop) |
| Finished poems and stories | |
| Finished season activities | |
| Daily limit and extra minutes | |
| Per-day stars, answers and play time (weekly report) | |

The look stays device-wide because it is applied before the first frame, before
a profile is known; switching it per profile would cause a visible flash. The
same reason applies to text size.

## 4. Storage layout

`shared_preferences` keys are namespaced with a profile id:

```text
profiles_v1            JSON list of {id, name, emoji, buddy, createdAt}
active_profile         id of the profile in use
p.<id>.level           the existing keys, prefixed
p.<id>.stars_maths
p.<id>.read_items
p.<id>.day_stars_2026-11-06
...
```

- `<id>` is a short random string (for example `p1`, `p2`, or 8 hex
  characters). It is never shown to the child.
- The existing `Progress` getters and setters keep their names; one private
  `_key(String name)` adds `p.<active>.` in front. No screen changes.
- `profiles_v1` is small. If it is missing or unreadable, the app creates a
  single "Me" profile and treats every un-prefixed key as that profile's data.
- Un-prefixed keys are left in place for one release as a safety net, then
  removed by a later cleanup. They are never read while a profile is active.

### Example

```json
[
  {"id": "p1", "name": "Aarav", "emoji": "🐯", "buddy": "Milo", "createdAt": 1762387200000},
  {"id": "p2", "name": "Diya", "emoji": "🦋", "buddy": "Lulu", "createdAt": 1762473600000}
]
```

## 5. Migration from one child

On first launch after the update:

1. Read `profiles_v1`. If it exists, skip to step 6.
2. Read every key that `Progress` owns today.
3. Create profile `p1` named "Me" with the current home guide and level.
4. Copy each key to `p.<id>.<key>`. Writes are awaited before the first frame.
5. Set `active_profile = p1` and write `profiles_v1`.
6. Keep the original keys untouched.

If any copy fails, the app keeps using the un-prefixed keys (a "migration
pending" flag) and asks the grown-up to try again from Settings. It never
starts from zero.

## 6. Screens and flow

### Grown-ups > Children (new row in the Settings tab)

- Lists profiles with emoji, name, level and total stars.
- "Add child" opens a small sheet: name (text field), emoji picker (12
  built-in animals), home guide picker (the existing nine).
- Tapping a profile makes it active and returns to the home screen.
- A pencil edits name, emoji and guide; a bin removes a profile.
- Removing asks once with the child's name and stars, and is refused when it is
  the last profile. A removed profile's keys are deleted after the confirm.
- The whole area sits behind the existing maths parent gate.

### Home screen

- A small chip near the guide shows the active profile's emoji and name, for
  example "🐯 Aarav". Tapping it does nothing for the child; switching is a
  grown-ups action.
- Speech greets the active guide as it does today. The profile name is not
  spoken, so a child who cannot read still recognises the guide and emoji.

### Everywhere else

Nothing changes. Stars, stickers, islands, the library, the weekly report and
the daily limit already read from `Progress`, which now points at the active
profile.

## 7. Limits and validation

- At most **4** profiles. The fifth "Add child" is disabled with a short note.
- Name: trimmed, 1–16 characters, any script. Empty is refused. A duplicate
  name is allowed (two children can share a nickname) because ids differ.
- Emoji: one of 12 bundled animals; no keyboard emoji, so the layout is stable.
- A profile can be renamed at any time; its progress and id do not change.
- The active profile can be switched while a session is open? **No.** The
  switch is only in the grown-ups area, and the child screen is rebuilt when
  it returns, so a session never writes to the wrong profile.

## 8. Backup and restore

The step 9 export file (`milo-progress.json`) gains:

```json
{
  "format": 2,
  "profiles": [ ... ],
  "active": "p1",
  "data": { "p1": { "level": "middle", "stars_maths": 12 }, "p2": { ... } }
}
```

- Import validates every id, name and key before writing anything.
- Import merges by id: a profile with the same id is replaced, a new id is
  added, and the four-profile limit is checked first.
- A format 1 backup (one child, no profiles) imports as a new profile named
  "Restored".
- Names are personal data, so the file is only written to the app's documents
  folder and is never shared automatically.

## 9. Privacy

- Names and emoji never leave the phone.
- No profile is sent to a server, an ad network or an analytics service.
- The app does not ask for a birth date, a gender, a photo or an email.
- A grown-up can delete a profile completely from Settings.

## 10. Tests to write with the build

- Migration keeps every star, tick and setting for the first profile.
- Two profiles do not see each other's stars, ticks, level or language.
- Switching updates the home guide, look and library immediately.
- The last profile cannot be removed; the fourth cannot be added.
- A name is trimmed and an empty name is refused.
- A backup round trip keeps every profile separate.
- An unreadable `profiles_v1` falls back to one profile instead of crashing.
- Old un-prefixed keys still load on the first run after the update.

## 11. Open questions

1. Should the daily limit be per child or per device? This spec keeps it per
   child, so one child's extra time does not unlock the other's evening.
2. Should the app look be per profile once the startup flash can be avoided?
3. Is four profiles enough for a classroom tablet, or should the limit be six?
4. Should a child's name appear on the printable worksheet, or stay off paper?
