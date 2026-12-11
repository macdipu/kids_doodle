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

typedef P = (double, double);

/// Points along an ellipse arc, angles in degrees (0 = right, 90 = down,
/// as on screen); [from] to [to] in either direction, both ends included.
List<P> arc(
  double cx,
  double cy,
  double rx,
  double ry,
  double from,
  double to,
  int n,
) => [
  for (var i = 0; i <= n; i++)
    (
      cx + rx * cos((from + (to - from) * i / n) * pi / 180),
      cy + ry * sin((from + (to - from) * i / n) * pi / 180),
    ),
];

/// Points along a straight line, both ends included.
List<P> line(P a, P b, int n) => [
  for (var i = 0; i <= n; i++)
    (a.$1 + (b.$1 - a.$1) * i / n, a.$2 + (b.$2 - a.$2) * i / n),
];

/// Joins pieces of one stroke, dropping the repeated point where two meet.
List<P> join(List<List<P>> pieces) => [
  for (final (i, p) in pieces.indexed) ...(i == 0 ? p : p.skip(1)),
];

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

/// Signed area of a closed polygon (positive: clockwise on screen).
double area(List<P> poly) {
  var a = 0.0;
  for (var i = 0; i < poly.length; i++) {
    final (x1, y1) = poly[i];
    final (x2, y2) = poly[(i + 1) % poly.length];
    a += x1 * y2 - x2 * y1;
  }
  return a / 2;
}

/// [poly] wound clockwise on screen, so every part of a digit adds to the
/// same fill (non-zero rule) where parts overlap.
List<P> clockwise(List<P> poly) =>
    area(poly) < 0 ? poly.reversed.toList() : poly;

/// The outline of a digit as closed polygons: each stroke is split where it
/// turns sharply, each piece becomes a band of width 2 × [half], and a disc
/// covers every joint and end so corners stay round and solid.
List<List<P>> digitShape(int d) {
  final out = <List<P>>[];
  for (final s in digits[d]!) {
    // Split at sharp turns (more than 50°).
    final pieces = <List<P>>[
      <P>[s.first],
    ];
    for (var i = 1; i < s.length; i++) {
      pieces.last.add(s[i]);
      if (i < s.length - 1) {
        final (ax, ay) = s[i - 1];
        final (bx, by) = s[i];
        final (cx, cy) = s[i + 1];
        final a1 = atan2(by - ay, bx - ax);
        final a2 = atan2(cy - by, cx - bx);
        var turn = (a2 - a1).abs();
        if (turn > pi) turn = 2 * pi - turn;
        if (turn > 50 * pi / 180) pieces.add([s[i]]);
      }
    }
    for (final p in pieces) {
      if (p.length < 2) continue;
      final left = <P>[];
      final right = <P>[];
      for (var i = 0; i < p.length; i++) {
        final (x0, y0) = p[max(0, i - 1)];
        final (x1, y1) = p[min(p.length - 1, i + 1)];
        final len = sqrt(pow(x1 - x0, 2) + pow(y1 - y0, 2));
        final nx = -(y1 - y0) / len * half;
        final ny = (x1 - x0) / len * half;
        left.add((p[i].$1 + nx, p[i].$2 + ny));
        right.add((p[i].$1 - nx, p[i].$2 - ny));
      }
      out.add(clockwise([...left, ...right.reversed]));
    }
    // Round caps at the ends and at every joint between pieces.
    for (final p in [
      s.first,
      s.last,
      for (final q in pieces.skip(1)) q.first,
    ]) {
      out.add(clockwise(arc(p.$1, p.$2, half, half, 0, 345, 23)));
    }
  }
  return out;
}

