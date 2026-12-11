// Generates the Shapes world (FR-TRC-11): 12 shape cards in world
// `shapeMountain`, each with a stroke set traced the way a child draws the
// shape and a coloring page that is the solid shape plus the ground.
//
// The shapes are the ten the games already know (circle, square, triangle,
// star, heart, diamond, oval, rectangle, pentagon, hexagon) plus a crescent
// (a moon: curved, and a picture every child knows) and a cross (a plus
// sign: two straight strokes, the easiest shape to trace).
//
// Run from the project root: dart run tool/gen_shapes.dart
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

/// A path through [corners] and back to the first, [n] steps per side.
List<P> loop(List<P> corners, int n) => join([
  for (var i = 0; i < corners.length; i++)
    line(corners[i], corners[(i + 1) % corners.length], n),
]);

/// Corners of a regular polygon with [n] corners on a circle of radius [r]
/// about ([cx], [cy]), the first at the top, going clockwise on screen.
List<P> corners(double cx, double cy, double r, int n) => [
  for (var i = 0; i < n; i++)
    (
      cx + r * cos(-pi / 2 + i * 2 * pi / n),
      cy + r * sin(-pi / 2 + i * 2 * pi / n),
    ),
];

// Every shape sits on the 0–1 square between the top (0.1) and the
// baseline (0.85), like the letters and digits, centred at x = 0.5.
const double cy = 0.475;

// Pentagon and star: a pentagon touching the top and the baseline.
const double pentR = 0.75 / (1 + 0.80902); // r (1 + cos 36°) = 0.75
const double pentCy = 0.1 + pentR;

// Crescent: an outer circle and an inner circle through both tips, so the
// moon is 0.22 thick in the middle and opens to the right.
const double moonR = 0.375;
final P moonTipTop = (
  0.5 + moonR * cos(-60 * pi / 180),
  cy + moonR * sin(-60 * pi / 180),
);
final P moonTipBottom = (moonTipTop.$1, 2 * cy - moonTipTop.$2);
const double moonInnerLeft = 0.125 + 0.22;
// Centre (u, cy) with u - left = distance to a tip.
final double moonInnerCx = () {
  final (tx, ty) = moonTipTop;
  final dy2 = pow(ty - cy, 2);
  // (u - L)^2 = (tx - u)^2 + dy2  =>  u = (tx^2 + dy2 - L^2) / (2 (tx - L))
  return (tx * tx + dy2 - moonInnerLeft * moonInnerLeft) /
      (2 * (tx - moonInnerLeft));
}();
final double moonInnerR = moonInnerCx - moonInnerLeft;
double deg(double y, double x) => atan2(y, x) * 180 / pi;

// Heart: two round lobes meeting at a dip at the top, joined to a point at
// the bottom. Each half is one stroke from the dip down to the point.
const double lobeR = 0.19;
const double lobeCy = 0.32;
const P heartDip = (0.5, 0.3);
const P heartTip = (0.5, 0.85);

/// Left half of the heart (the right half is its mirror), [k] times as many
/// points (coloring pages use more).
List<P> heartHalf({int k = 1}) {
  const cx = 0.5 - lobeR;
  final from = deg(heartDip.$2 - lobeCy, heartDip.$1 - cx);
  return join([
    arc(cx, lobeCy, lobeR, lobeR, from, -225, 16 * k),
    line(
      (
        cx + lobeR * cos(-225 * pi / 180),
        lobeCy + lobeR * sin(-225 * pi / 180),
      ),
      heartTip,
      8 * k,
    ),
  ]);
}

List<P> mirror(List<P> s) => [for (final (x, y) in s) (1 - x, y)];

