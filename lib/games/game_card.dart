import 'package:flutter/material.dart';

import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';

/// One chunky game tile in the Play Park.
///
/// A locked game shows a lock and how many stars it needs instead of a picture,
/// so later waves of games can be added without changing the hub.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.color,
    required this.onTap,
    this.lockedLabel,
    this.lockedStars,
    this.lockedBadge,
  });

  final String emoji;
  final String title;
  final Color color;
  final VoidCallback onTap;

  /// When set, the card is locked and this text explains what to earn.
  final String? lockedLabel;

  /// The star total a locked card needs, shown as a short badge on the tile.
  final int? lockedStars;

  /// The badge on a card that is locked for another reason, such as needing
  /// the one-time unlock. It replaces the star count so no price is shown.
  final String? lockedBadge;

  @override
  Widget build(BuildContext context) {
    final locked = lockedLabel != null;
    final badge = locked
        ? (lockedBadge ?? (lockedStars == null ? S.gamePlay : '⭐ $lockedStars'))
        : S.gamePlay;

    return Semantics(
      button: true,
      label: locked ? '$title. $lockedLabel' : title,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: Opacity(
            opacity: locked ? 0.62 : 1,
            child: Container(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
              decoration: BoxDecoration(
                gradient: KidColors.tileGradient(color),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.55),
                  width: 2,
                ),
                boxShadow: KidColors.lift(color, depth: 5),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: locked
                          ? const Icon(
                              Icons.lock_rounded,
                              color: Colors.white,
                              size: 34,
                            )
                          : Text(emoji, style: const TextStyle(fontSize: 38)),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
