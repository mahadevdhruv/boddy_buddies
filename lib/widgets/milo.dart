import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress.dart';
import '../data/speech.dart';
import 'buddy/buddy_body.dart';
import 'buddy/buddy_head.dart';
import 'buddy/buddy_mood.dart';
import 'buddy/buddy_pose.dart';

export 'buddy/buddy_mood.dart';

/// The smallest size at which a full body still reads clearly.
const double _fullBodyFrom = 72;

/// Milo the puppy is the main guide. Each subject has its own friend:
/// Lulu the bunny (Maths), Bao the panda (English), Pip the penguin (Science),
/// Rosie the robot (Coding), Tiko the turtle (Reasoning), Ollie the owl
/// (General Knowledge), Kiki the monkey (Music), Zuri the zebra (Geography),
/// Fern the deer (Environment), Nila the peacock (Culture), Coco the camel
/// (History) and Pixel the cat (Computers).
///
/// Every friend is a whole character: it breathes, blinks, pops up when it
/// arrives, hops when it is happy and moves its mouth while its own voice is
/// playing. Everything is drawn with a [CustomPainter] and built-in animation,
/// so the app stays offline and needs no extra package.
class Buddy extends StatefulWidget {
  const Buddy({
    super.key,
    this.character = BuddyCharacter.milo,
    this.mood = BuddyMood.happy,
    this.size = 160,
    this.outfit = MiloOutfit.none,
    this.body = BuddyBody.auto,
  });

  final BuddyCharacter character;
  final BuddyMood mood;

  /// The width of the friend. A full body is [buddyAspect] times taller.
  final double size;

  /// Outfits are Milo's reward for collecting stars. Other friends ignore it.
  final MiloOutfit outfit;

  final BuddyBody body;

  @override
  State<Buddy> createState() => _BuddyState();
}

class _BuddyState extends State<Buddy> with TickerProviderStateMixin {
  /// A slow breathing loop. It also carries the blink and the tail sway, so a
  /// whole idle friend costs one controller.
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  /// The pop-up entrance, played once when the friend arrives.
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The mouth flap, played only while this friend is the one talking.
  late final AnimationController _talk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  /// A celebration hop when the mood becomes cheerful.
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  bool _talking = false;

  bool get _isFull =>
      widget.body == BuddyBody.full ||
      (widget.body == BuddyBody.auto && widget.size >= _fullBodyFrom);

  @override
  void initState() {
    super.initState();
    Speech.instance.speakingAs.addListener(_onSpeechChanged);
    _talking = Speech.instance.speakingAs.value == widget.character;
    if (_talking) _talk.repeat();
    _followComfortSetting(replayEntrance: true);
  }

