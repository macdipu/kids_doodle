import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/mixing.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';

Color kid(String name) => kidPalette.firstWhere((k) => k.name == name).color;

void main() {
  test('primaries mix correctly in either order (FR-COL-08)', () {
    for (final (a, b, want) in [
      ('Red', 'Yellow', 'Orange'),
      ('Blue', 'Yellow', 'Green'),
      ('Red', 'Blue', 'Purple'),
      ('Red', 'White', 'Pink'),
    ]) {
      for (final (x, y) in [(a, b), (b, a)]) {
        final m = mixColors(kid(x), kid(y));
        expect(m.name, want, reason: '$x + $y');
        expect(m.color, kid(want), reason: '$x + $y');
      }
    }
  });

  test('black darkens, white lightens', () {
    final dark = mixColors(kid('Blue'), kid('Black'));
    expect(dark.name, 'Dark blue');
    expect(
      dark.color.computeLuminance(),
      lessThan(kid('Blue').computeLuminance()),
    );
    final light = mixColors(kid('White'), kid('Green'));
    expect(light.name, 'Light green');
    expect(
      light.color.computeLuminance(),
      greaterThan(kid('Green').computeLuminance()),
    );
    // Red + white is pink, not light red.
    expect(mixColors(kid('Red'), kid('White')).name, 'Pink');
  });

  test('same colour stays; other pairs average and get a name', () {
    expect(mixColors(kid('Lime'), kid('Lime')).color, kid('Lime'));
    final m = mixColors(kid('Orange'), kid('Pink'));
    expect(m.color, Color.lerp(kid('Orange'), kid('Pink'), 0.5));
    expect(kidPalette.map((k) => k.name), contains(m.name));
  });
}