/// How each shape is traced: inner lists are strokes, in drawing order.
/// Closed shapes are one stroke that starts at the top and goes
/// anticlockwise on screen (down the left side first), the way a circle
/// is taught, so every closed shape is drawn the same way round. [k]
/// multiplies the number of points (coloring pages use more).
List<List<P>> strokesOf(String name, {int k = 1}) => switch (name) {
  'circle' => [arc(0.5, cy, 0.375, 0.375, -90, -450, 32 * k)],
  // One stroke, not four sides: the pencil never lifts, the corners stay
  // joined, and it matches the other polygons. From the top left corner:
  // down, along the bottom, up, back along the top.
  'square' => [
    loop([(0.15, 0.125), (0.15, 0.825), (0.85, 0.825), (0.85, 0.125)], 8 * k),
  ],
  'triangle' => [
    loop([(0.5, 0.1), (0.1, 0.85), (0.9, 0.85)], 10 * k),
  ],
  // The star children draw: five straight lines without lifting
  // (top, bottom left, top right, top left, bottom right, top).
  'star' => () {
    final c = corners(0.5, pentCy, pentR, 5);
    return [
      loop([c[0], c[3], c[1], c[4], c[2]], 6 * k),
    ];
  }(),
  'heart' => [heartHalf(k: k), mirror(heartHalf(k: k))],
  'diamond' => [
    loop([(0.5, 0.1), (0.2, cy), (0.5, 0.85), (0.8, cy)], 8 * k),
  ],
  'oval' => [arc(0.5, cy, 0.42, 0.27, -90, -450, 32 * k)],
  'rectangle' => [
    loop([(0.08, 0.232), (0.08, 0.718), (0.92, 0.718), (0.92, 0.232)], 8 * k),
  ],
  'pentagon' => () {
    final c = corners(0.5, pentCy, pentR, 5);
    return [
      loop([c[0], c[4], c[3], c[2], c[1]], 6 * k),
    ];
  }(),
  'hexagon' => () {
    final c = corners(0.5, cy, 0.375, 6);
    return [
      loop([c[0], c[5], c[4], c[3], c[2], c[1]], 5 * k),
    ];
  }(),
  // From the top tip round the outside to the bottom tip, then back up
  // the inside curve.
  'crescent' => [
    join([
      arc(0.5, cy, moonR, moonR, -60, -300, 20 * k),
      arc(
        moonInnerCx,
        cy,
        moonInnerR,
        moonInnerR,
        deg(moonTipBottom.$2 - cy, moonTipBottom.$1 - moonInnerCx),
        360 - deg(moonTipBottom.$2 - cy, moonTipBottom.$1 - moonInnerCx),
        14 * k,
      ),
    ]),
  ],
  // A plus sign: down, then across, as children write it.
  'cross' => [
    line((0.5, 0.1), (0.5, 0.85), 11 * k),
    line((0.125, cy), (0.875, cy), 11 * k),
  ],
  _ => throw ArgumentError(name),
};

/// Half the width of a cross's arm on its coloring page.
const double arm = 0.13;

/// The solid shape on its coloring page, as one closed polygon (0–1).
List<P> outlineOf(String name) => switch (name) {
  'heart' => [...heartHalf(k: 4), ...mirror(heartHalf(k: 4)).reversed.skip(1)],
  // The filled star is the outline of the five-pointed star.
  'star' => [
    for (var i = 0; i < 10; i++)
      (
        0.5 + (i.isEven ? pentR : pentR * 0.45) * cos(-pi / 2 + i * pi / 5),
        pentCy + (i.isEven ? pentR : pentR * 0.45) * sin(-pi / 2 + i * pi / 5),
      ),
  ],
  'cross' => [
    (0.5 - arm, 0.1),
    (0.5 + arm, 0.1),
    (0.5 + arm, cy - arm),
    (0.875, cy - arm),
    (0.875, cy + arm),
    (0.5 + arm, cy + arm),
    (0.5 + arm, 0.85),
    (0.5 - arm, 0.85),
    (0.5 - arm, cy + arm),
    (0.125, cy + arm),
    (0.125, cy - arm),
    (0.5 - arm, cy - arm),
  ],
  // Curves get four times as many points; the end repeats the start.
  'circle' || 'oval' || 'crescent' => () {
    final s = strokesOf(name, k: 4).single;
    return s.sublist(0, s.length - 1);
  }(),
  _ => () {
    final s = strokesOf(name).single;
    return s.sublist(0, s.length - 1);
  }(),
};

