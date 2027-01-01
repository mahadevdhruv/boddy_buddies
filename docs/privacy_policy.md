# Privacy policy — Milo's Learning Club

_Last updated: 3 December 2026_

**Developer:** Dhruv Apps (TODO: registered Play Console developer name)
**Contact:** support@example.com (TODO: real address before upload)

Milo's Learning Club is a learning app for children aged 3 to 9. It was built
for phones that are used by a child and a grown-up together. It works fully
offline.

## The short version

- We do not collect, transmit or sell any personal information.
- The app has no accounts, no ads, no analytics, no crash reporting and no
  tracking of any kind.
- Everything the app remembers stays on the phone. Nothing is sent anywhere.
- The only network use is Google Play's own billing, and it only happens when a
  grown-up taps the unlock button inside the maths-gated Grown-ups area.

## What is stored on the phone

All of this is saved in the app's private storage and is removed when the app is
uninstalled or its data is cleared:

| What | Why |
| --- | --- |
| Stars, level, chosen friend, chosen look, language | So the child finds their progress again |
| Play time, daily goal, daily limits, reminders, per-day counters | The grown-up's settings and the weekly report |
| Weak topics, best streak, things taught, games played, finished poems, stories, seasonal and festival activities | The child's own history |
| The times tables finished and their best score | The times-table screen |
| Milo's outfit and unlocked items | Rewards the child has earned |
| The one-time unlock state (`owns_full`) and pack state | So the app opens again without asking Google Play every time |
| Voice recordings a grown-up makes | Played back for the child instead of the phone's voice |
| The storyteller voice chosen per language | Voice settings |
| Questions a grown-up writes | Shown in lessons to that child |

Backup writes a file called `milo-progress.json` into the app's own documents
folder. It is a copy of the list above, and it never leaves the phone unless the
grown-up moves it somewhere themselves.

## Microphone

The app asks for microphone access only when a grown-up chooses to record one of
the four short voice lines in **Grown-ups → Settings → Your voice**. A recording
is written to the app's private documents folder, is used only to speak to that
child on that phone, and is never uploaded. Refusing the microphone changes
nothing else: the phone's own text-to-speech voice reads the same lines.

## Notifications

The daily reminder is a local notification scheduled on the phone. It needs the
notification permission, and the phone's restart permission only so the reminder
comes back after a reboot. No reminder is sent from a server because there is no
server.

## Purchases

The one-time unlock is sold by Google Play. When a grown-up taps the unlock
button, the Play Store app on the phone shows its own sheet. Google handles the
payment and the receipt; the app receives only whether this Google account owns
the unlock, and saves that answer on the phone. Google's own privacy policy
covers the purchase. The app makes no other network request.

## Children's privacy

The app is designed for children and collects no personal information from
anyone, child or adult. There is no sign-up, no profile, no chat, no user
content sharing and no advertising. Nothing is transmitted off the device, so
there is nothing to disclose, sell or share with third parties.

## Deleting everything

1. Phone **Settings → Apps → Milo's Learning Club → Storage → Clear data**
   removes all progress, settings, questions and voice recordings.
2. Uninstalling the app does the same.
3. If a backup file was saved, delete `milo-progress.json` from the folder the
   grown-up chose.

## Changes

If this policy ever changes, the new version will be published at the same
address with a new date. Because the app makes no network calls, a change can
only affect a version the grown-up chooses to install.

---

# Play Console data safety answers

Use these when filling **App content → Data safety**. They describe the app as
shipped: offline, no accounts, no ads, no analytics.

- **Does your app collect or share any of the required user data types?** No.
- **Is all of the user data collected by your app encrypted in transit?** Not
  applicable — no data leaves the device.
- **Do you provide a way for users to request that their data is deleted?** Yes
  — clearing app data or uninstalling removes everything (section above).
- **Data types:** none selected. Progress, settings and recordings are stored on
  the device only and are not "collected" under Play's definition.
- **Permissions to declare in the listing:** microphone (optional, grown-up
  recordings), notifications (local reminders), billing (Google Play).
- **Ads:** no. **Analytics:** no. **Crash reporting:** no.
- **Target audience:** children under 13 (and their grown-ups). The app contains
  no ads, so it is not a "Designed for Families" ad-supported app.
- **Account deletion URL:** not required — there are no accounts.
