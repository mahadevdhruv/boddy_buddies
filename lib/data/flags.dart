import 'dart:ui';

/// How a flag's bands are laid out.
enum FlagLayout { horizontal, vertical }

/// A simple shape in the middle of a flag.
///
/// Only shapes that a young child can recognise are used: a plain circle (the
/// sun or a round emblem), the spokes of India's chakra, and a five-point star.
enum FlagEmblem { none, circle, chakra, star }

/// One country in Flag Match.
///
/// Flags are drawn from bands and a small emblem instead of being loaded as
/// pictures. That keeps the game offline, tiny and crisp at any size, and it
/// avoids emoji flags, which many Android phones show as two letters.
class FlagCountry {
  const FlagCountry({
    required this.id,
    required this.layout,
    required this.colours,
    this.emblem = FlagEmblem.none,
    this.emblemColour = const Color(0xFF000000),
    this.emblemOffset = Offset.zero,
  });

  /// Stable id, also used to look up the translated country name.
  final String id;

  final FlagLayout layout;

  /// The bands, in drawing order. A single colour is a plain field.
  final List<Color> colours;

  final FlagEmblem emblem;
  final Color emblemColour;

  /// Shifts the emblem away from the middle, as a fraction of the flag's
  /// width and height. Used for Bangladesh's sun, which sits a little left.
  final Offset emblemOffset;
}

const Color _saffron = Color(0xFFFF9933);
const Color _indiaGreen = Color(0xFF138808);
const Color _navy = Color(0xFF000080);
const Color _white = Color(0xFFFFFFFF);
const Color _red = Color(0xFFD3202A);
const Color _green = Color(0xFF007A3D);
const Color _frenchBlue = Color(0xFF0055A4);
const Color _frenchRed = Color(0xFFEF4135);
const Color _italyGreen = Color(0xFF008C45);
const Color _italyRed = Color(0xFFCD212A);
const Color _black = Color(0xFF111111);
const Color _gold = Color(0xFFFCD116);
const Color _orange = Color(0xFFFF8833);

/// Twelve flags whose bands and emblems are easy to tell apart. They are
/// deliberately different from one another so a wrong tap is never a guess
/// between two nearly identical flags.
const List<FlagCountry> allFlagCountries = [
  FlagCountry(
    id: 'india',
    layout: FlagLayout.horizontal,
    colours: [_saffron, _white, _indiaGreen],
    emblem: FlagEmblem.chakra,
    emblemColour: _navy,
  ),
  FlagCountry(
    id: 'france',
    layout: FlagLayout.vertical,
    colours: [_frenchBlue, _white, _frenchRed],
  ),
  FlagCountry(
    id: 'italy',
    layout: FlagLayout.vertical,
    colours: [_italyGreen, _white, _italyRed],
  ),
  FlagCountry(
    id: 'germany',
    layout: FlagLayout.horizontal,
    colours: [_black, _red, _gold],
  ),
  FlagCountry(
    id: 'japan',
    layout: FlagLayout.horizontal,
    colours: [_white],
    emblem: FlagEmblem.circle,
    emblemColour: _red,
  ),
  FlagCountry(
    id: 'bangladesh',
    layout: FlagLayout.horizontal,
    colours: [_green],
    emblem: FlagEmblem.circle,
    emblemColour: _red,
    emblemOffset: Offset(-0.06, 0),
  ),
  FlagCountry(
    id: 'indonesia',
    layout: FlagLayout.horizontal,
    colours: [_red, _white],
  ),
  FlagCountry(
    id: 'poland',
    layout: FlagLayout.horizontal,
    colours: [_white, _red],
  ),
  FlagCountry(
    id: 'netherlands',
    layout: FlagLayout.horizontal,
    colours: [_red, _white, _frenchBlue],
  ),
  FlagCountry(
    id: 'ireland',
    layout: FlagLayout.vertical,
    colours: [_green, _white, _orange],
  ),
  FlagCountry(
    id: 'nigeria',
    layout: FlagLayout.vertical,
    colours: [_green, _white, _green],
  ),
  FlagCountry(
    id: 'ghana',
    layout: FlagLayout.horizontal,
    colours: [_red, _gold, _green],
    emblem: FlagEmblem.star,
    emblemColour: _black,
  ),
];

/// The country with this id, or null when the id is unknown.
FlagCountry? flagCountryFor(String id) {
  for (final country in allFlagCountries) {
    if (country.id == id) return country;
  }
  return null;
}
