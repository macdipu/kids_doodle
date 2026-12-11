// Generates the Colors world (FR-COL-10): 10 colour cards in world
// `colorLake`, each with a coloring page of a thing that is famously that
// colour (a red apple, a yellow sun…), and the colour memory game.
//
// The colours are the ten a 2–6 year old learns first and the ten basic
// colours of the kid palette (`kidPalette` in lib/core/coloring/palette.dart,
// without sky blue and lime): red, blue, yellow, green, orange, purple,
// pink, brown, black and white. Colours are not traced, so the cards have
// no stroke set.
//
// Run from the project root: dart run tool/gen_colors.dart
// Then: dart run tool/validate_content.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'gen_pictures.dart' show brow, circle, dash, ellipse, poly, smooth;

/// One part of a colour picture: a region to fill in [color] (`#RRGGBB`),
/// or a [detail] line drawn with the outline only.
class Part {
  const Part(this.label, this.path, this.color, {this.outline = true})
    : detail = false;

  const Part.detail(this.label, this.path)
    : color = '',
      outline = false,
      detail = true;

  final String label;
  final String path;
  final String color;

  /// Part of the bold outer outline.
  final bool outline;

  /// Drawn with the outline only; not a region.
  final bool detail;
}

// The ten colours, as in the kid palette, so the colour a child picks to
// fill the picture is the one the card is about.
const red = '#E53935';
const orange = '#FB8C00';
const yellow = '#FDD835';
const green = '#43A047';
const blue = '#1E88E5';
const purple = '#8E24AA';
const pink = '#F48FB1';
const brown = '#795548';
const black = '#212121';
const white = '#FFFFFF';

// Accents.
const skyBlue = '#81D4FA';
const paleSky = '#BBDEFB';
const lightBrown = '#BCAAA4';
const darkBrown = '#3E2723';
const darkPink = '#EC407A';

/// The grass bar most pictures stand on (as on the number and shape pages).
const ground = Part(
  'ground',
  'M 120 940 L 904 940 L 904 1000 L 120 1000 Z',
  green,
  outline: false,
);

/// A colour card: its name (spoken, and the audio file name), its colour
/// and the parts of its picture, bottom first. The picture's main part is
/// in the card's colour.
typedef ColorCard = (String name, String color, List<Part> parts);

/// Grapes: touching discs in rows of 4, 3, 2 and 1.
List<Part> grapes() {
  const r = 70.0;
  final dy = r * math.sqrt(3) + 1; // rows just apart, so discs only touch
  return [
    for (final (row, n) in [4, 3, 2, 1].indexed)
      for (var i = 0; i < n; i++)
        Part(
          'grape',
          circle(512 + (i - (n - 1) / 2) * (2 * r + 1), 360 + row * dy, r),
          purple,
        ),
  ];
}

/// Sun rays: [n] triangles around ([cx], [cy]) from [r1] out to [r2].
List<Part> rays(num cx, num cy, num r1, num r2, {int n = 8}) => [
  for (var i = 0; i < n; i++)
    () {
      final a = i * 2 * math.pi / n - math.pi / 2;
      const half = 0.2; // half the ray's angle at its base, in radians
      return Part(
        'ray',
        poly([
          [cx + r1 * math.cos(a - half), cy + r1 * math.sin(a - half)],
          [cx + r2 * math.cos(a), cy + r2 * math.sin(a)],
          [cx + r1 * math.cos(a + half), cy + r1 * math.sin(a + half)],
        ]),
        yellow,
      );
    }(),
];

/// A wavy sea along the bottom of the page, from [top] down.
String sea(num top) {
  final b = StringBuffer('M 64 $top');
  for (var x = 64; x < 960; x += 128) {
    b.write(' Q ${x + 32} ${top - 36} ${x + 64} $top');
    b.write(' Q ${x + 96} ${top + 36} ${x + 128} $top');
  }
  b.write(' L 960 1000 L 64 1000 Z');
  return b.toString();
}

