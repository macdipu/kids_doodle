// Generates the number cards 0–20 (FR-TRC-11, FR-CNT): a stroke set for
// each digit 0–9, a coloring page and a card for every number. Numbers 10–20
// have no stroke set of their own: like words, they list the digits they are
// written with (`letters`) and tracing walks those digits in order.
//
// Run from the project root: dart run tool/gen_numbers.dart
// Then: dart run tool/validate_content.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'glyph_outline.dart';

/// How each digit is written, on a 0–1 square with the baseline at 0.85
/// and the top at 0.1. Each inner list is one stroke, in drawing order.
final digits = <int, List<List<P>>>{
  0: [arc(0.5, 0.475, 0.25, 0.375, -90, -450, 32)],
  1: [
    join([
      line((0.36, 0.24), (0.52, 0.1), 3),
      line((0.52, 0.1), (0.52, 0.85), 14),
    ]),
  ],
  2: [
    join([
      arc(0.5, 0.31, 0.22, 0.21, 200, 395, 14),
      line(
        (0.5 + 0.22 * cos(395 * pi / 180), 0.31 + 0.21 * sin(395 * pi / 180)),
        (0.27, 0.85),
        8,
      ),
      line((0.27, 0.85), (0.76, 0.85), 8),
    ]),
  ],
  3: [
    join([
      arc(0.49, 0.3, 0.21, 0.2, 200, 450, 14),
      arc(0.49, 0.675, 0.23, 0.175, -90, 160, 14),
    ]),
  ],
  4: [
    join([
      line((0.6, 0.1), (0.24, 0.62), 10),
      line((0.24, 0.62), (0.8, 0.62), 8),
    ]),
    line((0.62, 0.1), (0.62, 0.85), 12),
  ],
  5: [
    join([
      line((0.33, 0.1), (0.354, 0.45), 6),
      arc(0.48, 0.63, 0.22, 0.22, -125, 140, 18),
    ]),
    line((0.33, 0.1), (0.72, 0.1), 7),
  ],
  6: [
    join([
      arc(0.6, 0.55, 0.3, 0.45, -100, -195, 10),
      arc(0.5, 0.65, 0.2, 0.2, 175, -185, 24),
    ]),
  ],
  7: [
    join([
      line((0.25, 0.1), (0.76, 0.1), 8),
      line((0.76, 0.1), (0.42, 0.85), 12),
    ]),
  ],
  8: [
    join([
      arc(0.5, 0.3, 0.2, 0.19, -30, -270, 14),
      arc(0.5, 0.67, 0.22, 0.18, -90, 270, 20),
      arc(0.5, 0.3, 0.2, 0.19, 90, -30, 6),
    ]),
  ],
  9: [
    join([
      arc(0.5, 0.32, 0.2, 0.21, -10, -370, 24),
      line(
        (0.5 + 0.2 * cos(10 * pi / 180), 0.32 - 0.21 * sin(10 * pi / 180)),
        (0.68, 0.85),
        10,
      ),
    ]),
  ],
};

/// Stroke-set JSON for digit [d].
Map<String, dynamic> strokeSet(int d) => {
  'id': 'latin_$d',
  'width': 1000,
  'height': 1000,
  'baseline': 0.85,
  'strokes': [
    for (final (i, s) in digits[d]!.indexed)
      {
        'order': i + 1,
        'points': [
          for (final (x, y) in s)
            [(x * 1000).round() / 1000, (y * 1000).round() / 1000],
        ],
      },
  ],
};

/// Half the width of a digit's line on its coloring page (0–1 units).
const half = 0.06;

/// The outline of digit [d] as closed polygons (see [strokeOutline]).
List<List<P>> digitShape(int d) => strokeOutline(digits[d]!, half);

const words = [
  'Zero',
  'One',
  'Two',
  'Three',
  'Four',
  'Five',
  'Six',
  'Seven',
  'Eight',
  'Nine',
  'Ten',
  'Eleven',
  'Twelve',
  'Thirteen',
  'Fourteen',
  'Fifteen',
  'Sixteen',
  'Seventeen',
  'Eighteen',
  'Nineteen',
  'Twenty',
];

/// Colours a number's digits take; the ground is green.
const colors = [
  '#E53935',
  '#FB8C00',
  '#FDD835',
  '#43A047',
  '#1E88E5',
  '#8E24AA',
  '#EC407A',
  '#00ACC1',
  '#6D4C41',
  '#3949AB',
];

/// Play games for numbers, in turn order; neighbouring numbers start on
/// different ones (ADR-032).
const playGames = [
  'missing_number',
  'count_drop',
  'balloon_pop',
  'bubble_count',
  'dot_to_dot',
  'feed_monster',
  'number_train',
];

void main() {
  const root = 'assets/packs/script_latin';
  const enc = JsonEncoder.withIndent('  ');
  for (var d = 0; d <= 9; d++) {
    File('$root/strokes/latin_$d.json')
        .writeAsStringSync('${jsonEncode(strokeSet(d))}\n');
  }
  for (var n = 0; n <= 20; n++) {
    final ds = '$n'.split('').map(int.parse).toList();
    // One digit fills a 900 px square; two share the width.
    final size = ds.length == 1 ? 900.0 : 560.0;
    final top = ds.length == 1 ? 20.0 : 220.0;
    final lefts = ds.length == 1 ? [62.0] : [24.0, 440.0];
    final page = {
      'id': 'page_latin_$n',
      'theme': 'numbers',
      'width': 1024,
      'height': 1024,
      'outlinePath': [
        for (final (i, d) in ds.indexed)
          svg(
            digitShape(d),
            (p) => (lefts[i] + p.$1 * size, top + p.$2 * size),
          ),
      ].join(' '),
      'regions': [
        for (final (i, d) in ds.indexed)
          {
            'id': 'r${i + 1}',
            'path': svg(
              digitShape(d),
              (p) => (lefts[i] + p.$1 * size, top + p.$2 * size),
            ),
            'targetColor': i,
            'label': 'digit',
          },
        {
          'id': 'r${ds.length + 1}',
          'path': 'M120 940 L904 940 L904 1000 L120 1000 Z',
          'targetColor': ds.length,
          'label': 'ground',
        },
      ],
      'palette': [
        for (final (i, _) in ds.indexed) colors[(n + i * 3) % colors.length],
        '#43A047',
      ],
    };
    File('$root/pages/page_latin_$n.json')
        .writeAsStringSync('${enc.convert(page)}\n');
    final card = {
      'id': 'latin_$n',
      'type': 'number',
      'script': 'latin',
      'world': 'beach123',
      'order': n + 1,
      'display': '$n',
      'numericValue': n,
      'names': {'en': 'audio/numbers/${words[n].toLowerCase()}.m4a'},
      if (n <= 9)
        'strokeSetId': 'latin_$n'
      else
        'letters': [for (final d in ds) 'latin_$d'],
      'coloringPageId': 'page_latin_$n',
      'gameIds': [
        for (var k = 0; k < playGames.length; k++)
          playGames[(n + k) % playGames.length],
      ],
    };
    File('$root/cards/latin_$n.json')
        .writeAsStringSync('${enc.convert(card)}\n');
  }
  stdout.writeln('Wrote numbers 0–20 to $root');
}
