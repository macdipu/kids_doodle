import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/palette.dart';

/// A mixed colour and the name that is spoken for it.
class MixResult {
  const MixResult(this.color, this.name);

  final Color color;
  final String name;
}

/// The mixing pot (FR-COL-08, docs/COLORING_DRAWING.md): primaries mix the
/// way children learn them, in either order.
///
/// - red + yellow = orange, blue + yellow = green, red + blue = purple,
///   red + white = pink (the kid palette's own colours)
/// - anything + black = a darker shade; anything else + white = a lighter
///   shade
/// - a colour with itself stays itself
/// - any other pair is averaged and named after the nearest kid colour
MixResult mixColors(Color a, Color b) {
  final na = _kidName(a);
  final nb = _kidName(b);
  bool pair(String x, String y) => (na == x && nb == y) || (na == y && nb == x);

  if (a == b) return MixResult(a, na ?? colorName(a));
  for (final (x, y, result) in _primaries) {
    if (pair(x, y)) return MixResult(_kid(result), result);
  }
  if (na == 'Black' || nb == 'Black') {
    final other = na == 'Black' ? b : a;
    return MixResult(
      Color.lerp(other, const Color(0xFF000000), 0.4)!,
      'Dark ${colorName(other).toLowerCase()}',
    );
  }
  if (na == 'White' || nb == 'White') {
    final other = na == 'White' ? b : a;
    return MixResult(
      Color.lerp(other, const Color(0xFFFFFFFF), 0.45)!,
      'Light ${colorName(other).toLowerCase()}',
    );
  }
  final mixed = Color.lerp(a, b, 0.5)!;
  return MixResult(mixed, colorName(mixed));
}

const _primaries = [
  ('Red', 'Yellow', 'Orange'),
  ('Blue', 'Yellow', 'Green'),
  ('Red', 'Blue', 'Purple'),
  ('Red', 'White', 'Pink'),
];

/// The kid palette name of exactly this colour, or null.
String? _kidName(Color c) {
  for (final k in kidPalette) {
    if (k.color == c) return k.name;
  }
  return null;
}

Color _kid(String name) => kidPalette.firstWhere((k) => k.name == name).color;
