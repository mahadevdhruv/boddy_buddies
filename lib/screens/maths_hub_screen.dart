import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'session_screen.dart';
import 'tables_screen.dart';

/// The two ways to enjoy Maths: the usual mixed sums, or one times table at a
/// time.
///
/// The home grid and the Maths Meadow island both open this hub, so the new
/// tables never crowd the home screen and a child still finds Maths where it
/// has always been.
class MathsHubScreen extends StatelessWidget {
  const MathsHubScreen({super.key, required this.level});

  final Level level;

  @override
  Widget build(BuildContext context) {
    final maths = allSubjects.firstWhere((subject) => subject.id == 'maths');
    final accent = KidColors.subjectColor('maths');
    return KidScaffold(
      title: '${maths.emoji}  ${S.subjectName(maths)}',
      mood: SceneMood.meadow,
      tint: accent,
      maxWidth: 700,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Text(
            S.mathsHubBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 16),
          PopIn(
            child: _HubCard(
              emoji: '➕',
              title: S.practiceSums,
              body: S.practiceSumsBody,
              color: accent,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SessionScreen(subject: maths, level: level),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          PopIn(
            delay: 0.06,
            child: _HubCard(
              emoji: '✖️',
              title: S.timesTables,
              body: S.timesTablesBody,
              color: KidColors.purple,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TablesScreen(level: level),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One big, tappable choice in the Maths hub.
class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String body;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = KidColors.readableOn(color);
    return Semantics(
      button: true,
      label: '$title. $body',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
            decoration: BoxDecoration(
              gradient: KidColors.tileGradient(color),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.55),
                width: 2,
              ),
              boxShadow: KidColors.lift(color, depth: 6),
            ),
            child: Row(
              children: [
                EmojiBadge(emoji: emoji, size: 62, emojiSize: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 21,
                          height: 1.1,
                          fontWeight: FontWeight.w900,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        body,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: ink.withValues(alpha: 0.92),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, color: ink, size: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
