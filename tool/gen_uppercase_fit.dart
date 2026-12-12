// Fits the uppercase stroke sets A–Z to the letter glyphs of their coloring
// pages (FR-TRC-11, ADR-058). The pages are the source of truth: each
// stroke follows the centre line of the glyph's bands, worked out from the
// page's own path numbers (straight bands: the line half way between their
// edges; round bands: the ellipse or Bézier half way between the outer and
// inner curve; S: the mid points of its two edges, read from the page).
//
// Strokes are drawn in page pixels and mapped onto the 0–1 square with the
// frame in [frameOf]: the bounding box of the page's first region (the
// letter body), inset by [inset] px at top and bottom, becomes 0.1–0.85,
// centred at x = 0.5. test/tool/uppercase_fit_test.dart checks every point
// against the glyph with the same frame.
//
// Run from the project root: dart run tool/gen_uppercase_fit.dart
//   --preview <dir>   also write <dir>/fit_<L>.png (glyph, strokes, starts)
// Then: dart run tool/validate_content.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'glyph_outline.dart';

const root = 'assets/packs/script_latin';

/// Half the width of a glyph band (page px), nominal: the stroke ends this
/// far inside the glyph's top and bottom edges.
const double inset = 55;

// ---------------------------------------------------------------------------
// Page geometry: absolute M L C Z paths, flattened to polygons.

/// The closed polygons of an SVG path (absolute M, L, C, Z only).
List<List<P>> parsePath(String d) {
  final tokens = RegExp(r'[MLCZ]|-?\d+(?:\.\d+)?')
      .allMatches(d)
      .map((m) => m[0]!)
      .toList();
  final polys = <List<P>>[];
  var cur = <P>[];
  var i = 0;
  String? cmd;
  double n() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (double.tryParse(tokens[i]) == null) cmd = tokens[i++];
    switch (cmd) {
      case 'M':
        if (cur.length > 2) polys.add(cur);
        cur = [(n(), n())];
        cmd = 'L';
      case 'L':
        cur.add((n(), n()));
      case 'C':
        final p0 = cur.last;
        cur.addAll(cubic(p0, (n(), n()), (n(), n()), (n(), n()), 16).skip(1));
      case 'Z':
        if (cur.length > 2) polys.add(cur);
        cur = [];
        cmd = null;
    }
  }
  if (cur.length > 2) polys.add(cur);
  return polys;
}

/// Points along a cubic Bézier, both ends included.
List<P> cubic(P a, P b, P c, P d, int n) => [
  for (var k = 0; k <= n; k++)
    () {
      final t = k / n;
      final u = 1 - t;
      return (
        u * u * u * a.$1 +
            3 * u * u * t * b.$1 +
            3 * u * t * t * c.$1 +
            t * t * t * d.$1,
        u * u * u * a.$2 +
            3 * u * u * t * b.$2 +
            3 * u * t * t * c.$2 +
            t * t * t * d.$2,
      );
    }(),
];

int winding(List<P> poly, P p) {
  var wn = 0;
  for (var i = 0; i < poly.length; i++) {
    final (ax, ay) = poly[i];
    final (bx, by) = poly[(i + 1) % poly.length];
    final side = (bx - ax) * (p.$2 - ay) - (p.$1 - ax) * (by - ay);
    if (ay <= p.$2) {
      if (by > p.$2 && side > 0) wn++;
    } else if (by <= p.$2 && side < 0) {
      wn--;
    }
  }
  return wn;
}

/// A letter's glyph on its page: the `letter` regions less the `counter`
/// regions painted over them (non-zero fill, as the app draws them).
class Glyph {
  Glyph(this.letters, this.counters, this.body);