/// The 12 shapes in world order, with their colours. The first ten use the
/// games' colours (`shapeColors` in lib/core/shapes/shape_paths.dart).
const shapes = <(String, String)>[
  ('circle', '#E53935'),
  ('square', '#1E88E5'),
  ('triangle', '#43A047'),
  ('star', '#FDD835'),
  ('heart', '#EC407A'),
  ('diamond', '#8E24AA'),
  ('oval', '#FB8C00'),
  ('rectangle', '#00897B'),
  ('pentagon', '#6D4C41'),
  ('hexagon', '#3949AB'),
  ('crescent', '#FFB300'),
  ('cross', '#00ACC1'),
];

/// Play games for shapes, in turn order; neighbouring shapes start on
/// different ones (ADR-032).
const playGames = [
  'shape_sorter',
  'shadow_match',
  'memory_cards',
  'size_order',
  'build_picture',
];

String px(double v) {
  final r = (v * 10).round() / 10;
  return r == r.roundToDouble() ? '${r.round()}' : '$r';
}

/// SVG path (absolute M/L/Z) of [poly] mapped onto the page.
String svg(List<P> poly, P Function(P) map) => [
  for (final (i, p) in poly.indexed)
    '${i == 0 ? 'M' : 'L'}${px(map(p).$1)} ${px(map(p).$2)}',
  'Z',
].join(' ');

void main() {
  const root = 'assets/packs/script_latin';
  const enc = JsonEncoder.withIndent('  ');
  // The shape fills a 900 px square, like a single digit.
  P toPage(P p) => (62 + p.$1 * 900, 20 + p.$2 * 900);
  for (final (i, (name, color)) in shapes.indexed) {
    final id = 'shapes_$name';
    final strokes = strokesOf(name);
    for (final s in strokes) {
      if (s.length < 12 || s.length > 40) {
        throw StateError('$name: stroke has ${s.length} points (12–40)');
      }
    }
    File('$root/strokes/$id.json').writeAsStringSync(
      '${jsonEncode({
        'id': id,
        'width': 1000,
        'height': 1000,
        'baseline': 0.85,
        'strokes': [
          for (final (j, s) in strokes.indexed) {
              'order': j + 1,
              'points': [
                for (final (x, y) in s) [(x * 1000).round() / 1000, (y * 1000).round() / 1000],
              ],
            },
        ],
      })}\n',
    );
    final shape = svg(outlineOf(name), toPage);
    final page = {
      'id': 'page_$id',
      'theme': 'shapes',
      'width': 1024,
      'height': 1024,
      'outlinePath': shape,
      'regions': [
        {'id': 'r1', 'path': shape, 'targetColor': 0, 'label': name},
        {
          'id': 'r2',
          'path': 'M120 940 L904 940 L904 1000 L120 1000 Z',
          'targetColor': 1,
          'label': 'ground',
        },
      ],
      'palette': [color, '#43A047'],
    };
    File('$root/pages/page_$id.json')
        .writeAsStringSync('${enc.convert(page)}\n');
    final card = {
      'id': id,
      'type': 'shape',
      'world': 'shapeMountain',
      'order': i + 1,
      'display': '${name[0].toUpperCase()}${name.substring(1)}',
      'names': {'en': 'audio/shapes/$name.m4a'},
      'strokeSetId': id,
      'coloringPageId': 'page_$id',
      'gameIds': [
        for (var k = 0; k < playGames.length; k++)
          playGames[(i + k) % playGames.length],
      ],
    };
    File('$root/cards/$id.json').writeAsStringSync('${enc.convert(card)}\n');
  }
  stdout.writeln('Wrote ${shapes.length} shapes to $root');
}
