/// How a buddy feels. All buddies share the same six faces.
///
/// [thinking] is worn while a question is being read, [cheering] after a
/// first-try answer, [encouraging] after a gentle retry, [proud] on the session
/// summary and [sleepy] when the daily time is used up.
enum BuddyMood { happy, thinking, cheering, encouraging, sleepy, proud }

/// Whether a buddy is drawn as a whole character or as a head only.
///
/// A full body needs more height than a head, so the smallest places in the app
/// (the guide picker, the grown-ups corner) keep the head portrait. [auto]
/// chooses a full body from 72 px upwards.
enum BuddyBody { auto, full, portrait }
