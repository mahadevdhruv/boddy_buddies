import 'package:flutter/material.dart';

import '../../data/models.dart';

/// Colours that make each friend look different.
///
/// The head, the body and the limbs all read from one palette, so a new friend
/// only needs one entry here. [shade] and [light] are mixed at runtime from the
/// fur and ink, so no character needs a separate list of body colours.
@immutable
class BuddyPalette {
  const BuddyPalette({
    required this.fur,
    required this.muzzle,
    required this.ink,
    required this.nose,
    required this.cheek,
    this.accent,
  });

  final Color fur;
  final Color muzzle;
  final Color ink;
  final Color nose;
  final Color cheek;
  final Color? accent;

  /// A slightly darker fur for arms, legs and the edge of the belly.
  Color get shade => Color.lerp(fur, ink, 0.18)!;

  /// A slightly lighter fur for highlights, spots and tail tips.
  Color get light => Color.lerp(fur, Colors.white, 0.35)!;

  Color get accentColor => accent ?? nose;

  static const milo = BuddyPalette(
    fur: Color(0xFFF5C27A),
    muzzle: Color(0xFFFFF3E0),
    ink: Color(0xFF3D2B1F),
    nose: Color(0xFF3D2B1F),
    cheek: Color(0x66FF6F91),
  );

  static const lulu = BuddyPalette(
    fur: Color(0xFFF3EEFF),
    muzzle: Color(0xFFFFFFFF),
    ink: Color(0xFF5B4A66),
    nose: Color(0xFFFF8FB1),
    cheek: Color(0x77FF8FB1),
  );

  static const bao = BuddyPalette(
    fur: Color(0xFFFFFFFF),
    muzzle: Color(0xFFFFFFFF),
    ink: Color(0xFF2E2E2E),
    nose: Color(0xFF2E2E2E),
    cheek: Color(0x55FF9AA8),
  );

  static const pip = BuddyPalette(
    fur: Color(0xFF37474F),
    muzzle: Color(0xFFFFFFFF),
    ink: Color(0xFF1C262B),
    nose: Color(0xFFF57C00),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFFF57C00),
  );

  static const rosie = BuddyPalette(
    fur: Color(0xFFB0BEC5),
    muzzle: Color(0xFFECEFF1),
    ink: Color(0xFF37474F),
    nose: Color(0xFF37474F),
    cheek: Color(0x5534D399),
    accent: Color(0xFF00BFA5),
  );

  static const tiko = BuddyPalette(
    fur: Color(0xFF66BB6A),
    muzzle: Color(0xFFC8E6C9),
    ink: Color(0xFF2E4D33),
    nose: Color(0xFF2E4D33),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFF8D6E63),
  );

  static const ollie = BuddyPalette(
    fur: Color(0xFF8D6E63),
    muzzle: Color(0xFFD7CCC8),
    ink: Color(0xFF3E2723),
    nose: Color(0xFFF57C00),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFFBCAAA4),
  );

  static const kiki = BuddyPalette(
    fur: Color(0xFFA1887F),
    muzzle: Color(0xFFFFE0B2),
    ink: Color(0xFF3E2723),
    nose: Color(0xFF6D4C41),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFFFFB74D),
  );

  static const zuri = BuddyPalette(
    fur: Color(0xFFF5F5F5),
    muzzle: Color(0xFFFFFFFF),
    ink: Color(0xFF263238),
    nose: Color(0xFF37474F),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFF90A4AE),
  );

  static const fern = BuddyPalette(
    fur: Color(0xFFD7A86E),
    muzzle: Color(0xFFFFF3E0),
    ink: Color(0xFF5D4037),
    nose: Color(0xFF4E342E),
    cheek: Color(0x66FF8A80),
    accent: Color(0xFFA1887F),
  );

  static const nila = BuddyPalette(
    fur: Color(0xFF2B8CA8),
    muzzle: Color(0xFFE0F7FA),
    ink: Color(0xFF123A4A),
    nose: Color(0xFFF9A825),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFF00A884),
  );

  static const coco = BuddyPalette(
    fur: Color(0xFFE0B472),
    muzzle: Color(0xFFFFF3E0),
    ink: Color(0xFF5D4037),
    nose: Color(0xFF5D4037),
    cheek: Color(0x55FF8A80),
    accent: Color(0xFFB07A3E),
  );

  static const pixel = BuddyPalette(
    fur: Color(0xFF9AA7B4),
    muzzle: Color(0xFFFFFFFF),
    ink: Color(0xFF263238),
    nose: Color(0xFFFF8FB1),
    cheek: Color(0x77FF8FB1),
    accent: Color(0xFFFF8FB1),
  );

  static BuddyPalette of(BuddyCharacter character) => switch (character) {
    BuddyCharacter.milo => milo,
    BuddyCharacter.lulu => lulu,
    BuddyCharacter.bao => bao,
    BuddyCharacter.pip => pip,
    BuddyCharacter.rosie => rosie,
    BuddyCharacter.tiko => tiko,
    BuddyCharacter.ollie => ollie,
    BuddyCharacter.kiki => kiki,
    BuddyCharacter.zuri => zuri,
    BuddyCharacter.fern => fern,
    BuddyCharacter.nila => nila,
    BuddyCharacter.coco => coco,
    BuddyCharacter.pixel => pixel,
  };
}
