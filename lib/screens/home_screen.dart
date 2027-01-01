import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/readings.dart';
import '../data/review.dart';
import '../data/speech.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../data/voice_clips.dart';
import '../theme/kid_theme.dart';
import '../widgets/buddy_picker.dart';
import '../widgets/chunky.dart';
import '../widgets/milo.dart';
import '../widgets/scene_background.dart';
import 'games_hub_screen.dart';
import 'library_screen.dart';
import 'maths_hub_screen.dart';
import 'parent_screen.dart';
import 'session_screen.dart';
import 'teach_guide_screen.dart';
import 'world_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Level _level = Progress.instance.level;

  @override
  void initState() {
    super.initState();
    _greet();
    WidgetsBinding.instance.addPostFrameCallback((_) => _askForGuide());
  }

  /// Stops the phone's voice and any grown-up recording before the screen
  /// changes, so a greeting never follows the child into a lesson.
  Future<void> _hush() async {
    await Speech.instance.stop();
    await VoiceClips.instance.stop();
  }

  Future<void> _greet() async {
    await Speech.instance.configure();
    if (_timeUp) {
      await Speech.instance.speak(S.timeUpGreeting);
    } else {
      // A grown-up's own greeting wins, with the phone's voice as the fallback.
      await VoiceClips.instance.say(VoiceClipId.greeting, fallback: S.greeting);
    }
  }

  /// On the very first launch the child picks the friend who greets them.
  Future<void> _askForGuide() async {
    if (Progress.instance.hasChosenBuddy || !mounted) return;
    final buddy = await showBuddyPicker(context, firstTime: true);
    if (buddy == null) return;
    await Progress.instance.setHomeBuddy(buddy);
    if (!mounted) return;
    setState(() {});
    await VoiceClips.instance.say(
      VoiceClipId.greeting,
      fallback: '${S.buddyName(buddy)}! ${S.greeting}',
      as: buddy,
    );
  }

  /// True when the daily time limit set by a grown-up is used up.
  bool get _timeUp => Progress.instance.timeIsUp;

  /// How many tricky topics Milo can offer to review. Zero hides the card.
  int get _reviewCount => Progress.instance.weakTopics().length;

  /// Stars collected across every subject, including bonus stars.
  int get _totalStars =>
      Progress.instance.totalStars(allSubjects.map((s) => s.id));

  /// A child tapped something that is not open yet. The guide asks for a
  /// grown-up; a price is never shown to a child.
  Future<void> _askAGrownUp() async {
    await _hush();
    if (!mounted) return;
    await Speech.instance.speak(S.askAGrownUp);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(S.askAGrownUp)));
  }

  Future<void> _open(Subject subject) async {
    if (!Progress.instance.isSubjectUnlocked(subject.id)) {
      await _askAGrownUp();
      return;
    }
    await _hush();
    if (!mounted) return;
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => subject.id == 'maths'
            ? MathsHubScreen(level: _level)
            : SessionScreen(subject: subject, level: _level),
      ),
    );
    // Coming back from a session: refresh the star counts on the tiles.
    if (!mounted) return;
    setState(() {});
  }

  /// Friendly stop screen when today's time limit is reached.
  Future<void> _showTimeUpDialog() async {
    await Speech.instance.speak(S.timeUpSpeech);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(S.timeUpTitle),
        content: Text(S.timeUpBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(S.okay),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _openGrownUps();
            },
            child: Text(S.grownUps),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLevel(Level level) async {
    if (level != Level.little && !Progress.instance.hasAllLevels) {
      await _askAGrownUp();
      return;
    }
    if (level == _level) return;
    setState(() => _level = level);
    await Progress.instance.setLevel(level);
    await Speech.instance.speak(S.levelSpeech(level));
  }

  Future<void> _openGrownUps() async {
    await _hush();
    if (!mounted) return;
    final allowed = await showParentGate(context);
    if (!allowed || !mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ParentScreen()));
    if (!mounted) return;
    // The grown-up may have changed the level, language or cleared the stars.
    setState(() => _level = Progress.instance.level);
    await VoiceClips.instance.say(VoiceClipId.greeting, fallback: S.greeting);
  }

  Future<void> _openWorld() async {
    await _hush();
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const WorldScreen()));
    if (!mounted) return;
    setState(() {});
  }

  /// Tapping the friend on the home screen opens the same picker that the
  /// world and grown-ups screens use, so all thirteen guides stay easy to find.
  Future<void> _chooseGuide() async {
    await _hush();
    if (!mounted) return;
    final buddy = await showBuddyPicker(context);
    if (buddy == null || !mounted) return;
    await Progress.instance.setHomeBuddy(buddy);
    if (!mounted) return;
    setState(() {});
    await VoiceClips.instance.say(
      VoiceClipId.greeting,
      fallback: '${S.buddyName(buddy)}! ${S.greeting}',
      as: buddy,
    );
  }

  /// Teaching the guide is a short game where the child is the expert.
  Future<void> _openTeachGuide() async {
    await _hush();
    if (!mounted) return;
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const TeachGuideScreen()));
    if (!mounted) return;
    setState(() {});
  }

  /// The Play Park holds every game, including Catch the fruit.
  Future<void> _openGames() async {
    await _hush();
    if (!mounted) return;
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const GamesHubScreen()));
    if (!mounted) return;
    setState(() {});
  }

  /// Poems and stories to listen to or read, in both languages.
  Future<void> _openLibrary() async {
    if (!Progress.instance.isLibraryUnlocked) {
      await _askAGrownUp();
      return;
    }
    await _hush();
    if (!mounted) return;
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const LibraryScreen()));
    if (!mounted) return;
    setState(() {});
  }

  /// The Challenge round mixes seven subjects. It opens at 60 stars.
  Future<void> _openChallenge() async {
    await _hush();
    if (!mounted) return;
    final left = challengeStars - _totalStars;
    if (left > 0) {
      await Speech.instance.speak(S.unlockMore(left));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.unlockMore(left))));
      return;
    }
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SessionScreen(subject: challengeSubject, level: Level.big),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: KidColors.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: KidColors.skyBottom,
        body: SceneBackground(
          mood: SceneMood.day,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  children: [
                    // The header stays put so the world and grown-ups buttons
                    // are always one tap away.
                    _header(),
                    // Everything below scrolls as one page. The Challenge and
                    // goal cards used to be pinned, which hid the subjects on
                    // a small phone.
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.only(bottom: 18),
                        children: [
                          _levelPicker(),
                          _actionRow(),
                          _challengeCard(),
                          _goalCard(),
                          if (_reviewCount > 0) _reviewCard(),
                          if (_timeUp) _timeUpBanner(),
                          _subjectGrid(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Header
  // -------------------------------------------------------------------------

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buddyBadge(),
          const SizedBox(width: 10),
          Expanded(child: _titlePlaque()),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RoundChunkyButton(
                icon: Icons.map_rounded,
                tooltip: S.worldTooltip,
                onTap: _openWorld,
                color: KidColors.teal,
                size: 38,
              ),
              const SizedBox(height: 8),
              RoundChunkyButton(
                icon: Icons.lock_outline_rounded,
                tooltip: S.grownUps,
                onTap: _openGrownUps,
                color: KidColors.orange,
                size: 38,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The chosen friend, standing on a little grassy mound. Tapping the friend
  /// opens the guide picker, so every character is always reachable.
  Widget _buddyBadge() {
    return Semantics(
      button: true,
      label: '${S.buddyName(Progress.instance.homeBuddy)}, ${S.changeGuide}',
      onTap: _chooseGuide,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: _chooseGuide,
          scale: 0.94,
          child: SizedBox(
            width: 64,
            height: 80,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: 2,
                  child: Buddy(
                    character: Progress.instance.homeBuddy,
                    size: 60,
                    body: BuddyBody.full,
                    outfit: Progress.instance.miloOutfit,
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 6,
                  right: 6,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: KidColors.grass.withValues(alpha: 0.55),
                      borderRadius: const BorderRadius.all(
                        Radius.elliptical(26, 7),
                      ),
                    ),
                  ),
                ),
                // A small paw badge says the friend can be changed.
                Positioned(
                  right: -2,
                  bottom: 10,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: KidColors.orange,
                      shape: BoxShape.circle,
                      border: Border.all(color: KidColors.cream, width: 2),
                    ),
                    child: const Icon(
                      Icons.pets_rounded,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _titlePlaque() {
    return Transform.rotate(
      angle: -0.012,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: KidColors.plaqueGradient,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: KidColors.cardBorder, width: 2),
          boxShadow: KidColors.lift(KidColors.cream, depth: 4),
        ),
        child: Text(
          S.appTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 18,
            height: 1.05,
            fontWeight: FontWeight.w900,
            color: KidColors.ink,
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Body
  // -------------------------------------------------------------------------

  Widget _subjectGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Tablets get more columns; phones stay at two big, tappable tiles.
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 600
            ? 3
            : 2;
        // The library sits beside the subjects, so poems and stories are one
        // tap from the home screen.
        final read = libraryReadCount(Progress.instance.readItems);
        final totalReadings = allReadings.length;
        final readLabel = read >= totalReadings && totalReadings > 0
            ? S.allReadingsDone
            : S.readCountValue(read, totalReadings);
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
          mainAxisSpacing: 18,
          crossAxisSpacing: 16,
          childAspectRatio: columns >= 3 ? 1.15 : 1,
          children: [
            for (var i = 0; i < allSubjects.length; i++)
              PopIn(
                delay: i * 0.05,
                child: _BigTile(
                  emoji: allSubjects[i].emoji,
                  title: S.subjectName(allSubjects[i]),
                  badge: '⭐ ${Progress.instance.starsFor(allSubjects[i].id)}',
                  semanticLabel:
                      '${S.subjectName(allSubjects[i])}, '
                      '${S.starsCount(Progress.instance.starsFor(allSubjects[i].id))}',
                  base: KidColors.subjectColor(allSubjects[i].id),
                  locked: !Progress.instance.isSubjectUnlocked(
                    allSubjects[i].id,
                  ),
                  onTap: () => _open(allSubjects[i]),
                ),
              ),
            PopIn(
              delay: allSubjects.length * 0.05,
              child: _BigTile(
                emoji: '📖',
                title: S.libraryTitle,
                badge: '📚 $readLabel',
                semanticLabel: '${S.libraryTitle}, $readLabel',
                base: KidColors.purple,
                locked: !Progress.instance.isLibraryUnlocked,
                onTap: _openLibrary,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _levelPicker() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // On a small phone three cards only fit when the emoji sits above
          // the words. On a tablet the wide row layout has room to breathe.
          final compact = constraints.maxWidth < 430;
          return Row(
            children: [
              for (final level in Level.values) ...[
                Expanded(
                  child: _LevelCard(
                    level: level,
                    selected: _level == level,
                    compact: compact,
                    locked:
                        level != Level.little &&
                        !Progress.instance.hasAllLevels,
                    onTap: () => _pickLevel(level),
                  ),
                ),
                if (level != Level.values.last) const SizedBox(width: 12),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Two quick, playful entry points: be the teacher, or catch a reward.
  Widget _actionRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: ChunkyButton(
              label: S.teachGuide,
              icon: Icons.school_rounded,
              color: KidColors.orange,
              expand: true,
              onTap: _openTeachGuide,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ChunkyButton(
              label: S.playPark,
              icon: Icons.sports_esports_rounded,
              color: KidColors.teal,
              expand: true,
              onTap: _openGames,
            ),
          ),
        ],
      ),
    );
  }

  /// A trophy card for the mixed Challenge round, locked until 60 stars.
  Widget _challengeCard() {
    final total = _totalStars;
    final unlocked = total >= challengeStars;
    final label = unlocked
        ? '${S.challenge}. ${S.challengeBody}'
        : '${S.challenge}. ${S.unlockMore(challengeStars - total)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Semantics(
        button: true,
        label: label,
        onTap: _openChallenge,
        child: ExcludeSemantics(
          child: Pressable(
            onTap: _openChallenge,
            scale: 0.98,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 10, 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: unlocked
                      ? KidColors.warmGradient
                      : KidColors.lockedGradient,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: KidColors.cardBorder, width: 2),
                boxShadow: KidColors.lift(
                  unlocked ? KidColors.gold : KidColors.lockedBottom,
                  depth: 4,
                ),
              ),
              child: Row(
                children: [
                  const EmojiBadge(emoji: '🏆', size: 40, emojiSize: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.challenge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: unlocked ? KidColors.ink : KidColors.inkSoft,
                          ),
                        ),
                        Text(
                          unlocked
                              ? S.challengeBody
                              : S.unlockMore(challengeStars - total),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: KidColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    unlocked
                        ? Icons.play_circle_fill_rounded
                        : Icons.lock_rounded,
                    size: 28,
                    color: unlocked ? KidColors.orange : KidColors.inkSoft,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A slim strip for today's goal, with a dot for each of the last seven
  /// days. It never scolds: a missed day is just an empty dot.
  Widget _goalCard() {
    final progress = Progress.instance;
    final done = progress.todaySessions;
    final goal = progress.dailyGoal;
    final met = progress.goalMet;
    final week = progress.weekSessions;
    final played = week.where((n) => n > 0).length;
    final label = met
        ? '${S.dailyGoalTitle}. ${S.goalMet}'
        : '${S.dailyGoalTitle}. ${S.dailyGoalProgress(done, goal)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Semantics(
        button: true,
        label: '$label. ${S.weekTicks}: $played/7.',
        onTap: _speakGoal,
        child: ExcludeSemantics(
          child: Pressable(
            onTap: _speakGoal,
            scale: 0.98,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: KidColors.cardGradient,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: met ? KidColors.okEdge : KidColors.cardBorder,
                  width: 2,
                ),
                boxShadow: KidColors.lift(
                  met ? KidColors.okEdge : KidColors.cardBorder,
                  depth: 3,
                ),
              ),
              child: Row(
                children: [
                  const EmojiBadge(emoji: '🎯', size: 34, emojiSize: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          met ? S.goalMet : S.dailyGoalProgress(done, goal),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: met ? KidColors.okInk : KidColors.ink,
                          ),
                        ),
                        Text(
                          S.dailyGoalTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: KidColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < week.length; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        _WeekDot(
                          filled: week[i] > 0,
                          today: i == week.length - 1,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A slim card that offers practice on the topics the child keeps missing.
  /// Hidden until there is something to review.
  Widget _reviewCard() {
    final count = _reviewCount;
    final body = S.reviewBody(count);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Semantics(
        button: true,
        label: '${S.reviewTitle}. $body',
        onTap: _openReview,
        child: ExcludeSemantics(
          child: Pressable(
            onTap: _openReview,
            scale: 0.98,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
              decoration: BoxDecoration(
                gradient: KidColors.tileGradient(KidColors.teal),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 2,
                ),
                boxShadow: KidColors.lift(KidColors.teal, depth: 3),
              ),
              child: Row(
                children: [
                  const EmojiBadge(emoji: '🔁', size: 34, emojiSize: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.reviewTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Opens the practice round, with the usual friendly time-up stop.
  Future<void> _openReview() async {
    await _hush();
    if (!mounted) return;
    if (_timeUp) {
      await _showTimeUpDialog();
      return;
    }
    final questions = reviewQuestions(_level);
    if (questions.isEmpty) {
      await Speech.instance.speak(S.reviewEmpty);
      return;
    }
    await Speech.instance.speak(S.reviewIntroSpeech);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          subject: reviewSubject(),
          level: _level,
          questions: questions,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
  }

  /// Speaks how today is going, so a child who cannot read still hears it.
  Future<void> _speakGoal() async {
    final progress = Progress.instance;
    if (progress.goalMet) {
      await Speech.instance.speak(S.goalMetSpeech);
      return;
    }
    final left = progress.dailyGoal - progress.todaySessions;
    await Speech.instance.speak(
      '${S.dailyGoalProgress(progress.todaySessions, progress.dailyGoal)} '
      '${left == 1 ? S.goalSpeech : S.goalKeepGoing}',
    );
  }

  Widget _timeUpBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ChunkyCard(
        color: KidColors.notice,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        depth: 4,
        child: Row(
          children: [
            const Milo(mood: BuddyMood.sleepy, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                S.timeUpBanner,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: KidColors.ink,
                ),
              ),
            ),
            TextButton(onPressed: _openGrownUps, child: Text(S.grownUps)),
          ],
        ),
      ),
    );
  }
}

/// One of the three big buttons that choose a level.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.level,
    required this.selected,
    required this.compact,
    required this.locked,
    required this.onTap,
  });

  final Level level;
  final bool selected;

  /// True on a narrow screen, where the emoji sits above the words.
  final bool compact;

  /// True when this level needs the one-time unlock. A padlock is shown and
  /// the card never names a price.
  final bool locked;
  final VoidCallback onTap;

  /// A locked card never looks picked, even if it is the saved level.
  bool get _highlight => selected && !locked;

  @override
  Widget build(BuildContext context) {
    // One TalkBack stop per button: the spoken label is read once, and the
    // emoji and text inside are not announced again.
    return Semantics(
      button: true,
      selected: _highlight,
      label: locked
          ? '${S.levelLabel(level)}, ${S.agesLine(level)}, ${S.lockedLabel}'
          : '${S.levelLabel(level)}, ${S.agesLine(level)}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: EdgeInsets.symmetric(
              vertical: compact ? 7 : 8,
              horizontal: compact ? 4 : 10,
            ),
            decoration: BoxDecoration(
              gradient: _highlight
                  ? KidColors.tileGradient(KidColors.green)
                  : locked
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.lockedGradient,
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.cardGradient,
                    ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _highlight
                    ? Colors.white.withValues(alpha: 0.55)
                    : KidColors.cardBorder,
                width: 2,
              ),
              boxShadow: _highlight
                  ? KidColors.lift(KidColors.green, depth: 5)
                  : KidColors.soft,
            ),
            // The card is wider than its words, so the Stack has to centre
            // them. Without this the default top-left alignment pinned the
            // emoji and the two lines to the left edge, about 10 dp off the
            // middle, which made the three level cards look misaligned.
            child: Stack(
              alignment: Alignment.center,
              children: [
                Opacity(
                  opacity: locked ? 0.45 : 1,
                  child: compact ? _compactRow() : _wideRow(),
                ),
                if (locked)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Icon(
                      Icons.lock_rounded,
                      size: compact ? 14 : 16,
                      color: KidColors.inkSoft,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _compactRow() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(level.emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 2),
        _name(fontSize: 14),
        _ages(fontSize: 10),
      ],
    );
  }

  Widget _wideRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(level.emoji, style: const TextStyle(fontSize: 26)),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_name(fontSize: 17), _ages(fontSize: 12)],
          ),
        ),
      ],
    );
  }

  Widget _name({required double fontSize}) {
    return Text(
      S.levelLabel(level),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: compact ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        color: _highlight ? Colors.white : KidColors.ink,
      ),
    );
  }

  Widget _ages({required double fontSize}) {
    return Text(
      S.agesLine(level),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: compact ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: _highlight
            ? Colors.white.withValues(alpha: 0.9)
            : KidColors.inkSoft,
      ),
    );
  }
}

/// A big card that looks like a glossy toy block, used for a subject or the
/// poems-and-stories library.
class _BigTile extends StatelessWidget {
  const _BigTile({
    required this.emoji,
    required this.title,
    required this.badge,
    required this.semanticLabel,
    required this.base,
    required this.locked,
    required this.onTap,
  });

  final String emoji;
  final String title;

  /// The small line under the name, such as the star count or how many
  /// readings have been finished.
  final String badge;

  /// Read once by TalkBack, so the tile is not read piece by piece.
  final String semanticLabel;
  final Color base;

  /// True when this tile needs the one-time unlock. It shows a padlock and the
  /// word "Locked", never a price, and the child is asked to fetch a grown-up.
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: locked ? '$semanticLabel, ${S.lockedLabel}' : semanticLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: locked
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.lockedGradient,
                    )
                  : KidColors.tileGradient(base),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.5),
                width: 2,
              ),
              boxShadow: KidColors.lift(
                locked ? KidColors.lockedBottom : base,
                depth: 7,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Stack(
                children: [
                  // A soft diagonal shine, like light on a plastic toy.
                  Positioned(
                    top: -60,
                    right: -26,
                    child: Transform.rotate(
                      angle: 0.5,
                      child: Container(
                        width: 54,
                        height: 220,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Flexible + FittedBox keep the tile safe on small
                        // phones and when the phone's text size is large.
                        Flexible(
                          flex: 3,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Opacity(
                              opacity: locked ? 0.45 : 1,
                              child: EmojiBadge(
                                emoji: emoji,
                                size: 60,
                                emojiSize: 34,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Flexible(
                          flex: 2,
                          child: Center(
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18,
                                height: 1.05,
                                fontWeight: FontWeight.w900,
                                color: locked
                                    ? KidColors.ink
                                    : KidColors.readableOn(base),
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    offset: const Offset(0, 1),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Flexible(
                          flex: 1,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (locked) ...[
                                      const Icon(
                                        Icons.lock_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    Text(
                                      locked ? S.lockedLabel : badge,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

/// One tiny dot for a day in the seven-day goal strip.
///
/// A filled dot means the child played that day. Today's dot has a ring, so
/// the row reads from left to right and ends on today.
class _WeekDot extends StatelessWidget {
  const _WeekDot({required this.filled, required this.today});

  final bool filled;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final dot = filled ? KidColors.green : KidColors.track;
    return Container(
      width: today ? 12 : 9,
      height: today ? 12 : 9,
      decoration: BoxDecoration(
        color: filled ? dot : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: today ? KidColors.inkSoft : dot,
          width: today ? 2 : 1.5,
        ),
      ),
    );
  }
}
