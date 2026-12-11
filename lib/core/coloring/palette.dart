import 'dart:ui';

class PaletteColor {
  const PaletteColor(this.name, this.color);

  /// Spoken when the child picks it (FR-COL-07).
  final String name;
  final Color color;
}

/// The 12 painting colours. Rainbow and glitter fills come later.
const kidPalette = <PaletteColor>[
  PaletteColor('Red', Color(0xFFE53935)),
  PaletteColor('Orange', Color(0xFFFB8C00)),
  PaletteColor('Yellow', Color(0xFFFDD835)),
  PaletteColor('Green', Color(0xFF43A047)),
  PaletteColor('Blue', Color(0xFF1E88E5)),
  PaletteColor('Purple', Color(0xFF8E24AA)),
  PaletteColor('Pink', Color(0xFFF48FB1)),
  PaletteColor('Brown', Color(0xFF795548)),
  PaletteColor('Black', Color(0xFF212121)),
  PaletteColor('White', Color(0xFFFFFFFF)),
  PaletteColor('Sky blue', Color(0xFF81D4FA)),
  PaletteColor('Lime', Color(0xFFC0CA33)),
];

/// The spoken name for any colour: the nearest [kidPalette] colour's name
/// (a page palette may use a shade the kid palette lacks).
String colorName(Color c) {
  double d(Color k) =>
      (k.r - c.r) * (k.r - c.r) +
      (k.g - c.g) * (k.g - c.g) +
      (k.b - c.b) * (k.b - c.b);
  return kidPalette.reduce((a, b) => d(a.color) <= d(b.color) ? a : b).name;
}

/// Parses `#RRGGBB` (page palettes); null if malformed.
Color? parseHexColor(String hex) {
  if (!RegExp(r'^#[0-9A-Fa-f]{6}$').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
}
