import 'models.dart';
import 'reading_model.dart';
import 'readings/big.dart';
import 'readings/little.dart';
import 'readings/middle.dart';

export 'reading_model.dart';

/// Every poem and story in the app, grouped by age in the files under
/// `lib/data/readings/`. Each age group has ten poems and ten stories, written
/// by hand in English and Gujarati.
final List<Reading> allReadings = [
  ...littlePoems,
  ...littleStories,
  ...middlePoems,
  ...middleStories,
  ...bigPoems,
  ...bigStories,
];

/// The ten poems for one age group.
List<Reading> poemsFor(Level level) => [
  for (final reading in allReadings)
    if (reading.level == level && reading.kind == ReadingKind.poem) reading,
];

/// The ten stories for one age group.
List<Reading> storiesFor(Level level) => [
  for (final reading in allReadings)
    if (reading.level == level && reading.kind == ReadingKind.story) reading,
];

/// Poems or stories for one age group, picked by [kind].
List<Reading> readingsFor(Level level, ReadingKind kind) => [
  for (final reading in allReadings)
    if (reading.level == level && reading.kind == kind) reading,
];

/// The story picked for this week, one per age group.
///
/// The order is fixed, so every child sees the same story in the same week and
/// no story repeats until all ten have had a turn. It only looks at the date,
/// so it works offline and needs nothing saved on the phone.
Reading weeklyStory(Level level, [DateTime? now]) {
  final stories = storiesFor(level);
  if (stories.isEmpty) {
    throw StateError('No stories for $level');
  }
  final date = now ?? DateTime.now();
  final day = DateTime(date.year, date.month, date.day);
  // 1 January 2024 was a Monday, so every seven days from it is a new week.
  final weeks = day.difference(DateTime(2024)).inDays ~/ 7;
  return stories[weeks % stories.length];
}

/// How many of the library's poems and stories have been finished.
///
/// Island story episodes are saved in the same list of finished readings, but
/// they are not part of the library, so they never change the "x of 60" count.
int libraryReadCount(Set<String> readIds) =>
    allReadings.where((reading) => readIds.contains(reading.id)).length;

/// Looks a reading up by its saved id, or null when it is unknown.
Reading? readingById(String id) {
  for (final reading in allReadings) {
    if (reading.id == id) return reading;
  }
  return null;
}
