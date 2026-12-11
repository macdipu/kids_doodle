// Generates the lowercase letters a–z (FR-TRC-11, FR-CNT): a stroke set,
// a coloring page and a card for every letter. Ids are `latin_lower_a` …
// `latin_lower_z` (file systems that ignore case would mix up `latin_a`
// and `latin_A`). Each card copies its picture words, name and games from
// the matching uppercase card.
//
// Run from the project root: dart run tool/gen_lowercase.dart
// Then: dart run tool/validate_content.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'glyph_outline.dart';

/// Lines on the 0–1 square: ascenders reach [top], small letters sit
/// between [xHeight] and [base], descenders go down to [desc].
const top = 0.1;
const xHeight = 0.4;
const base = 0.85;
const desc = 0.98;

/// One piece of a stroke: its length and how to sample it with n + 1
/// points.
typedef Seg = ({double length, List<P> Function(int n) sample});

Seg ln(P a, P b) => (
  length: sqrt(pow(b.$1 - a.$1, 2) + pow(b.$2 - a.$2, 2)),
  sample: (n) => line(a, b, n),
);

Seg ar(double cx, double cy, double rx, double ry, double from, double to) {
  final pts = arc(cx, cy, rx, ry, from, to, 100);
  var len = 0.0;
  for (var i = 1; i < pts.length; i++) {
    len += sqrt(
      pow(pts[i].$1 - pts[i - 1].$1, 2) + pow(pts[i].$2 - pts[i - 1].$2, 2),
    );
  }
  return (length: len, sample: (n) => arc(cx, cy, rx, ry, from, to, n));
}

/// A stroke drawn through [segs] in order, with points about evenly
/// spaced and 12–40 of them in all.
List<P> stroke(List<Seg> segs) {
  var spacing = 0.03;
  for (var tries = 0; tries < 100; tries++) {
    final ns = [for (final s in segs) max(1, (s.length / spacing).round())];
    final count = ns.fold(1, (a, b) => a + b);
    if (count < 12) {
      spacing *= 0.9;
    } else if (count > 40) {
      spacing *= 1.1;
    } else {
      return join([for (final (i, s) in segs.indexed) s.sample(ns[i])]);
    }
  }
  throw StateError('no spacing gives 12–40 points');
}

/// A dot (the dot on i and j): one point.
List<P> dot(double x, double y) => [(x, y)];

bool isDot(List<P> s) => s.length == 1;

// Round letters share one bowl: a, d, g, q have it on the left of a stem
// on the right; b, p on the right of a stem on the left.
const double bowlY = (xHeight + base) / 2;
const double bowlRy = (base - xHeight) / 2;

/// The bowl of a, d, g, q: from upper right, round to the left and back.
List<P> leftBowl() => stroke([ar(0.47, bowlY, 0.19, bowlRy, -30, -390)]);

/// The bowl of b and p: from the stem, up and round to the right.
List<P> rightBowl() => stroke([ar(0.52, bowlY, 0.2, bowlRy, 180, 540)]);

/// The arch of h and n: from the stem, up, over and down to the base.
List<P> arch(double x0, double x1) => stroke([
  ar((x0 + x1) / 2, 0.6, (x1 - x0) / 2, 0.6 - xHeight, 180, 360),
  ln((x1, 0.6), (x1, base)),
]);

