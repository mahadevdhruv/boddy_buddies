import 'package:flutter/foundation.dart';

/// The moving parts of a full-body friend for one frame.
///
/// The widget works out one of these from its animation controllers and the
/// painter draws from it. Keeping the whole pose in one small value object
/// means the painter can tell in `shouldRepaint` whether anything moved.
@immutable
class BuddyPose {
  const BuddyPose({
    this.bob = 0,
    this.hop = 0,
    this.lean = 0,
    this.headTilt = 0,
    this.headNod = 0,
    this.mouthOpen = 0,
    this.blink = 0,
    this.tailWag = 0,
    this.step = 0,
    this.talking = false,
    this.talkPhase = 0,
    this.entrance = 1,
    this.opacity = 1,
  });

  /// Breathing lift, 0 to 1.
  final double bob;

  /// A celebration hop, 0 to 1.
  final double hop;

  /// A tiny sway of the whole body, in radians around the feet.
  final double lean;

  /// A tilt of the head, in radians around the neck.
  final double headTilt;

  /// A nod, -1 to 1, in hundredths of the friend's width.
  final double headNod;

  /// How open the mouth is, 0 (closed) to 1 (wide).
  final double mouthOpen;

  /// How closed the eyes are, 0 (open) to 1 (shut).
  final double blink;

  /// A side-to-side tail swing, -1 to 1.
  final double tailWag;

  /// A walking weight shift, -1 to 1.
  final double step;

  /// True while this friend's own voice is playing.
  final bool talking;

  /// Where the mouth flap is in its cycle, 0 to 1.
  final double talkPhase;

  /// The pop-up entrance, 0 (still hidden) to 1 (in place).
  final double entrance;

  /// Fades the friend in as it rises.
  final double opacity;

  static const still = BuddyPose();

  @override
  bool operator ==(Object other) =>
      other is BuddyPose &&
      other.bob == bob &&
      other.hop == hop &&
      other.lean == lean &&
      other.headTilt == headTilt &&
      other.headNod == headNod &&
      other.mouthOpen == mouthOpen &&
      other.blink == blink &&
      other.tailWag == tailWag &&
      other.step == step &&
      other.talking == talking &&
      other.talkPhase == talkPhase &&
      other.entrance == entrance &&
      other.opacity == opacity;

  @override
  int get hashCode => Object.hash(
    bob,
    hop,
    lean,
    headTilt,
    headNod,
    mouthOpen,
    blink,
    tailWag,
    step,
    talking,
    talkPhase,
    entrance,
    opacity,
  );
}
