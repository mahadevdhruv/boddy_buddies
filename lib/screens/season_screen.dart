import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/seasons.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'session_screen.dart';

/// "This season": a little quiz that gives bonus stars only, plus a handful of
/// screen-free things to do at home.
///
/// The season comes from the phone's date, so nothing is downloaded and nothing
/// is scheduled. A grown-up can open this any time; the quiz always uses the
/// child's chosen level. A ticked activity is saved on the device, and ticking
/// is never required: it is just a happy little record.
class SeasonScreen extends StatefulWidget {
  const SeasonScreen({super.key, this.season});

  /// Fixed season for tests. Null means "whatever the phone's date says".
  final Season? season;

  @override
  State<SeasonScreen> createState() => _SeasonScreenState();
}

class _SeasonScreenState extends State<SeasonScreen> {
  late final SeasonInfo _info = seasonInfo(widget.season ?? Season.now);

  Future<void> _openQuiz() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          subject: _info.quizSubject,
          level: Progress.instance.level,
        ),
      ),
    );
    // The quiz adds bonus stars, which the world card reads when we return.
    if (mounted) setState(() {});
  }

  Future<void> _toggle(HomeActivity activity) async {
    final done = await Progress.instance.toggleActivity(activity.id);
    if (!mounted) return;
    setState(() {});
    await Speech.instance.speak(
      done ? S.seasonDoneSpeech : S.seasonUndoneSpeech,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = Progress.instance.language;
    final name = _info.name(language);

    return KidScaffold(
      title: name,
      mood: SceneMood.meadow,
      tint: _info.color,
      maxWidth: 760,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          PopIn(child: _header(name, language)),
          const SizedBox(height: 18),
          KidSectionTitle(
            text: S.seasonActivitiesTitle,
            emoji: '🏠',
            color: KidColors.green,
          ),
          Text(
            S.seasonActivitiesBody,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _info.activities.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PopIn(
                delay: (i * 0.04).clamp(0.0, 0.3),
                child: _activityCard(_info.activities[i], language),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(String name, AppLanguage language) {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        children: [
          Row(
            children: [
              EmojiBadge(emoji: _info.emoji, size: 64, emojiSize: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.seasonHeading(name),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: KidColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _info.line(language),
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: KidColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            S.seasonQuizBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            label: S.seasonQuizButton,
            icon: Icons.quiz_rounded,
            color: _info.color,
            onTap: _openQuiz,
          ),
        ],
      ),
    );
  }

  Widget _activityCard(HomeActivity activity, AppLanguage language) {
    final done = Progress.instance.isActivityDone(activity.id);
    final text = activity.text(language);
    final tickColor = done ? KidColors.okEdge : KidColors.card;
    return Semantics(
      button: true,
      label: '$text ${done ? S.seasonActivityDone : S.seasonActivityNotYet}',
      onTap: () => _toggle(activity),
      child: ExcludeSemantics(
        child: Pressable(
          onTap: () => _toggle(activity),
          child: ChunkyCard(
            color: done ? KidColors.okSoft : KidColors.card,
            borderColor: done ? KidColors.okEdge : null,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            depth: 4,
            child: Row(
              children: [
                EmojiBadge(emoji: activity.emoji, size: 44, emojiSize: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: KidColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: tickColor,
                    border: Border.all(
                      color: done ? KidColors.okEdge : KidColors.cardBorder,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    done ? Icons.check_rounded : Icons.circle_outlined,
                    size: 24,
                    color: done
                        ? KidColors.readableOn(tickColor)
                        : KidColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