/// The colours in world order.
final colors = <ColorCard>[
  (
    'red',
    red,
    [
      Part(
        'stem',
        poly([
          [490, 374],
          [492, 240],
          [536, 236],
          [534, 374],
        ]),
        brown,
      ),
      Part('leaf', ellipse(625, 250, 72, 34, rot: -25), green),
      Part(
        'apple',
        smooth([
          [512, 370],
          [640, 312],
          [780, 380],
          [822, 560],
          [760, 760],
          [640, 880],
          [512, 852],
          [384, 880],
          [264, 760],
          [202, 560],
          [244, 380],
          [384, 312],
        ]),
        red,
      ),
      ground,
    ],
  ),
  (
    'blue',
    blue,
    [
      Part('sea', sea(820), skyBlue),
      // The body narrows to the tail; the fluke meets it along one straight
      // edge, so the two only touch.
      Part(
        'tail',
        poly([
          [800, 500],
          [850, 420],
          [830, 300],
          [905, 370],
          [975, 320],
          [950, 450],
          [820, 570],
        ]),
        blue,
      ),
      Part(
        'whale',
        smooth(
          [
            [100, 560],
            [150, 420],
            [300, 340],
            [490, 330],
            [650, 370],
            [800, 500],
            [820, 570],
            [700, 680],
            [520, 750],
            [300, 750],
            [160, 680],
          ],
          corners: {5, 6},
        ),
        blue,
      ),
      Part.detail('brow', brow(270, 490, 30, 36)),
    ],
  ),
  (
    'yellow',
    yellow,
    [
      Part('sun', circle(512, 460, 230), yellow),
      ...rays(512, 460, 260, 420),
      ground,
    ],
  ),
  (
    'green',
    green,
    [
      Part(
        'stalk',
        poly([
          [296, 760],
          [330, 790],
          [250, 900],
          [214, 878],
        ]),
        green,
      ),
      Part(
        'leaf',
        smooth(
          [
            [310, 780],
            [240, 590],
            [300, 380],
            [500, 230],
            [800, 150],
            [770, 400],
            [660, 610],
            [500, 750],
          ],
          corners: {0, 4},
        ),
        green,
      ),
      Part.detail(
        'vein',
        poly([
          [330, 752],
          [770, 180],
          [776, 188],
          [338, 760],
        ]),
      ),
      ground,
    ],
  ),
  (
    'orange',
    orange,
    [
      Part(
        'leaves',
        poly([
          [440, 300],
          [400, 140],
          [470, 230],
          [512, 110],
          [554, 230],
          [624, 140],
          [584, 300],
        ]),
        green,
      ),
      Part(
        'carrot',
        smooth(
          [
            [380, 300],
            [644, 300],
            [610, 500],
            [550, 720],
            [512, 900],
            [474, 720],
            [414, 500],
          ],
          corners: {0, 1, 4},
        ),
        orange,
      ),
      Part.detail('line', dash(430, 440, 500, 430)),
      Part.detail('line', dash(530, 600, 590, 590)),
      ground,
    ],
  ),
  (
    'purple',
    purple,
    [
      Part(
        'stem',
        poly([
          [490, 312],
          [534, 312],
          [548, 170],
          [504, 166],
        ]),
        brown,
      ),
      Part('leaf', ellipse(640, 210, 80, 38, rot: -20), green),
      ...grapes(),
      ground,
    ],
  ),
  (
    'pink',
    pink,
    [
      Part(
        'ear',
        poly([
          [290, 346],
          [250, 150],
          [436, 270],
        ]),
        pink,
      ),
      Part(
        'ear',
        poly([
          [734, 346],
          [774, 150],
          [588, 270],
        ]),
        pink,
      ),
      Part('pig', circle(512, 550, 290), pink),
      Part('snout', ellipse(512, 640, 130, 92), darkPink),
      Part.detail('nostril', ellipse(466, 640, 20, 34)),
      Part.detail('nostril', ellipse(558, 640, 20, 34)),
      Part.detail('brow', brow(410, 470, 28, 36)),
      Part.detail('brow', brow(614, 470, 28, 36)),
      ground,
    ],
  ),
  (
    'brown',
    brown,
    [
      // Ears just touch the head (centre distance = sum of radii).
      for (final s in [-1, 1]) ...[
        Part('ear', circle(512 + s * 236, 312, 90), brown),
        Part('ear', circle(512 + s * 236, 312, 46), lightBrown),
      ],
      Part('bear', circle(512, 560, 260), brown),
      Part('muzzle', ellipse(512, 650, 130, 100), lightBrown),
      Part('nose', ellipse(512, 610, 50, 34), darkBrown),
      Part.detail('brow', brow(418, 490, 28, 36)),
      Part.detail('brow', brow(606, 490, 28, 36)),
      ground,
    ],
  ),
  (
    'black',
    black,
    [
      // The tail starts at the side of the body (a straight edge that only
      // touches it) and curls up.
      Part(
        'tail',
        smooth(
          [
            [704, 800],
            [800, 790],
            [855, 700],
            [850, 600],
            [895, 600],
            [905, 730],
            [830, 850],
            [700, 866],
          ],
          corners: {0, 3, 4, 7},
        ),
        black,
      ),
      Part(
        'ear',
        poly([
          [392, 250],
          [370, 110],
          [470, 196],
        ]),
        black,
      ),
      Part(
        'ear',
        poly([
          [632, 250],
          [654, 110],
          [554, 196],
        ]),
        black,
      ),
      Part(
        'body',
        smooth([
          [512, 490],
          [640, 530],
          [710, 680],
          [700, 860],
          [600, 930],
          [424, 930],
          [324, 860],
          [314, 680],
          [384, 530],
        ]),
        black,
      ),
      Part('head', circle(512, 340, 150), black),
      ground,
    ],
  ),
  (
    'white',
    white,
    [
      // A pale sky behind, so the white snowman shows on a white page.
      const Part('sky', 'M 64 64 L 960 64 L 960 880 L 64 880 Z', paleSky),
      const Part('snow', 'M 64 880 L 960 880 L 960 990 L 64 990 Z', white),
      Part('snowman', circle(512, 728, 150), white),
      Part('snowman', circle(512, 468, 110), white),
      Part('head', circle(512, 278, 80), white),
      Part(
        'nose',
        poly([
          [505, 262],
          [505, 308],
          [585, 290],
        ]),
        orange,
      ),
      Part(
        'hat',
        poly([
          [420, 200],
          [604, 200],
          [604, 170],
          [570, 170],
          [570, 80],
          [454, 80],
          [454, 170],
          [420, 170],
        ]),
        black,
      ),
      Part.detail('brow', brow(482, 262, 18, 26)),
      Part.detail('brow', brow(542, 262, 18, 26)),
      for (final y in [420, 480, 540])
        Part.detail('button', circle(512, y, 12)),
    ],
  ),
];