/// SVG path (absolute M/L/Z only) of the outline of [polys] (their union),
/// each point mapped through [map] into page pixels. The union is found on
/// a grid of [cell]-pixel squares: the edge around the inside squares is
/// traced (outer edges clockwise, holes the other way, so the non-zero fill
/// leaves holes open), its corners are cut and it is simplified.
String svg(List<List<P>> polys, P Function(P) map, {double cell = 2}) {
  final mapped = [
    for (final poly in polys) [for (final p in poly) map(p)],
  ];
  final boxes = [
    for (final poly in mapped)
      (
        poly.map((p) => p.$1).reduce(min),
        poly.map((p) => p.$2).reduce(min),
        poly.map((p) => p.$1).reduce(max),
        poly.map((p) => p.$2).reduce(max),
      ),
  ];
  final x0 = boxes.map((b) => b.$1).reduce(min) - 2 * cell;
  final y0 = boxes.map((b) => b.$2).reduce(min) - 2 * cell;
  final w = ((boxes.map((b) => b.$3).reduce(max) - x0) / cell).ceil() + 2;
  final h = ((boxes.map((b) => b.$4).reduce(max) - y0) / cell).ceil() + 2;

  int winding(List<P> poly, double x, double y) {
    var wn = 0;
    for (var i = 0; i < poly.length; i++) {
      final (ax, ay) = poly[i];
      final (bx, by) = poly[(i + 1) % poly.length];
      final side = (bx - ax) * (y - ay) - (x - ax) * (by - ay);
      if (ay <= y) {
        if (by > y && side > 0) wn++;
      } else if (by <= y && side < 0) {
        wn--;
      }
    }
    return wn;
  }

  final inside = List.generate(w, (_) => List.filled(h, false));
  for (var i = 0; i < w; i++) {
    for (var j = 0; j < h; j++) {
      final x = x0 + (i + 0.5) * cell;
      final y = y0 + (j + 0.5) * cell;
      for (var k = 0; k < mapped.length; k++) {
        final b = boxes[k];
        if (x < b.$1 || x > b.$3 || y < b.$2 || y > b.$4) continue;
        if (winding(mapped[k], x, y) != 0) {
          inside[i][j] = true;
          break;
        }
      }
    }
  }
  bool at(int i, int j) => i >= 0 && j >= 0 && i < w && j < h && inside[i][j];

  // Directed edges around inside squares, clockwise on screen.
  final next = <(int, int), List<(int, int)>>{};
  void edge((int, int) a, (int, int) b) => (next[a] ??= []).add(b);
  for (var i = 0; i < w; i++) {
    for (var j = 0; j < h; j++) {
      if (!inside[i][j]) continue;
      if (!at(i, j - 1)) edge((i, j), (i + 1, j));
      if (!at(i + 1, j)) edge((i + 1, j), (i + 1, j + 1));
      if (!at(i, j + 1)) edge((i + 1, j + 1), (i, j + 1));
      if (!at(i - 1, j)) edge((i, j + 1), (i, j));
    }
  }
  final loops = <List<P>>[];
  while (next.isNotEmpty) {
    final start = next.keys.first;
    final loop = <(int, int)>[start];
    var v = start;
    while (true) {
      final outs = next[v]!;
      final to = outs.removeLast();
      if (outs.isEmpty) next.remove(v);
      if (to == start) break;
      loop.add(to);
      v = to;
    }
    // Cut corners (edge midpoints), then simplify.
    final mids = [
      for (var k = 0; k < loop.length; k++)
        (
          x0 + (loop[k].$1 + loop[(k + 1) % loop.length].$1) / 2 * cell,
          y0 + (loop[k].$2 + loop[(k + 1) % loop.length].$2) / 2 * cell,
        ),
    ];
    final simple = simplify(mids, cell * 0.6);
    if (simple.length >= 3) loops.add(simple);
  }
  return [
    for (final loop in loops)
      [
        for (final (i, p) in loop.indexed)
          '${i == 0 ? 'M' : 'L'}${p.$1.round()} ${p.$2.round()}',
        'Z',
      ].join(' '),
  ].join(' ');
}

/// [loop] (closed) with points dropped while it stays within [tolerance]
/// of the original (Douglas–Peucker, split at the point farthest from the
/// first).
List<P> simplify(List<P> loop, double tolerance) {
  if (loop.length < 4) return loop;
  var far = 0;
  var best = -1.0;
  for (var i = 1; i < loop.length; i++) {
    final d = pow(loop[i].$1 - loop[0].$1, 2) + pow(loop[i].$2 - loop[0].$2, 2);
    if (d > best) {
      best = d.toDouble();
      far = i;
    }
  }
  List<P> dp(List<P> pts) {
    if (pts.length < 3) return pts;
    final (ax, ay) = pts.first;
    final (bx, by) = pts.last;
    final len = sqrt(pow(bx - ax, 2) + pow(by - ay, 2));
    var idx = 0;
    var dmax = 0.0;
    for (var i = 1; i < pts.length - 1; i++) {
      final (px, py) = pts[i];
      final d = len == 0
          ? sqrt(pow(px - ax, 2) + pow(py - ay, 2))
          : ((bx - ax) * (ay - py) - (ax - px) * (by - ay)).abs() / len;
      if (d > dmax) {
        dmax = d;
        idx = i;
      }
    }
    if (dmax <= tolerance) return [pts.first, pts.last];
    final left = dp(pts.sublist(0, idx + 1));
    final right = dp(pts.sublist(idx));
    return [...left, ...right.skip(1)];
  }

  final a = dp(loop.sublist(0, far + 1));
  final b = dp([...loop.sublist(far), loop[0]]);
  return [...a, ...b.skip(1).take(b.length - 2)];
}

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
