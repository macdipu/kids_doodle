import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';

/// The uppercase stroke sets lie on their coloring-page glyphs (FR-TRC-11,
/// ADR-058): mapped back onto the page with the frame of
/// `tool/gen_uppercase_fit.dart`, every point is on the letter (or within
/// `slack` of it, for the seams some glyphs have, such as Q's), and nearly
/// every point is well inside a band rather than on its edge.
void main() {
  /// Page px a point may lie off the glyph.
  const slack = 16.0;

  /// Page px from the edge that counts as well inside.
  const margin = 15.0;

  /// The generator's frame: the first region's box, inset 55 px at top and
  /// bottom, is 0.1–0.85 on the stroke square, centred at x = 0.5.
  const inset = 55.0;

  for (var c = 65; c <= 90; c++) {
    final l = String.fromCharCode(c);
    test('latin_$l strokes lie on the glyph of page_latin_$l', () {
      final page = jsonDecode(
        File('assets/packs/script_latin/pages/page_latin_$l.json')
            .readAsStringSync(),
      ) as Map<String, dynamic>;
      final regions = (page['regions'] as List).cast<Map<String, dynamic>>();
      List<Path> labelled(String label) => [
        for (final r in regions)
          if (r['label'] == label) parseSvgPath(r['path'] as String),
      ];
      final letter = labelled('letter');
      final counters = labelled('counter');
      bool on(Offset p) =>
          letter.any((r) => r.contains(p)) &&
          !counters.any((r) => r.contains(p));
      bool near(Offset p, double r) => [
        for (var k = 0; k < 16; k++)
          p + Offset.fromDirection(k * math.pi / 8, r),
      ].any(on);
      bool deep(Offset p, double r) =>
          on(p) &&
          [
            for (final f in [0.5, 1.0])
              for (var k = 0; k < 16; k++)
                p + Offset.fromDirection(k * math.pi / 8, r * f),
          ].every(on);

      final box = parseSvgPath(regions.first['path'] as String).getBounds();
      final s = 0.75 / (box.height - 2 * inset);
      Offset toPage(List<dynamic> q) => Offset(
        box.center.dx + ((q[0] as num) - 0.5) / s,
        box.top + inset + ((q[1] as num) - 0.1) / s,
      );

      final strokes =
          (jsonDecode(
                File('assets/packs/script_latin/strokes/latin_$l.json')
                    .readAsStringSync(),
              ) as Map<String, dynamic>)['strokes']
              as List;
      var all = 0;
      var inside = 0;
      for (final stroke in strokes.cast<Map<String, dynamic>>()) {
        for (final q in (stroke['points'] as List).cast<List<dynamic>>()) {
          final p = toPage(q);
          all++;
          expect(
            on(p) || near(p, slack),
            isTrue,
            reason: 'stroke ${stroke['order']} point $q is off the glyph',
          );
          if (deep(p, margin)) inside++;
        }
      }
      expect(inside / all, greaterThanOrEqualTo(0.9), reason: '$inside/$all');
    });
  }
}
