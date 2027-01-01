import 'package:flutter/material.dart';

import '../data/progress.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';

/// Gives a finished game its bonus stars, counts the play and adds the time
/// to today's total.
///
/// Every mini game calls this exactly once when a play ends. Stars are capped
/// at three so the sticker, island and outfit pacing set in progress.dart is
/// never upset, and a game never changes a subject's score.
Future<int> finishGame({required int stars, required int seconds}) async {
  final bonus = stars.clamp(0, 3);
  await Progress.instance.addBonusStars(bonus);
  await Progress.instance.recordGame();
  await Progress.instance.addPlaySeconds(seconds);
  return bonus;
}

/// The shared frame for every mini game: a painted scene, a floating title,
/// a row of HUD pills and a game board underneath.
class GameShell extends StatelessWidget {
  const GameShell({
    super.key,
    required this.title,
    required this.child,
    this.hud = const [],
    this.overlay,
    this.mood = SceneMood.day,
  });

  final String title;
  final Widget child;

  /// Small counters such as the round number and the stars earned.
  final List<Widget> hud;

  /// A start or result card drawn over the board.
  final Widget? overlay;
  final SceneMood mood;

  @override
  Widget build(BuildContext context) {
    return KidScaffold(
      title: title,
      mood: mood,
      maxWidth: 900,
      child: Stack(
        children: [
          Column(
            children: [
              if (hud.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: hud,
                  ),
                ),
              Expanded(child: child),
            ],
          ),
          if (overlay != null)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.16),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: overlay,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A white, rounded counter used in a game's HUD.
class GameHudPill extends StatelessWidget {
  const GameHudPill({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: KidColors.card.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KidColors.cardBorder, width: 2),
        boxShadow: KidColors.soft,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: KidColors.ink,
        ),
      ),
    );
  }
}

/// The card shown before a game starts.
class GameStartCard extends StatelessWidget {
  const GameStartCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.body,
    required this.onStart,
  });

  final String emoji;
  final String title;
  final String body;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmojiBadge(emoji: emoji, size: 78, emojiSize: 42),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 16),
          ChunkyButton(
            label: S.gameStart,
            icon: Icons.play_arrow_rounded,
            color: KidColors.orangeDeep,
            fontSize: 18,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            onTap: onStart,
          ),
        ],
      ),
    );
  }
}

/// The card shown when a game is over, with a replay and a home button.
class GameResultCard extends StatelessWidget {
  const GameResultCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.bonus,
    required this.onReplay,
    this.extraLabel,
    this.onExtra,
  });

  final String emoji;
  final String title;
  final int bonus;
  final VoidCallback onReplay;

  /// An optional middle button, such as "Next board" in Memory Pairs.
  final String? extraLabel;
  final VoidCallback? onExtra;

  @override
  Widget build(BuildContext context) {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EmojiBadge(emoji: emoji, size: 76, emojiSize: 42),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: KidColors.notice,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KidColors.panelEdge, width: 2),
            ),
            child: Text(
              S.gameBonus(bonus),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                color: KidColors.warmInk,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: [
              if (extraLabel != null && onExtra != null)
                ChunkyButton(
                  label: extraLabel!,
                  icon: Icons.arrow_forward_rounded,
                  color: KidColors.green,
                  onTap: onExtra!,
                ),
              ChunkyButton(
                label: S.replayTooltip,
                icon: Icons.replay_rounded,
                color: KidColors.orangeDeep,
                onTap: onReplay,
              ),
              ChunkyButton(
                label: S.home,
                icon: Icons.home_rounded,
                color: KidColors.teal,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