  factory Glyph.of(String l) {
    final page = jsonDecode(
      File('$root/pages/page_latin_$l.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final regions = (page['regions'] as List).cast<Map<String, dynamic>>();
    List<List<List<P>>> labelled(String label) => [
      for (final r in regions)
        if (r['label'] == label) parsePath(r['path'] as String),
    ];
    return Glyph(
      labelled('letter'),
      labelled('counter'),
      parsePath(regions.first['path'] as String),
    );
  }

  final List<List<List<P>>> letters;
  final List<List<List<P>>> counters;

  /// The first region: the letter's body (Q's tail is a second region).
  final List<List<P>> body;

  static bool _in(List<List<P>> region, P p) =>
      region.fold(0, (w, poly) => w + winding(poly, p)) != 0;

  bool contains(P p) =>
      letters.any((r) => _in(r, p)) && !counters.any((r) => _in(r, p));

  Iterable<(P, P)> get edges sync* {
    for (final region in [...letters, ...counters]) {
      for (final poly in region) {
        for (var i = 0; i < poly.length; i++) {
          yield (poly[i], poly[(i + 1) % poly.length]);
        }
      }
    }
  }

  /// Distance from [p] to the nearest edge, negative outside.
  double clearance(P p) {
    var best = double.infinity;
    for (final (a, b) in edges) {
      best = min(best, segDist(p, a, b));
    }
    return contains(p) ? best : -best;
  }
}

double segDist(P p, P a, P b) {
  final dx = b.$1 - a.$1;
  final dy = b.$2 - a.$2;
  final len2 = dx * dx + dy * dy;
  final t = len2 == 0
      ? 0.0
      : (((p.$1 - a.$1) * dx + (p.$2 - a.$2) * dy) / len2).clamp(0.0, 1.0);
  return sqrt(pow(p.$1 - a.$1 - t * dx, 2) + pow(p.$2 - a.$2 - t * dy, 2));
}

/// Page px → 0–1 square: the body's box, inset by [inset] at top and
/// bottom, becomes 0.1–0.85, centred at x = 0.5.
P Function(P) frameOf(List<List<P>> body) {
  final pts = body.expand((p) => p);
  final x0 = pts.map((p) => p.$1).reduce(min);
  final x1 = pts.map((p) => p.$1).reduce(max);
  final y0 = pts.map((p) => p.$2).reduce(min);
  final y1 = pts.map((p) => p.$2).reduce(max);
  final s = 0.75 / (y1 - y0 - 2 * inset);
  final cx = (x0 + x1) / 2;
  return (p) => (0.5 + (p.$1 - cx) * s, 0.1 + (p.$2 - y0 - inset) * s);
}

// ---------------------------------------------------------------------------
// Strokes in page px: pieces joined at corners, then resampled.

/// One stroke made of `pieces` (dense point lists, each starting where the
/// last ended); `trimStart` / `trimEnd` px are cut off its ends, for a band
/// that ends on a cut edge (C, G, J, S) so the stroke ends inside it.
typedef Stroke = ({List<List<P>> pieces, double trimStart, double trimEnd});

Stroke st(List<List<P>> pieces, {double trimStart = 0, double trimEnd = 0}) =>
    (pieces: pieces, trimStart: trimStart, trimEnd: trimEnd);

List<P> ln(P a, P b) => line(a, b, 40);

/// Ellipse arc in page px (angles as in [arc]: 0 = right, 90 = down).
List<P> el(P c, double rx, double ry, double from, double to) =>
    arc(c.$1, c.$2, rx, ry, from, to, 120);

/// The Bézier half way between two (an outer and an inner edge).
List<P> midCubic(List<P> outer, List<P> inner) => cubic(
  _mid(outer[0], inner[0]),
  _mid(outer[1], inner[1]),
  _mid(outer[2], inner[2]),
  _mid(outer[3], inner[3]),
  60,
);

P _mid(P a, P b) => ((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2);

double _len(List<P> pts) {
  var l = 0.0;
  for (var i = 1; i < pts.length; i++) {
    l += sqrt(
      pow(pts[i].$1 - pts[i - 1].$1, 2) + pow(pts[i].$2 - pts[i - 1].$2, 2),
    );
  }
  return l;
}

/// [pts] resampled to [n] + 1 points evenly spaced along it.
List<P> _even(List<P> pts, int n) {
  final total = _len(pts);
  final out = <P>[pts.first];
  var seg = 1;
  var acc = 0.0;
  for (var k = 1; k < n; k++) {
    final target = total * k / n;
    while (true) {
      final a = pts[seg - 1];
      final b = pts[seg];
      final l = sqrt(pow(b.$1 - a.$1, 2) + pow(b.$2 - a.$2, 2));
      if (acc + l >= target || seg == pts.length - 1) {
        final t = l == 0 ? 0.0 : ((target - acc) / l).clamp(0.0, 1.0);
        out.add((a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t));
        break;
      }
      acc += l;
      seg++;
    }
  }
  return out..add(pts.last);
}

/// [pts] with [d] px cut from the start.
List<P> _cut(List<P> pts, double d) {
  var acc = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1];
    final b = pts[i];
    final l = sqrt(pow(b.$1 - a.$1, 2) + pow(b.$2 - a.$2, 2));
    if (acc + l > d) {
      final t = (d - acc) / l;
      return [
        (a.$1 + (b.$1 - a.$1) * t, a.$2 + (b.$2 - a.$2) * t),
        ...pts.skip(i),
      ];
    }
    acc += l;
  }
  return [pts.last];
}

/// The stroke's points, about evenly spaced, corners kept, 12–40 in all
/// (the spacing rule of gen_lowercase.dart).
List<P> sample(Stroke s) {
  final pieces = [...s.pieces];
  if (s.trimStart > 0) pieces[0] = _cut(pieces[0], s.trimStart);
  if (s.trimEnd > 0) {
    pieces[pieces.length - 1] = _cut(
      pieces.last.reversed.toList(),
      s.trimEnd,
    ).reversed.toList();
  }
  final lengths = [for (final p in pieces) _len(p)];
  var spacing = 30.0;
  for (var tries = 0; tries < 100; tries++) {
    final ns = [for (final l in lengths) max(1, (l / spacing).round())];
    final count = ns.fold(1, (a, b) => a + b);
    if (count < 12) {
      spacing *= 0.9;
    } else if (count > 40) {
      spacing *= 1.1;
    } else {
      return join([for (final (i, p) in pieces.indexed) _even(p, ns[i])]);
    }
  }
  throw StateError('no spacing gives 12–40 points');
}

// ---------------------------------------------------------------------------
// The letters. Coordinates are page px read off each page's path (see the
// comments); stroke order and direction are those of the earlier sets.

/// S: its outline is one band; edge A runs from the top end to the bottom
/// end and edge B back, with matching points, so the centre line is the
/// mid point of each pair.
List<P> ribbon(String l) {
  final poly = Glyph.of(l).body.single;
  final n = poly.length ~/ 2;
  return [for (var i = 0; i < n; i++) _mid(poly[i], poly[poly.length - 1 - i])];
}

final letters = <String, List<Stroke>>{
  // Legs from the apex to the middle of each foot (outer and inner edges
  // 300/414 and 610/724 at 880; at y 215 the left leg's centre is 502, so
  // both legs start at the apex's middle); the bar runs through the middle
  // of the crossbar (580–670), 40 px inside the outer edges.
  'A': [
    st([ln((512, 215), (369, 825))]),
    st([ln((512, 215), (655, 825))]),
    st([ln((395, 625), (629, 625))]),
  ],
  // Stem 300–400; bowls half way between the outer curve and the counters
  // (260–400, 620–800); the bowls meet the stem at the waist (y 400–620).
  'B': [
    st([ln((350, 210), (350, 840))]),
    st([
      ln((350, 210), (530, 210)),
      midCubic(
        [(540, 160), (640, 160), (670, 230), (670, 330)],
        [(520, 260), (560, 260), (575, 290), (575, 330)],
      ),
      midCubic(
        [(670, 330), (670, 420), (630, 490), (570, 510)],
        [(575, 330), (575, 370), (560, 400), (520, 400)],
      ),
      ln((545, 455), (350, 485)),
    ]),
    st([
      ln((350, 485), (470, 485)),
      cubic((470, 485), (540, 500), (650, 560), (660, 705), 60),
      midCubic(
        [(710, 700), (710, 810), (660, 880), (540, 880)],
        [(610, 710), (610, 770), (580, 800), (530, 800)],
      ),
      ln((535, 840), (350, 840)),
    ]),
  ],
  // Half way between the outer and inner curves, from the upper end round
  // to the lower end (ends cut square at 690/600).
  'C': [
    st(
      [
        midCubic(
          [(690, 250), (640, 190), (580, 160), (512, 160)],
          [(600, 330), (570, 295), (545, 280), (512, 280)],
        ),
        midCubic(
          [(512, 160), (380, 160), (300, 270), (300, 520)],
          [(512, 280), (450, 280), (420, 360), (420, 520)],
        ),
        midCubic(
          [(300, 520), (300, 770), (380, 880), (512, 880)],
          [(420, 520), (420, 680), (450, 760), (512, 760)],
        ),
        midCubic(
          [(512, 880), (580, 880), (640, 850), (690, 790)],
          [(512, 760), (545, 760), (570, 745), (600, 710)],
        ),
      ],
      trimStart: 35,
      trimEnd: 35,
    ),
  ],
  // Stem 300–410; bowl half way between the outer curve and the counter.
  'D': [
    st([ln((355, 215), (355, 825))]),
    st([
      ln((355, 215), (475, 215)),
      midCubic(
        [(480, 160), (640, 160), (710, 300), (710, 520)],
        [(470, 270), (550, 270), (590, 370), (590, 520)],
      ),
      midCubic(
        [(710, 520), (710, 740), (640, 880), (480, 880)],
        [(590, 520), (590, 670), (550, 770), (470, 770)],
      ),
      ln((475, 825), (355, 825)),
    ]),
  ],
  // Stem 300–410; bars 160–270 (to 700), 470–570 (to 660), 770–880.
  'E': [
    st([ln((355, 215), (355, 825))]),
    st([ln((355, 215), (645, 215))]),
    st([ln((355, 520), (605, 520))]),
    st([ln((355, 825), (645, 825))]),
  ],
  'F': [
    st([ln((355, 215), (355, 825))]),
    st([ln((355, 215), (645, 215))]),
    st([ln((355, 520), (605, 520))]),
  ],
  // Ring between ellipses about (512, 470): outer 300 × 330, inner
  // 190 × 220; it opens at −40°. Bar 470–540 from x 512.
  'G': [
    st([el((512, 470), 245, 275, -40, -355)], trimStart: 35),
    st([ln((567, 505), (750, 505))]),
  ],
  // Stems 250–370 and 654–774 (y 160–800); bar 420–540.
  'H': [
    st([ln((310, 215), (310, 745))]),
    st([ln((714, 215), (714, 745))]),
    st([ln((310, 480), (714, 480))]),
  ],
  // Stem 452–572; bars 160–260 and 700–800 from x 330 to 694.
  'I': [
    st([ln((512, 215), (512, 745))]),
    st([ln((385, 210), (639, 210))]),
    st([ln((385, 750), (639, 750))]),
  ],
  // Stem 560–680, then the hook between circles about (500, 620) of
  // radius 180 and 60; the hook ends cut square at y 620.
  'J': [
    st([
      ln((620, 215), (620, 620)),
      el((500, 620), 120, 120, 0, 180),
    ], trimEnd: 30),
  ],
  // Stem 260–380; arm between (640,160)–(380,430) and (790,160)–(510,480);
  // leg between (510,480)–(800,800) and (430,550)–(650,800).
  'K': [
    st([ln((320, 215), (320, 745))]),
    st([ln((678, 201), (390, 515))]),
    st([ln((457, 500), (688, 759))]),
  ],
  // Stem 300–410; bar 770–880 to x 724.
  'L': [
    st([ln((355, 215), (355, 825))]),
    st([ln((355, 825), (669, 825))]),
  ],
  // Stems 200–310 and 714–824; the V between (310,160)–(512,560) and
  // (310,400)–(464,700), and its mirror; its foot 560–700 at x 512.
  'M': [
    st([ln((255, 215), (255, 825))]),
    st([ln((255, 215), (512, 640))]),
    st([ln((512, 640), (769, 215))]),
    st([ln((769, 215), (769, 825))]),
  ],
  // Stems 240–350 and 674–784; diagonal between (350,160)–(674,650) and
  // (350,390)–(674,880).
  'N': [
    st([ln((295, 215), (295, 825))]),
    st([ln((295, 215), (729, 825))]),
    st([ln((729, 825), (729, 215))]),
  ],
  // Ring between ellipses about (512, 520): 270 × 360 and 150 × 250. From
  // the top, anticlockwise, closing a little past the start.
  'O': [
    st([el((512, 520), 210, 305, -90, -440)]),
  ],
  // Stem 300–410; bowl between half ellipses about (540, 360): 189 × 200
  // and 79 × 90.
  'P': [
    st([ln((355, 215), (355, 825))]),
    st([
      ln((355, 215), (540, 215)),
      el((540, 360), 134, 145, -90, 90),
      ln((540, 505), (355, 505)),
    ]),
  ],
  // Ring between ellipses about (512, 490): 310 × 360 and 190 × 240; tail
  // between (553,726)–(803,916) and (607,654)–(857,844).
  'Q': [
    st([el((512, 490), 250, 300, -90, -440)]),
    st([ln((596, 702), (786, 847))]),
  ],
  // Stem 230–340; top bar 130–230; bowl between circles about (480, 345)
  // of radius about 215 and 117; it meets the stem at y 460–560. Leg
  // between (590,531)–(770,880) and (470,560)–(640,880).
  'R': [
    st([ln((285, 185), (285, 825))]),
    st([
      ln((285, 180), (480, 180)),
      el((480, 345), 166, 165, -90, 90),
      ln((480, 510), (285, 510)),
    ]),
    st([ln((530, 545), (680, 831))]),
  ],
  'S': [
    st([ribbon('S')], trimStart: 35, trimEnd: 35),
  ],
  // Bar 130–260 from x 180 to 844; stem 456–568.
  'T': [
    st([ln((235, 195), (789, 195))]),
    st([ln((512, 195), (512, 825))]),
  ],
  // Arms 220–340 and 684–804 down to 620, then the bowl between half
  // ellipses about (512, 620): 292 × 260 and 172 × 140.
  'U': [
    st([
      ln((280, 185), (280, 620)),
      el((512, 620), 232, 200, 180, 0),
      ln((744, 620), (744, 185)),
    ]),
  ],
  // Arms between (154,140)–(452,860) and (274,140)–(512,720), and mirror.
  'V': [
    st([ln((237, 195), (512, 805))]),
    st([ln((512, 805), (787, 195))]),
  ],
  // Feet 278–388 and 636–746 at 860; tops 150–262, 457–567 and 762–874.
  'W': [
    st([ln((216, 194), (333, 805))]),
    st([ln((333, 805), (512, 195))]),
    st([ln((512, 195), (691, 805))]),
    st([ln((691, 805), (808, 194))]),
  ],
  // Arms 154–274 and 750–870 at the top, crossing at (512, 500).
  'X': [
    st([ln((260, 195), (764, 805))]),
    st([ln((764, 195), (260, 805))]),
  ],
  // Arms between (154,140)–(452,540) and (274,140)–(512,450), and mirror;
  // stem 452–572.
  'Y': [
    st([ln((256, 195), (512, 520))]),
    st([ln((768, 195), (512, 520))]),
    st([ln((512, 520), (512, 805))]),
  ],
  // Bars 140–240 and 760–860 from x 170 to 854; diagonal between
  // (854,240)–(370,760) and (654,240)–(170,760).
  'Z': [
    st([ln((225, 190), (799, 190))]),
    st([ln((799, 190), (225, 810))]),
    st([ln((225, 810), (799, 810))]),
  ],
};

/// Stroke-set JSON for letter [l], in 0–1 units.
Map<String, dynamic> strokeSet(String l, List<List<P>> strokes) {
  final f = frameOf(Glyph.of(l).body);
  return {
    'id': 'latin_$l',
    'width': 1000,
    'height': 1000,
    'baseline': 0.85,
    'strokes': [
      for (final (i, s) in strokes.indexed)
        {
          'order': i + 1,
          'points': [
            for (final p in s.map(f))
              [(p.$1 * 1000).round() / 1000, (p.$2 * 1000).round() / 1000],
          ],
        },
    ],
  };
}

void main(List<String> args) {
  final previewAt = args.indexOf('--preview');
  final previewDir = previewAt >= 0 ? args[previewAt + 1] : null;
  for (final MapEntry(key: l, value: strokes) in letters.entries) {
    final glyph = Glyph.of(l);
    final pts = [for (final s in strokes) sample(s)];
    var worst = double.infinity;
    for (final s in pts) {
      for (final p in s) {
        worst = min(worst, glyph.clearance(p));
      }
    }
    stdout.writeln(
      '$l: ${pts.map((s) => s.length).join('+')} points, '
      'nearest edge ${worst.toStringAsFixed(1)} px',
    );
    if (worst <= 0) stderr.writeln('  $l has a point outside its glyph');
    File('$root/strokes/latin_$l.json')
        .writeAsStringSync('${jsonEncode(strokeSet(l, pts))}\n');
    if (previewDir != null) preview(glyph, pts, '$previewDir/fit_$l.png');
  }
}

// ---------------------------------------------------------------------------
// Preview: the glyph in grey, strokes in colour, a dot at every point and a
// big dot at each start, at half size.

void preview(Glyph g, List<List<P>> strokes, String path) {
  const size = 512;
  final px = List.generate(size * size, (_) => [255, 255, 255]);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (g.contains((x * 2.0 + 1, y * 2.0 + 1))) {
        px[y * size + x] = [200, 200, 200];
      }
    }
  }
  void dot(P p, int r, List<int> c) {
    for (var dy = -r; dy <= r; dy++) {
      for (var dx = -r; dx <= r; dx++) {
        final x = (p.$1 / 2).round() + dx;
        final y = (p.$2 / 2).round() + dy;
        if (dx * dx + dy * dy <= r * r &&
            x >= 0 &&
            y >= 0 &&
            x < size &&
            y < size) {
          px[y * size + x] = c;
        }
      }
    }
  }

  const colors = [
    [229, 57, 53],
    [30, 136, 229],
    [67, 160, 71],
    [142, 36, 170],
  ];
  for (final (i, s) in strokes.indexed) {
    final c = colors[i % colors.length];
    for (var k = 1; k < s.length; k++) {
      for (final p in line(s[k - 1], s[k], 40)) {
        dot(p, 1, c);
      }
    }
    for (final p in s) {
      dot(p, 2, c);
    }
    dot(s.first, 6, c);
  }
  final raw = <int>[];
  for (var y = 0; y < size; y++) {
    raw.add(0);
    for (var x = 0; x < size; x++) {
      raw.addAll(px[y * size + x]);
    }
  }
  List<int> chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    return [..._u32(data.length), ...body, ..._u32(_crc(body))];
  }

  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync([
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
      ...chunk('IHDR', [..._u32(size), ..._u32(size), 8, 2, 0, 0, 0]),
      ...chunk('IDAT', ZLibEncoder().convert(raw)),
      ...chunk('IEND', []),
    ]);
}

List<int> _u32(int v) => [v >> 24 & 255, v >> 16 & 255, v >> 8 & 255, v & 255];

int _crc(List<int> bytes) {
  var c = 0xffffffff;
  for (final b in bytes) {
    c ^= b;
    for (var k = 0; k < 8; k++) {
      c = c & 1 != 0 ? 0xedb88320 ^ (c >> 1) : c >> 1;
    }
  }
  return c ^ 0xffffffff;
}
