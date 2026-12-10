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