/// Play games for colours, in turn order; neighbouring colours start on
/// different ones (ADR-032).
const playGames = ['color_sort', 'picture_sort', 'color_memory'];

void main() {
  const root = 'assets/packs/script_latin';
  const enc = JsonEncoder.withIndent('  ');
  for (final (i, (name, color, parts)) in colors.indexed) {
    final id = 'colors_$name';
    final regions = parts.where((p) => !p.detail).toList();
    if (regions.where((p) => p.color == color).isEmpty) {
      throw StateError('$name: no part is $color');
    }
    // The card's colour first, then the others in the order they appear.
    final palette = {color, for (final p in regions) p.color}.toList();
    final page = {
      'id': 'page_$id',
      'theme': 'colors',
      'width': 1024,
      'height': 1024,
      'outlinePath': [
        for (final p in parts)
          if (p.outline || p.detail) p.path,
      ].join(' '),
      'regions': [
        for (final (j, p) in regions.indexed)
          {
            'id': 'r${j + 1}',
            'path': p.path,
            'targetColor': palette.indexOf(p.color),
            'label': p.label,
          },
      ],
      'palette': palette,
    };
    File('$root/pages/page_$id.json')
        .writeAsStringSync('${enc.convert(page)}\n');
    final card = {
      'id': id,
      'type': 'color',
      'world': 'colorLake',
      'order': i + 1,
      'display': '${name[0].toUpperCase()}${name.substring(1)}',
      'names': {'en': 'audio/colors/$name.m4a'},
      'coloringPageId': 'page_$id',
      'gameIds': [
        for (var k = 0; k < playGames.length; k++)
          playGames[(i + k) % playGames.length],
      ],
    };
    File('$root/cards/$id.json').writeAsStringSync('${enc.convert(card)}\n');
  }
  // Colour memory: find the pairs among the colour pictures; a match says
  // the colour's name.
  final faces = [for (final (name, _, _) in colors) 'colors_$name'];
  File('$root/games/color_memory.json').writeAsStringSync(
    '${enc.convert({
      'id': 'color_memory',
      'skill': 'colors',
      'roundsPerSession': 3,
      'levels': [
        for (final (l, pairs) in [3, 4, 6].indexed) {'level': l + 1, 'pairs': pairs, 'faces': faces},
      ],
    })}\n',
  );
  stdout.writeln('Wrote ${colors.length} colours to $root');
}