/// How each letter is written, in school print: each inner list is one
/// stroke, in the order and direction it is taught.
final letters = <String, List<List<P>>>{
  'a': [
    leftBowl(),
    stroke([ln((0.66, xHeight), (0.66, base))]),
  ],
  'b': [
    stroke([ln((0.32, top), (0.32, base))]),
    rightBowl(),
  ],
  'c': [
    stroke([ar(0.52, bowlY, 0.2, bowlRy, -40, -320)]),
  ],
  'd': [
    leftBowl(),
    stroke([ln((0.66, top), (0.66, base))]),
  ],
  'e': [
    stroke([
      ln((0.3, bowlY), (0.7, bowlY)),
      ar(0.5, bowlY, 0.2, bowlRy, 0, -320),
    ]),
  ],
  'f': [
    stroke([
      ar(0.56, 0.25, 0.13, 0.15, -20, -180),
      ln((0.43, 0.25), (0.43, base)),
    ]),
    stroke([ln((0.28, xHeight), (0.62, xHeight))]),
  ],
  'g': [
    leftBowl(),
    stroke([
      ln((0.66, xHeight), (0.66, 0.86)),
      ar(0.47, 0.86, 0.19, desc - 0.86, 0, 160),
    ]),
  ],
  'h': [
    stroke([ln((0.32, top), (0.32, base))]),
    arch(0.32, 0.68),
  ],
  'i': [
    stroke([ln((0.5, xHeight), (0.5, base))]),
    dot(0.5, 0.25),
  ],
  'j': [
    stroke([
      ln((0.58, xHeight), (0.58, 0.86)),
      ar(0.43, 0.86, 0.15, desc - 0.86, 0, 165),
    ]),
    dot(0.58, 0.25),
  ],
  'k': [
    stroke([ln((0.34, top), (0.34, base))]),
    stroke([ln((0.68, xHeight), (0.34, 0.65)), ln((0.34, 0.65), (0.7, base))]),
  ],
  'l': [
    stroke([ln((0.5, top), (0.5, base))]),
  ],
  'm': [
    stroke([ln((0.2, xHeight), (0.2, base))]),
    arch(0.2, 0.5),
    arch(0.5, 0.8),
  ],
  'n': [
    stroke([ln((0.32, xHeight), (0.32, base))]),
    arch(0.32, 0.68),
  ],
  'o': [
    stroke([ar(0.5, bowlY, 0.21, bowlRy, -90, -450)]),
  ],
  'p': [
    stroke([ln((0.32, xHeight), (0.32, desc))]),
    rightBowl(),
  ],
  'q': [
    leftBowl(),
    stroke([ln((0.66, xHeight), (0.66, desc))]),
  ],
  'r': [
    stroke([ln((0.36, xHeight), (0.36, base))]),
    stroke([ar(0.53, 0.6, 0.17, 0.6 - xHeight, 180, 315)]),
  ],
  's': [
    stroke([
      ar(0.5, 0.51, 0.15, 0.11, -25, -220),
      ln(
        (0.5 + 0.15 * cos(-220 * pi / 180), 0.51 + 0.11 * sin(-220 * pi / 180)),
        (0.5 + 0.16 * cos(-45 * pi / 180), 0.745 + 0.105 * sin(-45 * pi / 180)),
      ),
      ar(0.5, 0.745, 0.16, 0.105, -45, 160),
    ]),
  ],
  't': [
    stroke([ln((0.48, top), (0.48, base))]),
    stroke([ln((0.3, xHeight), (0.66, xHeight))]),
  ],
  'u': [
    stroke([
      ln((0.32, xHeight), (0.32, 0.65)),
      ar(0.5, 0.65, 0.18, base - 0.65, 180, 0),
      ln((0.68, 0.65), (0.68, xHeight)),
    ]),
    stroke([ln((0.68, xHeight), (0.68, base))]),
  ],
  'v': [
    stroke([
      ln((0.28, xHeight), (0.5, base)),
      ln((0.5, base), (0.72, xHeight)),
    ]),
  ],
  'w': [
    stroke([
      ln((0.18, xHeight), (0.34, base)),
      ln((0.34, base), (0.5, 0.52)),
      ln((0.5, 0.52), (0.66, base)),
      ln((0.66, base), (0.82, xHeight)),
    ]),
  ],
  'x': [
    stroke([ln((0.3, xHeight), (0.7, base))]),
    stroke([ln((0.7, xHeight), (0.3, base))]),
  ],
  'y': [
    stroke([ln((0.3, xHeight), (0.512, 0.72))]),
    stroke([ln((0.7, xHeight), (0.36, desc))]),
  ],
  'z': [
    stroke([
      ln((0.3, xHeight), (0.7, xHeight)),
      ln((0.7, xHeight), (0.3, base)),
      ln((0.3, base), (0.72, base)),
    ]),
  ],
};

String idOf(String l) => 'latin_lower_$l';

