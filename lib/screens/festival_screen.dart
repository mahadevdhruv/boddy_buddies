import 'package:flutter/material.dart';

import '../data/festivals.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/seasons.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../theme/kid_theme.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/scene_background.dart';
import 'reader_screen.dart';

/// "Festival time": a short story read out loud, plus a handful of screen-free
/// things to do at home.
///
/// The pack comes from the phone's date, so nothing is downloaded and nothing
/// is scheduled. A grown-up can open this any time; the words are written in
/// English and Gujarati by hand. A ticked activity is saved on the device with
/// the same list the seasonal ideas use, and ticking is never required.
class FestivalScreen extends StatefulWidget {
  const FestivalScreen({super.key, this.festival});

  /// Fixed festival for tests. Null means "whatever the phone's date says".
  final Festival? festival;

  @override
  State<FestivalScreen> createState() => _FestivalScreenState();
}

class _FestivalScreenState extends State<FestivalScreen> {
  late final Festival? _festival = widget.festival ?? activeFestival();

  Future<void> _openStory(Festival festival) async {
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          readings: [festival.story],
          index: 0,
          badgeLabel: S.festivalStoryLabel,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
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
    final festival = _festival;
    if (festival == null) {
      // Nothing is close today. The world card is hidden in this case, so this
      // screen is only reachable from a test or a stale route.
      return KidScaffold(
        title: S.festivalTitle,
        mood: SceneMood.meadow,
        child: Center(
          child: Text(
            S.festivalTitle,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
        ),
      );
    }

    final language = Progress.instance.language;
    final name = festival.name(language);

    return KidScaffold(
      title: name,
      mood: SceneMood.meadow,
      tint: festival.color,
      maxWidth: 760,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          PopIn(child: _header(festival, name, language)),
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
          for (var i = 0; i < festival.activities.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: PopIn(
                delay: (i * 0.04).clamp(0.0, 0.3),
                child: _activityCard(festival.activities[i], language),
              ),
            ),
        ],
      ),
    );
  }

  Widget _header(Festival festival, String name, AppLanguage language) {
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        children: [
          Row(
            children: [
              EmojiBadge(emoji: festival.emoji, size: 64, emojiSize: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.festivalHeading(name),
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: KidColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      festival.line(language),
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
            S.festivalStoryBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          ChunkyButton(
            label: S.festivalStoryButton,
            icon: Icons.auto_stories_rounded,
            color: festival.color,
            onTap: () => _openStory(festival),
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
