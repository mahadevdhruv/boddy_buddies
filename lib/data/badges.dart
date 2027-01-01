import 'progress.dart';
import 'readings.dart';
import 'stickers.dart';
import 'subjects.dart';

/// A small badge the child can earn. Badges are cosmetic: they are shown on
/// Milo's World and never unlock anything, so adding one cannot change the
/// star pacing.
class Badge {
  const Badge({required this.id, required this.emoji});

  /// Used by `Strings.badgeTitle` for the translated name.
  final String id;
  final String emoji;
}

/// The badges the child has earned so far, read from saved progress.
List<Badge> earnedBadges() {
  final progress = Progress.instance;
  final total = progress.totalStars(allSubjects.map((s) => s.id));
  final islands = allIslands.where((i) => total >= i.requiredStars).length;

  return [
    if (progress.bestStreak >= 3) const Badge(id: 'streak3', emoji: '🔥'),
    if (total >= 10) const Badge(id: 'stars10', emoji: '⭐'),
    if (progress.starsFor('maths') >= 20) const Badge(id: 'maths', emoji: '🔢'),
    if (allReadings.any((reading) => progress.isRead(reading.id)))
      const Badge(id: 'reader', emoji: '📖'),
    if (islands >= 5) const Badge(id: 'explorer', emoji: '🗺️'),
    if (total >= 100) const Badge(id: 'stars100', emoji: '🏆'),
  ];
}