/// Stroke-set JSON for letter [l].
Map<String, dynamic> strokeSet(String l) => {
  'id': idOf(l),
  'width': 1000,
  'height': 1000,
  'baseline': base,
  'strokes': [
    for (final (i, s) in letters[l]!.indexed)
      {
        'order': i + 1,
        'points': [
          for (final (x, y) in s)
            [(x * 1000).round() / 1000, (y * 1000).round() / 1000],
        ],
        if (isDot(s)) 'isDot': true,
      },
  ],
};

/// Half the width of a letter's line on its coloring page, in page pixels.
const halfPx = 52.0;

/// Colours the letters take in turn; the ground is green.
const colors = [
  '#E53935',
  '#FB8C00',
  '#FDD835',
  '#1E88E5',
  '#8E24AA',
  '#EC407A',
  '#00ACC1',
  '#3949AB',
];

/// Coloring-page JSON for letter [l] (the [i]th letter): the letter as
/// large as fits above the ground, so small letters are not lost on the
/// page, then the ground.
Map<String, dynamic> page(String l, int i) {
  final pts = letters[l]!.expand((s) => s).toList();
  final minX = pts.map((p) => p.$1).reduce(min);
  final maxX = pts.map((p) => p.$1).reduce(max);
  final minY = pts.map((p) => p.$2).reduce(min);
  final maxY = pts.map((p) => p.$2).reduce(max);
  // Fits 40–900 px high and 60–964 px wide, line included; at most 1300
  // px per unit so round letters do not swell.
  final scale = [
    (860 - 2 * halfPx) / (maxY - minY),
    (904 - 2 * halfPx) / max(maxX - minX, 0.01),
    1300.0,
  ].reduce(min);
  final cx = (minX + maxX) / 2;
  final cy = (minY + maxY) / 2;
  final shape = svg(
    strokeOutline(letters[l]!, halfPx / scale),
    (p) => (512 + (p.$1 - cx) * scale, 470 + (p.$2 - cy) * scale),
  );
  return {
    'id': 'page_${idOf(l)}',
    'theme': 'letters',
    'width': 1024,
    'height': 1024,
    'outlinePath': shape,
    'regions': [
      {'id': 'r1', 'path': shape, 'targetColor': 0, 'label': 'letter'},
      {
        'id': 'r2',
        'path': 'M120 940 L904 940 L904 1000 L120 1000 Z',
        'targetColor': 1,
        'label': 'ground',
      },
    ],
    'palette': [colors[i % colors.length], '#43A047'],
  };
}

void main() {
  const root = 'assets/packs/script_latin';
  const enc = JsonEncoder.withIndent('  ');
  for (final (i, l) in letters.keys.indexed) {
    final id = idOf(l);
    for (final s in letters[l]!) {
      if (!isDot(s) && (s.length < 12 || s.length > 40)) {
        throw StateError('$id: a stroke has ${s.length} points');
      }
      if (s.any((p) => p.$1 < 0 || p.$1 > 1 || p.$2 < 0 || p.$2 > 1)) {
        throw StateError('$id: a point is outside 0..1');
      }
    }
    File('$root/strokes/$id.json')
        .writeAsStringSync('${jsonEncode(strokeSet(l))}\n');
    File('$root/pages/page_$id.json')
        .writeAsStringSync('${enc.convert(page(l, i))}\n');
    // Name, sound, picture words and games come from the uppercase card.
    final upper = jsonDecode(
      File('$root/cards/latin_${l.toUpperCase()}.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final card = {
      'id': id,
      'type': 'letterLower',
      'script': 'latin',
      'world': 'abcForest',
      'order': 27 + i,
      'display': l,
      if (upper['buddyAnimal'] != null) 'buddyAnimal': upper['buddyAnimal'],
      'names': upper['names'],
      if (upper['sounds'] != null) 'sounds': upper['sounds'],
      'pictureWordsByLocale': upper['pictureWordsByLocale'],
      'strokeSetId': id,
      'coloringPageId': 'page_$id',
      'gameIds': upper['gameIds'],
    };
    File('$root/cards/$id.json').writeAsStringSync('${enc.convert(card)}\n');
  }
  stdout.writeln('Wrote lowercase a–z to $root');
}