  @override
  void didUpdateWidget(Buddy oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.character != widget.character) {
      _talking = Speech.instance.speakingAs.value == widget.character;
      if (_talking) {
        _talk.repeat();
      } else {
        _talk.stop();
        _talk.value = 0;
      }
    }
    // A grown-up can turn calm animations on while a friend is on screen.
    _followComfortSetting(
      replayEntrance: oldWidget.character != widget.character,
    );
    if (oldWidget.mood != widget.mood && _isCheerful(widget.mood)) {
      if (!Progress.instance.motionReduced) _hop.forward(from: 0);
    }
  }

  /// A wrong answer is never celebrated, so only a happy moment hops.
  static bool _isCheerful(BuddyMood mood) =>
      mood == BuddyMood.cheering || mood == BuddyMood.proud;

  /// Calm mode stops the breathing, the entrance and the hops. The face still
  /// changes with the mood, and the mouth still moves a little while the friend
  /// speaks, so the child can tell who is talking.
  void _followComfortSetting({bool replayEntrance = false}) {
    if (Progress.instance.motionReduced) {
      _idle.stop();
      _entrance.value = 1;
      _hop.value = 0;
      return;
    }
    if (!_idle.isAnimating) _idle.repeat();
    if (replayEntrance || _entrance.value == 0) {
      _entrance.forward(from: 0);
    }
  }

  /// Starts or stops the mouth flap when the shared voice changes hands.
  void _onSpeechChanged() {
    final talking = Speech.instance.speakingAs.value == widget.character;
    if (talking == _talking) return;
    _talking = talking;
    if (talking) {
      _talk.repeat();
    } else {
      _talk.stop();
      _talk.value = 0;
    }
  }

  @override
  void dispose() {
    Speech.instance.speakingAs.removeListener(_onSpeechChanged);
    _idle.dispose();
    _entrance.dispose();
    _talk.dispose();
    _hop.dispose();
    super.dispose();
  }

  /// The blink is a short pulse once per breathing loop.
  double _blinkAt(double t) {
    final distance = (t - 0.72).abs();
    if (distance > 0.03) return 0;
    return 1 - distance / 0.03;
  }

  BuddyPose _pose() {
    final calm = Progress.instance.motionReduced;
    final t = _idle.value;
    final wave = math.sin(t * math.pi * 2);
    final talking = _talking;
    final mouth = talking
        ? (0.5 + 0.5 * math.sin(_talk.value * math.pi * 2)) *
              (calm ? 0.35 : 1.0)
        : 0.0;
    final entrance = calm ? 1.0 : _entrance.value;
    return BuddyPose(
      bob: calm ? 0 : (wave + 1) / 2,
      hop: calm || !_hop.isAnimating ? 0 : math.sin(_hop.value * math.pi),
      lean: calm ? 0 : wave * 0.010,
      headTilt: calm
          ? 0
          : wave * 0.02 + (widget.mood == BuddyMood.thinking ? -0.06 : 0),
      headNod: calm || !talking
          ? 0
          : math.sin(_talk.value * math.pi * 2) * 0.25,
      mouthOpen: mouth,
      blink: calm ? 0 : _blinkAt(t),
      tailWag: calm ? 0 : math.sin(t * math.pi * 4),
      step: calm ? 0 : wave * 0.2,
      talking: talking,
      talkPhase: _talk.value,
      entrance: entrance,
      opacity: calm ? 1 : (entrance * 3).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.size;
    final height = _isFull ? width * buddyAspect : width;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: AnimatedBuilder(
          animation: Listenable.merge([_idle, _entrance, _talk, _hop]),
          builder: (context, _) {
            final pose = _pose();
            final rise = Progress.instance.motionReduced
                ? 0.0
                : (1 - Curves.easeOutBack.transform(pose.entrance)) * 0.10;
            final scale = Progress.instance.motionReduced
                ? 1.0
                : 0.9 + 0.1 * Curves.easeOut.transform(pose.entrance);
            return Opacity(
              opacity: pose.opacity,
              child: Transform.translate(
                offset: Offset(
                  0,
                  (rise - pose.bob * 0.012 - pose.hop * 0.05) * width,
                ),
                child: Transform.rotate(
                  angle: pose.lean,
                  alignment: Alignment.bottomCenter,
                  child: Transform.scale(
                    scale: scale,
                    alignment: Alignment.bottomCenter,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: Size(width, height),
                        painter: _isFull
                            ? BuddyBodyPainter(
                                character: widget.character,
                                mood: widget.mood,
                                outfit: widget.outfit,
                                pose: pose,
                              )
                            : BuddyHeadPainter(
                                character: widget.character,
                                mood: widget.mood,
                                outfit: widget.outfit,
                                pose: pose,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Milo on his own, used on the home screen and in the grown-ups area.
class Milo extends StatelessWidget {
  const Milo({
    super.key,
    this.mood = BuddyMood.happy,
    this.size = 160,
    this.outfit = MiloOutfit.none,
    this.body = BuddyBody.auto,
  });

  final BuddyMood mood;
  final double size;
  final MiloOutfit outfit;
  final BuddyBody body;

  @override
  Widget build(BuildContext context) => Buddy(
    character: BuddyCharacter.milo,
    mood: mood,
    size: size,
    outfit: outfit,
    body: body,
  );
}
