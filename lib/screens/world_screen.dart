import 'package:flutter/material.dart';

import '../data/badges.dart';
import '../data/festivals.dart';
import '../data/island_stories.dart';
import '../data/models.dart';
import '../data/progress.dart';
import '../data/seasons.dart';
import '../data/sounds.dart';
import '../data/speech.dart';
import '../data/stickers.dart';
import '../data/strings.dart';
import '../data/subjects.dart';
import '../theme/kid_theme.dart';
import '../widgets/buddy_picker.dart';
import '../widgets/chunky.dart';
import '../widgets/kid_scaffold.dart';
import '../widgets/milo.dart';
import '../widgets/scene_background.dart';
import 'festival_screen.dart';
import 'fruit_game_screen.dart';
import 'maths_hub_screen.dart';
import 'reader_screen.dart';
import 'season_screen.dart';
import 'session_screen.dart';
import 'teach_guide_screen.dart';

/// "Milo's World": a map of islands that open as the child earns stars, plus
/// the sticker book, Milo's outfits and the guide picker.
class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key});

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen> {
  /// True when this island is inside the free tier, or everything was bought.
  /// The free island count lives in [Progress], never in this screen.
  bool _islandIsOpen(Island island) =>
      Progress.instance.isIslandUnlocked(allIslands.indexOf(island));

  /// A child tapped an island outside the free tier. The guide asks for a
  /// grown-up and no price is ever shown.
  Future<void> _askAGrownUp() async {
    await Speech.instance.speak(S.askAGrownUp);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.askAGrownUp)));
  }

  Future<void> _open(Island island) async {
    final subject = island.subject;
    if (subject == null) return;
    if (!_islandIsOpen(island)) {
      await _askAGrownUp();
      return;
    }
    final total = Progress.instance.totalStars(allSubjects.map((s) => s.id));

    if (total < island.requiredStars) {
      await Speech.instance.speak(S.unlockMore(island.requiredStars - total));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.unlockMore(island.requiredStars - total))),
      );
      return;
    }

    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => subject.id == 'maths'
            ? MathsHubScreen(level: Progress.instance.level)
            : SessionScreen(subject: subject, level: Progress.instance.level),
      ),
    );
    if (!mounted) return;
    setState(() {}); // stars may have changed
  }

  /// Opens the short story that belongs to an island.
  ///
  /// The story uses the same reader as the library. It is a second, gentler door
  /// on the map: the island card itself still opens the subject session.
  Future<void> _openEpisode(Island island) async {
    final episode = episodeForIsland(island.id);
    if (episode == null) return;
    if (!_islandIsOpen(island)) {
      await _askAGrownUp();
      return;
    }
    final total = Progress.instance.totalStars(allSubjects.map((s) => s.id));
    if (total < island.requiredStars) {
      // Locked: say how many stars are still needed, like the card does.
      await _open(island);
      return;
    }
    await Speech.instance.stop();
    if (!mounted || await _timeIsUp()) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          readings: [episode.reading],
          index: 0,
          badgeLabel: S.islandStoryLabel,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {}); // the story may have been finished
  }

  /// Opens the festival pack for the festival that is close today.
  Future<void> _openFestival(Festival festival) async {
    await Speech.instance.stop();
    if (!mounted || await _timeIsUp()) return;
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => FestivalScreen(festival: festival)),
    );
    if (!mounted) return;
    setState(() {});
  }

  /// Opens the season screen: a bonus quiz and screen-free home ideas.
  Future<void> _openSeason() async {
    if (Progress.instance.timeIsUp) {
      await Speech.instance.speak(S.timeUpSpeech);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(S.timeUpBanner)));
      return;
    }
    await Speech.instance.stop();
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SeasonScreen()));
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _changeGuide() async {
    final buddy = await showBuddyPicker(context);
    if (buddy == null) return;
    await Progress.instance.setHomeBuddy(buddy);
    if (!mounted) return;
    setState(() {});
  }

  /// Both play activities respect the daily time limit set by a grown-up.
  Future<bool> _timeIsUp() async {
    if (!Progress.instance.timeIsUp) return false;
    await Speech.instance.speak(S.timeUpSpeech);
    if (!mounted) return true;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.timeUpBanner)));
    return true;
  }

  Future<void> _openTeachGuide() async {
    await Speech.instance.stop();
    if (!mounted || await _timeIsUp()) return;
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const TeachGuideScreen()));
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _openFruitGame() async {
    await Speech.instance.stop();
    if (!mounted || await _timeIsUp()) return;
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FruitGameScreen()));
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _wear(MiloOutfit outfit) async {
    await Progress.instance.setMiloOutfit(outfit);
    Sounds.instance.pop();
    if (!mounted) return;
    setState(() {});
    await Speech.instance.speak(S.outfitName(outfit));
  }

  @override
  Widget build(BuildContext context) {
    final total = Progress.instance.totalStars(allSubjects.map((s) => s.id));
    final next = nextLockedIsland(total);
    final stickers = Progress.instance.stickerCount.clamp(
      0,
      allStickers.length,
    );

    return KidScaffold(
      title: S.worldTitle,
      mood: SceneMood.ocean,
      maxWidth: 900,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _starCard(total, next),
          const SizedBox(height: 10),
          _badgeCard(),
          const SizedBox(height: 14),
          _festivalCard(),
          _seasonCard(),
          const SizedBox(height: 18),
          for (var i = 0; i < allIslands.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PopIn(
                delay: (i * 0.04).clamp(0.0, 0.4),
                child: _islandCard(
                  island: allIslands[i],
                  index: i,
                  total: total,
                  alignEnd: i.isOdd,
                ),
              ),
            ),
          const SizedBox(height: 8),
          KidSectionTitle(
            text: S.playWithMilo,
            emoji: '🎈',
            color: KidColors.teal,
          ),
          _playCard(),
          const SizedBox(height: 20),
          KidSectionTitle(
            text: S.outfitsTitle,
            emoji: '👑',
            color: KidColors.orange,
          ),
          _outfitSection(total),
          const SizedBox(height: 20),
          KidSectionTitle(
            text: S.stickerBook,
            emoji: '✨',
            color: KidColors.purple,
          ),
          Text(
            S.stickersEarned(stickers, allStickers.length),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
          const SizedBox(height: 10),
          _stickerGrid(
            stickers: allStickers.take(stickersPerPage).toList(),
            earned: stickers,
          ),
          const SizedBox(height: 14),
          if (stickers < stickersPerPage)
            Text(
              S.pageTwoHint,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: KidColors.inkSoft,
              ),
            )
          else ...[
            KidSectionTitle(
              text: S.stickerBookPage2,
              emoji: '📖',
              color: KidColors.purple,
            ),
            const SizedBox(height: 10),
            _stickerGrid(
              stickers: allStickers
                  .skip(stickersPerPage)
                  .take(stickersOnPageTwo)
                  .toList(),
              earned: (stickers - stickersPerPage).clamp(0, stickersOnPageTwo),
            ),
            const SizedBox(height: 14),
            if (stickers < stickersPerPage + stickersOnPageTwo)
              Text(
                S.pageThreeHint,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: KidColors.inkSoft,
                ),
              )
            else ...[
              KidSectionTitle(
                text: S.stickerBookPage3,
                emoji: '📖',
                color: KidColors.purple,
              ),
              const SizedBox(height: 10),
              _stickerGrid(
                stickers: allStickers
                    .skip(stickersPerPage + stickersOnPageTwo)
                    .toList(),
                earned: (stickers - stickersPerPage - stickersOnPageTwo).clamp(
                  0,
                  stickersOnPageThree,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _badgeCard() {
    final badges = earnedBadges();
    if (badges.isEmpty) return const SizedBox.shrink();
    return ChunkyCard(
      color: KidColors.card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.badgesTitle,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: KidColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final badge in badges)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: KidColors.notice,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: KidColors.panelEdge, width: 1.5),
                  ),
                  child: Text(
                    '${badge.emoji} ${S.badgeTitle(badge.id)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: KidColors.warmInk,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _starCard(int total, Island? next) {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      child: Column(
        children: [
          Row(
            children: [
              const EmojiBadge(emoji: '⭐', size: 46, emojiSize: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  S.starsCount(total),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: KidColors.ink,
                  ),
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _changeGuide,
              icon: const Icon(Icons.pets_rounded, size: 20),
              label: Text(S.changeGuide),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            next == null
                ? S.worldBody
                : S.unlockMore(next.requiredStars - total),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: KidColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }

  /// A festival card, shown only in the days around a festival.
  ///
  /// It sits above the season card, so a child sees the lamps and sweets first
  /// while they are still out. When no festival is close it takes no space.
  Widget _festivalCard() {
    final festival = activeFestival();
    if (festival == null) return const SizedBox.shrink();
    final name = festival.name(S.language);
    final line = festival.line(S.language);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '${S.festivalTitle}. $name. $line',
        onTap: () => _openFestival(festival),
        child: ExcludeSemantics(
          child: Pressable(
            onTap: () => _openFestival(festival),
            scale: 0.98,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: KidColors.cardGradient,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: festival.color, width: 2),
                boxShadow: KidColors.lift(festival.color, depth: 5),
              ),
              child: Row(
                children: [
                  EmojiBadge(
                    emoji: festival.emoji,
                    size: 54,
                    emojiSize: 28,
                    background: festival.color.withValues(alpha: 0.18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          S.festivalTitle,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: KidColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: KidColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          line,
                          maxLines: 2,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.25,
                            fontWeight: FontWeight.w600,
                            color: KidColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: festival.color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.celebration_rounded,
                      size: 26,
                      color: festival.color,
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

  /// A small "this season" card, right under the stars, so a child can find
  /// today's quiz and home ideas without hunting through the map.
  Widget _seasonCard() {
    final info = seasonInfo(Season.now);
    final name = info.name(S.language);
    final line = info.line(S.language);
    return Semantics(
      button: true,
      label: '${S.seasonTitle}. $name. $line',
      onTap: _openSeason,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: _openSeason,
          scale: 0.98,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: KidColors.cardGradient,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: KidColors.cardBorder, width: 2),
              boxShadow: KidColors.lift(KidColors.okEdge, depth: 5),
            ),
            child: Row(
              children: [
                EmojiBadge(
                  emoji: info.emoji,
                  size: 54,
                  emojiSize: 28,
                  background: info.color.withValues(alpha: 0.18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.seasonTitle,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: KidColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: KidColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        line,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                          color: KidColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: info.color.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 26,
                    color: KidColors.readableOn(KidColors.card),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _playCard() {
    return ChunkyCard(
      color: KidColors.card,
      padding: const EdgeInsets.all(14),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          ChunkyButton(
            label: S.teachGuide,
            icon: Icons.school_rounded,
            color: KidColors.orange,
            onTap: _openTeachGuide,
          ),
          ChunkyButton(
            label: S.fruitGameTitle,
            icon: Icons.sports_esports_rounded,
            color: KidColors.teal,
            onTap: _openFruitGame,
          ),
        ],
      ),
    );
  }

  /// Outfits are earned with stars and never bought. Locked ones are still
  /// shown, so the child can see what to collect next.
  Widget _outfitSection(int total) {
    final wearing = Progress.instance.miloOutfit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.outfitsBody,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: KidColors.inkSoft,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 14,
          alignment: WrapAlignment.center,
          children: [
            for (final outfit in MiloOutfit.values)
              _OutfitCard(
                outfit: outfit,
                unlocked: total >= outfit.requiredStars,
                wearing: wearing == outfit,
                starsLeft: outfit.requiredStars - total,
                onWear: () => _wear(outfit),
              ),
          ],
        ),
      ],
    );
  }

  Widget _islandCard({
    required Island island,
    required int index,
    required int total,
    required bool alignEnd,
  }) {
    final purchaseOpen = Progress.instance.isIslandUnlocked(index);
    final unlocked = purchaseOpen && total >= island.requiredStars;
    final name = S.islandName(island);
    final episode = episodeForIsland(island.id);

    return Align(
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.94,
        child: Semantics(
          container: true,
          button: true,
          label: unlocked
              ? '$name, ${S.unlocked}'
              : !purchaseOpen
              ? '$name, ${S.lockedLabel}. ${S.askAGrownUp}'
              : '$name, ${S.locked}, '
                    '${S.unlockMore(island.requiredStars - total)}',
          onTap: () => _open(island),
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Pressable(
                  onTap: () => _open(island),
                  scale: 0.98,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: unlocked
                          ? LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: KidColors.cardGradient,
                            )
                          : LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: KidColors.lockedGradient,
                            ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: KidColors.cardBorder, width: 2),
                      boxShadow: KidColors.lift(
                        unlocked ? KidColors.okEdge : KidColors.lockedBottom,
                        depth: 5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: unlocked
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      KidColors.grassLight,
                                      KidColors.grass,
                                    ],
                                  )
                                : LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: KidColors.lockedGradient,
                                  ),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: KidColors.cardBorder,
                              width: 2,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x26000000),
                                offset: Offset(0, 4),
                                blurRadius: 8,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              island.emoji,
                              style: TextStyle(
                                fontSize: 27,
                                color: unlocked ? null : Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: unlocked
                                      ? KidColors.ink
                                      : KidColors.inkSoft,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                unlocked
                                    ? '⭐ ${island.requiredStars}+'
                                    : !purchaseOpen
                                    ? S.lockedLabel
                                    : S.unlockMore(
                                        island.requiredStars - total,
                                      ),
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: unlocked
                                      ? KidColors.green
                                      : KidColors.inkSoft,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Room for the story button, which is painted on top so
                        // it keeps its own TalkBack label.
                        if (unlocked && episode != null)
                          const SizedBox(width: 44),
                        const SizedBox(width: 6),
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? KidColors.teal.withValues(alpha: 0.12)
                                : KidColors.ink.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            unlocked
                                ? Icons.play_circle_fill_rounded
                                : Icons.lock_rounded,
                            size: 30,
                            color: unlocked
                                ? KidColors.teal
                                : KidColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (unlocked && episode != null)
                Positioned(
                  right: 60,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Semantics(
                      container: true,
                      button: true,
                      label:
                          '${S.islandStoryLabel}. '
                          '${episode.reading.title(S.language)}',
                      onTap: () => _openEpisode(island),
                      child: ExcludeSemantics(
                        child: Pressable(
                          onTap: () => _openEpisode(island),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: KidColors.purple.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: KidColors.purple.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.menu_book_rounded,
                              size: 20,
                              color: KidColors.purple,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stickerGrid({required List<Sticker> stickers, required int earned}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? 8 : 4;
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            for (var i = 0; i < stickers.length; i++)
              Semantics(
                label: i < earned ? stickers[i].name : S.locked,
                excludeSemantics: true,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: i < earned
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: KidColors.warmGradient,
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: KidColors.lockedGradient,
                          ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: i < earned
                          ? KidColors.cardBorder
                          : KidColors.cardBorder.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    boxShadow: i < earned
                        ? [
                            BoxShadow(
                              color: KidColors.panelEdge.withValues(
                                alpha: 0.35,
                              ),
                              offset: const Offset(0, 4),
                              blurRadius: 8,
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      i < earned ? stickers[i].emoji : '❔',
                      style: TextStyle(
                        fontSize: i < earned ? 30 : 24,
                        color: i < earned ? null : KidColors.inkSoft,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One outfit card. A locked outfit still shows Milo wearing it, so the child
/// can see what the next stars will unlock.
class _OutfitCard extends StatelessWidget {
  const _OutfitCard({
    required this.outfit,
    required this.unlocked,
    required this.wearing,
    required this.starsLeft,
    required this.onWear,
  });

  final MiloOutfit outfit;
  final bool unlocked;
  final bool wearing;
  final int starsLeft;
  final VoidCallback onWear;

  @override
  Widget build(BuildContext context) {
    final name = S.outfitName(outfit);
    final status = !unlocked
        ? S.unlockMore(starsLeft)
        : wearing
        ? S.outfitWearing
        : S.outfitWear;

    final rim = wearing
        ? KidColors.green
        : unlocked
        ? KidColors.gold
        : KidColors.lockedBottom;

    return Semantics(
      button: unlocked && !wearing,
      label: '$name, $status',
      onTap: unlocked && !wearing ? onWear : null,
      child: ExcludeSemantics(
        // The whole card is the tap target: a child should not have to find
        // the small "Wear" label to try an outfit on.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: unlocked && !wearing ? onWear : null,
          child: Container(
            width: 152,
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
            decoration: BoxDecoration(
              gradient: unlocked
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.cardGradient,
                    )
                  : LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: KidColors.lockedGradient,
                    ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: rim, width: wearing ? 3 : 2),
              boxShadow: KidColors.lift(rim, depth: 4),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 94,
                  height: 94,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        KidColors.card,
                        (unlocked ? KidColors.gold : KidColors.inkSoft)
                            .withValues(alpha: 0.16),
                      ],
                    ),
                  ),
                  child: Opacity(
                    opacity: unlocked ? 1 : 0.5,
                    child: Center(child: Buddy(size: 72, outfit: outfit)),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: KidColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                if (!unlocked)
                  Text(
                    S.unlockMore(starsLeft),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: KidColors.inkSoft,
                    ),
                  )
                else if (wearing)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: KidColors.green,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          S.outfitWearing,
                          style: TextStyle(
                            fontSize: 12,
                            color: KidColors.okInk,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  TextButton(onPressed: onWear, child: Text(S.outfitWear)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
