// Generates the picture-card pack (FR-CNT-02 to 04): coloring pages and
// cards for animals, birds, fruits, vegetables and vehicles, from simple shapes.
// Usage: dart run tool/gen_pictures.dart   (then tool/validate_content.dart)
//
// Pictures are authored here as shapes on a 1024 x 1024 page. Each part is
// one region. The painter draws every region edge on top of all fills, so a
// part must lie fully inside the part under it (eyes in a face) or only
// touch its neighbours (a stem on an apple), never half under another.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

typedef Pt = List<num>;

String _n(num v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

String _p(double x, double y) => '${_n(x)} ${_n(y)}';

/// A smooth closed curve through [pts] (Catmull-Rom as cubics). Indexes in
/// [corners] are sharp points (ear tips, tails).
String smooth(List<Pt> pts, {Set<int> corners = const {}}) {
  final n = pts.length;
  double x(int i) => pts[(i + n) % n][0].toDouble();
  double y(int i) => pts[(i + n) % n][1].toDouble();
  final b = StringBuffer('M ${_p(x(0), y(0))}');
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    final c1x = corners.contains(i) ? x(i) : x(i) + (x(i + 1) - x(i - 1)) / 6;
    final c1y = corners.contains(i) ? y(i) : y(i) + (y(i + 1) - y(i - 1)) / 6;
    final c2x = corners.contains(j) ? x(j) : x(j) - (x(j + 1) - x(i)) / 6;
    final c2y = corners.contains(j) ? y(j) : y(j) - (y(j + 1) - y(i)) / 6;
    b.write(' C ${_p(c1x, c1y)} ${_p(c2x, c2y)} ${_p(x(j), y(j))}');
  }
  b.write(' Z');
  return b.toString();
}

/// Straight-sided closed shape.
String poly(List<Pt> pts) {
  final b = StringBuffer('M ${_p(pts[0][0].toDouble(), pts[0][1].toDouble())}');
  for (final p in pts.skip(1)) {
    b.write(' L ${_p(p[0].toDouble(), p[1].toDouble())}');
  }
  b.write(' Z');
  return b.toString();
}

/// Ellipse as four cubics, turned by [rot] degrees about its centre.
String ellipse(num cx, num cy, num rx, num ry, {num rot = 0}) {
  const k = 0.5523;
  final a = rot * math.pi / 180;
  (double, double) t(double dx, double dy) => (
    cx + dx * math.cos(a) - dy * math.sin(a),
    cy + dx * math.sin(a) + dy * math.cos(a),
  );
  final rxd = rx.toDouble();
  final ryd = ry.toDouble();
  final segs = [
    [(rxd, 0.0), (rxd, ryd * k), (rxd * k, ryd), (0.0, ryd)],
    [(0.0, ryd), (-rxd * k, ryd), (-rxd, ryd * k), (-rxd, 0.0)],
    [(-rxd, 0.0), (-rxd, -ryd * k), (-rxd * k, -ryd), (0.0, -ryd)],
    [(0.0, -ryd), (rxd * k, -ryd), (rxd, -ryd * k), (rxd, 0.0)],
  ];
  final start = t(rxd, 0);
  final b = StringBuffer('M ${_p(start.$1, start.$2)}');
  for (final s in segs) {
    final c1 = t(s[1].$1, s[1].$2);
    final c2 = t(s[2].$1, s[2].$2);
    final e = t(s[3].$1, s[3].$2);
    b.write(' C ${_p(c1.$1, c1.$2)} ${_p(c2.$1, c2.$2)} ${_p(e.$1, e.$2)}');
  }
  b.write(' Z');
  return b.toString();
}

String circle(num cx, num cy, num r) => ellipse(cx, cy, r, r);

/// An eyebrow where an eye would be: a thin arc along the top of the
/// ellipse ([cx], [cy], [rx], [ry]), inside the face under it. Animals and
/// birds have brows, not eyes, so pictures of living things stay minimal
/// (ADR-026). Used as a [Part.detail]: drawn with the outline, which makes
/// it one dark line, and never a region to fill.
String brow(num cx, num cy, num rx, num ry) {
  final x = cx.toDouble();
  final y = cy.toDouble();
  final a = rx.toDouble();
  final b = ry.toDouble();
  const steps = 8;
  final outer = <String>[];
  final inner = <String>[];
  for (var i = 0; i <= steps; i++) {
    final t = math.pi * (1.2 + 0.6 * i / steps);
    final ox = x + a * 0.9 * math.cos(t);
    final oy = y + b * 0.9 * math.sin(t);
    outer.add(_p(ox, oy));
    inner.add(_p(ox, oy + 6));
  }
  return 'M ${outer.first} L ${outer.skip(1).join(' L ')}'
      ' L ${inner.reversed.join(' L ')} Z';
}

/// Lower half of a disc centred on ([cx], [cy]): a watermelon slice layer.
String halfDisc(num cx, num cy, num r) {
  const k = 0.5523;
  final x = cx.toDouble();
  final y = cy.toDouble();
  final rd = r.toDouble();
  return 'M ${_p(x - rd, y)} L ${_p(x + rd, y)}'
      ' C ${_p(x + rd, y + rd * k)} ${_p(x + rd * k, y + rd)} ${_p(x, y + rd)}'
      ' C ${_p(x - rd * k, y + rd)} ${_p(x - rd, y + rd * k)} ${_p(x - rd, y)}'
      ' Z';
}

class Part {
  const Part(this.label, this.path, this.color, {this.outline = false})
    : detail = false;

  /// A line drawn with the outline but never a region to fill (a brow).
  const Part.detail(this.label, this.path)
    : color = 0,
      outline = false,
      detail = true;

  final String label;
  final String path;

  /// Index into the picture's palette: the colour-by-number target.
  final int color;

  /// Part of the bold outer outline (the big shapes, not details).
  final bool outline;

  /// Drawn with the outline only; not a region.
  final bool detail;
}

class Picture {
  const Picture(
    this.category,
    this.name,
    this.display,
    this.palette,
    this.parts,
  );

  final String category;
  final String name;
  final String display;
  final List<String> palette;
  final List<Part> parts;

  String get id => '${category}_$name';
}

const black = '#212121';
const white = '#FFFFFF';

final pictures = <Picture>[
  // ---------------------------------------------------------------- animals
  Picture(
    'animals',
    'cat',
    'Cat',
    ['#FB8C00', '#F48FB1', '#7CB342', black],
    [
      Part(
        'head',
        smooth(
          [
            [230, 600],
            [250, 430],
            [300, 250],
            [420, 360],
            [512, 345],
            [604, 360],
            [724, 250],
            [774, 430],
            [794, 600],
            [720, 760],
            [512, 820],
            [304, 760],
          ],
          corners: {2, 6},
        ),
        0,
        outline: true,
      ),
      Part(
        'ear',
        poly([
          [312, 310],
          [385, 372],
          [292, 425],
        ]),
        1,
      ),
      Part(
        'ear',
        poly([
          [712, 310],
          [639, 372],
          [732, 425],
        ]),
        1,
      ),
      Part.detail('brow', brow(420, 530, 44, 58)),
      Part.detail('brow', brow(604, 530, 44, 58)),
      Part(
        'nose',
        poly([
          [476, 625],
          [548, 625],
          [512, 678],
        ]),
        1,
      ),
    ],
  ),
  Picture(
    'animals',
    'dog',
    'Dog',
    ['#A1887F', '#5D4037', '#D7CCC8', black, '#F06292'],
    [
      Part(
        'head',
        smooth(
          [
            [512, 240],
            [650, 260],
            [740, 300],
            [820, 310],
            [860, 400],
            [850, 560],
            [790, 600],
            [750, 540],
            [740, 640],
            [680, 760],
            [512, 810],
            [344, 760],
            [284, 640],
            [274, 540],
            [234, 600],
            [174, 560],
            [164, 400],
            [204, 310],
            [284, 300],
            [374, 260],
          ],
          corners: {7, 13},
        ),
        0,
        outline: true,
      ),
      Part('spot', ellipse(615, 460, 85, 75), 1),
      Part('muzzle', ellipse(512, 640, 150, 105), 2),
      Part.detail('brow', brow(420, 470, 30, 30)),
      Part.detail('brow', brow(612, 470, 30, 30)),
      Part('nose', ellipse(512, 590, 52, 36), 3),
      Part('tongue', ellipse(512, 700, 40, 30), 4),
    ],
  ),
  Picture(
    'animals',
    'pig',
    'Pig',
    ['#F8BBD0', '#F48FB1', '#AD1457', black],
    [
      Part(
        'head',
        smooth(
          [
            [512, 280],
            [620, 290],
            [700, 215],
            [722, 340],
            [790, 460],
            [780, 620],
            [700, 760],
            [512, 810],
            [324, 760],
            [244, 620],
            [234, 460],
            [302, 340],
            [324, 215],
            [404, 290],
          ],
          corners: {2, 12},
        ),
        0,
        outline: true,
      ),
      Part('snout', ellipse(512, 600, 125, 88), 1),
      Part('nostril', ellipse(468, 600, 24, 38), 2),
      Part('nostril', ellipse(556, 600, 24, 38), 2),
      Part.detail('brow', brow(410, 465, 26, 36)),
      Part.detail('brow', brow(614, 465, 26, 36)),
    ],
  ),
  Picture(
    'animals',
    'bear',
    'Bear',
    ['#A1887F', '#D7CCC8', '#4E342E'],
    [
      Part(
        'head',
        smooth([
          [512, 300],
          [600, 305],
          [650, 240],
          [722, 205],
          [795, 250],
          [800, 335],
          [760, 385],
          [800, 480],
          [790, 640],
          [700, 770],
          [512, 820],
          [324, 770],
          [234, 640],
          [224, 480],
          [264, 385],
          [224, 335],
          [229, 250],
          [302, 205],
          [374, 240],
          [424, 305],
        ]),
        0,
        outline: true,
      ),
      Part('ear', circle(724, 285, 42), 1),
      Part('ear', circle(300, 285, 42), 1),
      Part('muzzle', ellipse(512, 625, 135, 105), 1),
      Part('nose', ellipse(512, 580, 50, 36), 2),
      Part.detail('brow', brow(418, 478, 28, 36)),
      Part.detail('brow', brow(606, 478, 28, 36)),
    ],
  ),
  Picture(
    'animals',
    'fish',
    'Fish',
    ['#29B6F6', '#0288D1', white, black],
    [
      Part(
        'body',
        smooth(
          [
            [170, 512],
            [300, 380],
            [480, 330],
            [640, 380],
            [740, 470],
            [870, 350],
            [845, 512],
            [870, 674],
            [740, 554],
            [640, 644],
            [480, 694],
            [300, 644],
          ],
          corners: {4, 5, 7, 8},
        ),
        0,
        outline: true,
      ),
      Part(
        'tail',
        poly([
          [772, 482],
          [840, 398],
          [822, 512],
          [840, 626],
          [772, 542],
        ]),
        1,
      ),
      Part('fin', ellipse(520, 512, 62, 112), 1),
      Part.detail('brow', brow(320, 480, 44, 44)),
    ],
  ),
  Picture(
    'animals',
    'frog',
    'Frog',
    ['#66BB6A', white, black, '#F48FB1', '#E53935'],
    [
      Part(
        'head',
        smooth([
          [512, 420],
          [600, 410],
          [640, 300],
          [722, 250],
          [804, 300],
          [812, 400],
          [832, 520],
          [800, 660],
          [680, 770],
          [512, 800],
          [344, 770],
          [224, 660],
          [192, 520],
          [212, 400],
          [220, 300],
          [302, 250],
          [384, 300],
          [424, 410],
        ]),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(722, 330, 56, 56)),
      Part.detail('brow', brow(302, 330, 56, 56)),
      Part('cheek', ellipse(290, 565, 46, 34), 3),
      Part('cheek', ellipse(734, 565, 46, 34), 3),
      Part(
        'mouth',
        smooth(
          [
            [380, 615],
            [512, 690],
            [644, 615],
            [512, 745],
          ],
          corners: {0, 2},
        ),
        4,
      ),
    ],
  ),
  ...moreAnimals,
  // ------------------------------------------------------------------ birds
  Picture(
    'birds',
    'chick',
    'Chick',
    ['#FFEB3B', '#FB8C00', black, '#FDD835'],
    [
      Part(
        'foot',
        poly([
          [405, 835],
          [465, 835],
          [495, 895],
          [375, 895],
        ]),
        1,
        outline: true,
      ),
      Part(
        'foot',
        poly([
          [559, 835],
          [619, 835],
          [649, 895],
          [529, 895],
        ]),
        1,
        outline: true,
      ),
      Part(
        'body',
        smooth([
          [512, 230],
          [620, 260],
          [665, 370],
          [640, 450],
          [760, 520],
          [795, 650],
          [720, 780],
          [512, 830],
          [304, 780],
          [229, 650],
          [264, 520],
          [384, 450],
          [359, 370],
          [404, 260],
        ]),
        0,
        outline: true,
      ),
      Part(
        'beak',
        poly([
          [478, 392],
          [546, 392],
          [512, 448],
        ]),
        1,
      ),
      Part.detail('brow', brow(448, 330, 24, 24)),
      Part.detail('brow', brow(576, 330, 24, 24)),
      Part('wing', ellipse(355, 640, 58, 100, rot: 15), 3),
      Part('wing', ellipse(669, 640, 58, 100, rot: -15), 3),
    ],
  ),
  Picture(
    'birds',
    'owl',
    'Owl',
    ['#8D6E63', white, '#4E342E', '#FB8C00', '#D7CCC8'],
    [
      Part(
        'body',
        smooth(
          [
            [512, 260],
            [640, 250],
            [720, 170],
            [730, 300],
            [780, 450],
            [770, 650],
            [690, 790],
            [512, 830],
            [334, 790],
            [254, 650],
            [244, 450],
            [294, 300],
            [304, 170],
            [384, 250],
          ],
          corners: {2, 12},
        ),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(422, 380, 78, 78)),
      Part.detail('brow', brow(602, 380, 78, 78)),
      Part(
        'beak',
        poly([
          [488, 452],
          [536, 452],
          [512, 512],
        ]),
        3,
      ),
      Part('belly', ellipse(512, 672, 160, 135), 4),
    ],
  ),
  Picture(
    'birds',
    'duck',
    'Duck',
    [white, '#FB8C00', black, '#B0BEC5', '#4FC3F7'],
    [
      Part('water', ellipse(530, 840, 400, 70), 4, outline: true),
      Part(
        'beak',
        poly([
          [302, 318],
          [195, 342],
          [190, 378],
          [300, 392],
        ]),
        1,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [300, 255],
            [400, 215],
            [482, 268],
            [500, 360],
            [470, 470],
            [600, 480],
            [760, 470],
            [860, 420],
            [830, 560],
            [760, 700],
            [560, 770],
            [380, 745],
            [300, 660],
            [320, 560],
            [350, 462],
            [285, 400],
          ],
          corners: {7},
        ),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(398, 310, 24, 24)),
      Part(
        'wing',
        smooth([
          [520, 590],
          [640, 550],
          [760, 575],
          [700, 675],
          [560, 690],
        ]),
        3,
      ),
    ],
  ),
  Picture(
    'birds',
    'parrot',
    'Parrot',
    ['#E53935', '#43A047', '#FDD835', white, black],
    [
      Part(
        'beak',
        poly([
          [425, 280],
          [350, 300],
          [338, 352],
          [378, 392],
          [428, 362],
        ]),
        2,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [512, 200],
            [600, 230],
            [640, 320],
            [630, 420],
            [660, 560],
            [640, 700],
            [590, 780],
            [620, 900],
            [530, 900],
            [520, 790],
            [430, 700],
            [400, 560],
            [410, 420],
            [420, 300],
            [440, 230],
          ],
          corners: {6, 7, 8, 9},
        ),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(522, 300, 34, 34)),
      Part(
        'wing',
        smooth([
          [470, 460],
          [590, 470],
          [612, 600],
          [560, 715],
          [462, 620],
        ]),
        1,
      ),
    ],
  ),
  Picture(
    'birds',
    'penguin',
    'Penguin',
    ['#263238', white, '#FB8C00', black],
    [
      Part(
        'foot',
        poly([
          [410, 815],
          [490, 815],
          [500, 880],
          [400, 880],
        ]),
        2,
        outline: true,
      ),
      Part(
        'foot',
        poly([
          [534, 815],
          [614, 815],
          [624, 880],
          [524, 880],
        ]),
        2,
        outline: true,
      ),
      Part(
        'body',
        smooth([
          [512, 200],
          [640, 250],
          [700, 400],
          [720, 600],
          [680, 760],
          [512, 830],
          [344, 760],
          [304, 600],
          [324, 400],
          [384, 250],
        ]),
        0,
        outline: true,
      ),
      Part(
        'belly',
        smooth([
          [512, 335],
          [600, 385],
          [640, 560],
          [600, 735],
          [512, 785],
          [424, 735],
          [384, 560],
          [424, 385],
        ]),
        1,
      ),
      Part.detail('brow', brow(458, 290, 30, 30)),
      Part.detail('brow', brow(566, 290, 30, 30)),
      Part(
        'beak',
        poly([
          [484, 380],
          [540, 380],
          [512, 430],
        ]),
        2,
      ),
    ],
  ),
  Picture(
    'birds',
    'robin',
    'Robin',
    ['#8D6E63', '#FF7043', '#FDD835', black, '#6D4C41'],
    [
      Part(
        'beak',
        poly([
          [752, 398],
          [845, 425],
          [750, 452],
        ]),
        2,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [620, 300],
            [720, 330],
            [760, 420],
            [740, 520],
            [680, 620],
            [560, 680],
            [420, 690],
            [300, 745],
            [235, 720],
            [320, 640],
            [340, 540],
            [400, 440],
            [500, 360],
            [560, 310],
          ],
          corners: {7, 8},
        ),
        0,
        outline: true,
      ),
      Part(
        'breast',
        smooth([
          [700, 470],
          [715, 545],
          [650, 620],
          [545, 650],
          [528, 565],
          [605, 480],
        ]),
        1,
      ),
      Part.detail('brow', brow(675, 392, 24, 24)),
      Part(
        'wing',
        smooth([
          [395, 525],
          [515, 512],
          [488, 600],
          [382, 625],
        ]),
        4,
      ),
    ],
  ),
  ...moreBirds,
  // ----------------------------------------------------------------- fruits
  Picture(
    'fruits',
    'apple',
    'Apple',
    ['#E53935', '#6D4C41', '#43A047', '#FFCDD2'],
    [
      Part(
        'stem',
        poly([
          [490, 334],
          [492, 200],
          [536, 196],
          [534, 334],
        ]),
        1,
        outline: true,
      ),
      Part('leaf', ellipse(625, 200, 72, 34, rot: -25), 2, outline: true),
      Part(
        'apple',
        smooth([
          [512, 330],
          [640, 272],
          [780, 340],
          [822, 520],
          [760, 720],
          [640, 840],
          [512, 812],
          [384, 840],
          [264, 720],
          [202, 520],
          [244, 340],
          [384, 272],
        ]),
        0,
        outline: true,
      ),
      Part('shine', ellipse(370, 460, 40, 78, rot: 20), 3),
    ],
  ),
  Picture(
    'fruits',
    'orange',
    'Orange',
    ['#FB8C00', '#43A047', '#FFCC80'],
    [
      Part('leaf', ellipse(585, 222, 80, 36, rot: -20), 1, outline: true),
      Part('orange', circle(512, 565, 300), 0, outline: true),
      Part('shine', ellipse(390, 450, 44, 80, rot: 25), 2),
    ],
  ),
  Picture(
    'fruits',
    'strawberry',
    'Strawberry',
    ['#E53935', '#43A047', '#FFEB3B', '#6D4C41'],
    [
      Part(
        'stem',
        poly([
          [490, 150],
          [534, 150],
          [534, 214],
          [490, 214],
        ]),
        3,
        outline: true,
      ),
      Part(
        'leaves',
        poly([
          [384, 282],
          [420, 225],
          [470, 262],
          [512, 210],
          [554, 262],
          [604, 225],
          [640, 282],
          [512, 302],
        ]),
        1,
        outline: true,
      ),
      Part(
        'berry',
        smooth(
          [
            [512, 302],
            [640, 282],
            [760, 332],
            [780, 450],
            [720, 620],
            [620, 760],
            [512, 840],
            [404, 760],
            [304, 620],
            [244, 450],
            [264, 332],
            [384, 282],
          ],
          corners: {6},
        ),
        0,
        outline: true,
      ),
      Part('seed', ellipse(430, 420, 22, 28), 2),
      Part('seed', ellipse(594, 420, 22, 28), 2),
      Part('seed', ellipse(512, 520, 22, 28), 2),
      Part('seed', ellipse(400, 590, 22, 28), 2),
      Part('seed', ellipse(624, 590, 22, 28), 2),
      Part('seed', ellipse(512, 680, 22, 28), 2),
    ],
  ),
  Picture(
    'fruits',
    'pear',
    'Pear',
    ['#C0CA33', '#6D4C41', '#43A047', '#F0F4C3'],
    [
      Part(
        'stem',
        poly([
          [490, 170],
          [534, 170],
          [534, 256],
          [490, 256],
        ]),
        1,
        outline: true,
      ),
      Part('leaf', ellipse(612, 182, 70, 32, rot: -25), 2, outline: true),
      Part(
        'pear',
        smooth([
          [512, 252],
          [580, 280],
          [610, 400],
          [700, 520],
          [760, 660],
          [700, 800],
          [512, 850],
          [324, 800],
          [264, 660],
          [324, 520],
          [414, 400],
          [444, 280],
        ]),
        0,
        outline: true,
      ),
      Part('shine', ellipse(400, 640, 36, 80, rot: 15), 3),
    ],
  ),
  Picture(
    'fruits',
    'grapes',
    'Grapes',
    ['#8E24AA', '#6D4C41', '#43A047'],
    [
      Part(
        'stem',
        poly([
          [490, 230],
          [534, 230],
          [534, 318],
          [490, 318],
        ]),
        1,
        outline: true,
      ),
      Part('leaf', ellipse(625, 250, 88, 40, rot: -15), 2, outline: true),
      for (final (x, y) in [
        (320, 380),
        (448, 380),
        (576, 380),
        (704, 380),
        (384, 490),
        (512, 490),
        (640, 490),
        (448, 600),
        (576, 600),
        (512, 710),
      ])
        Part('grape', circle(x, y, 62), 0, outline: true),
    ],
  ),
  Picture(
    'fruits',
    'watermelon',
    'Watermelon',
    ['#43A047', '#F1F8E9', '#EF5350', black],
    [
      Part('rind', halfDisc(512, 330, 420), 0, outline: true),
      Part('white', halfDisc(512, 330, 380), 1),
      Part('flesh', halfDisc(512, 330, 340), 2),
      Part('seed', ellipse(400, 430, 22, 32), 3),
      Part('seed', ellipse(512, 470, 22, 32), 3),
      Part('seed', ellipse(624, 430, 22, 32), 3),
      Part('seed', ellipse(450, 570, 22, 32), 3),
      Part('seed', ellipse(574, 570, 22, 32), 3),
      Part('seed', ellipse(512, 610, 22, 32), 3),
    ],
  ),
  ...moreFruits,
  ...moreVegetables,
  ...moreVehicles,
  ...moreForLetters,
];

/// Mirror of [pts] across the page's vertical centre line.
List<Pt> mirror(List<Pt> pts) => [
  for (final p in pts) [1024 - p[0], p[1]],
];

/// The bear's head, reused by the panda.
const bearHead = <Pt>[
  [512, 300],
  [600, 305],
  [650, 240],
  [722, 205],
  [795, 250],
  [800, 335],
  [760, 385],
  [800, 480],
  [790, 640],
  [700, 770],
  [512, 820],
  [324, 770],
  [234, 640],
  [224, 480],
  [264, 385],
  [224, 335],
  [229, 250],
  [302, 205],
  [374, 240],
  [424, 305],
];

final moreAnimals = <Picture>[
  Picture(
    'animals',
    'rabbit',
    'Rabbit',
    ['#BDBDBD', '#F48FB1', black],
    [
      Part(
        'head',
        smooth([
          [260, 620],
          [280, 480],
          [340, 420],
          [322, 300],
          [332, 160],
          [385, 108],
          [432, 160],
          [442, 300],
          [452, 400],
          [512, 390],
          [572, 400],
          [582, 300],
          [592, 160],
          [639, 108],
          [692, 160],
          [702, 300],
          [684, 420],
          [744, 480],
          [764, 620],
          [700, 760],
          [512, 810],
          [324, 760],
        ]),
        0,
        outline: true,
      ),
      Part(
        'ear',
        smooth([
          [385, 165],
          [412, 215],
          [412, 330],
          [385, 368],
          [358, 330],
          [358, 215],
        ]),
        1,
      ),
      Part(
        'ear',
        smooth(
          mirror([
            [385, 165],
            [412, 215],
            [412, 330],
            [385, 368],
            [358, 330],
            [358, 215],
          ]),
        ),
        1,
      ),
      Part.detail('brow', brow(430, 560, 26, 36)),
      Part.detail('brow', brow(594, 560, 26, 36)),
      Part('nose', ellipse(512, 650, 36, 26), 1),
    ],
  ),
  Picture(
    'animals',
    'mouse',
    'Mouse',
    ['#9E9E9E', '#F48FB1', black],
    [
      Part(
        'head',
        smooth(
          [
            [512, 360],
            [600, 365],
            [640, 300],
            [700, 200],
            [800, 180],
            [860, 260],
            [840, 370],
            [760, 420],
            [740, 520],
            [680, 680],
            [512, 800],
            [344, 680],
            [284, 520],
            [264, 420],
            [184, 370],
            [164, 260],
            [224, 180],
            [324, 200],
            [384, 300],
            [424, 365],
          ],
          corners: {10},
        ),
        0,
        outline: true,
      ),
      Part('ear', circle(775, 290, 52), 1),
      Part('ear', circle(249, 290, 52), 1),
      Part.detail('brow', brow(440, 480, 24, 32)),
      Part.detail('brow', brow(584, 480, 24, 32)),
      Part('cheek', ellipse(392, 590, 36, 26), 1),
      Part('cheek', ellipse(632, 590, 36, 26), 1),
      Part('nose', circle(512, 730, 26), 2),
    ],
  ),
  Picture(
    'animals',
    'lion',
    'Lion',
    ['#FB8C00', '#FFD54F', '#FFF3E0', black, '#6D4C41'],
    [
      Part(
        'mane',
        smooth([
          for (var i = 0; i < 16; i++)
            [
              512 + (i.isEven ? 360 : 315) * math.cos(i * math.pi / 8),
              520 + (i.isEven ? 360 : 315) * math.sin(i * math.pi / 8),
            ],
        ]),
        0,
        outline: true,
      ),
      Part('face', circle(512, 540, 220), 1),
      Part('muzzle', ellipse(512, 625, 110, 80), 2),
      Part.detail('brow', brow(440, 490, 24, 32)),
      Part.detail('brow', brow(584, 490, 24, 32)),
      Part(
        'nose',
        poly([
          [480, 580],
          [544, 580],
          [512, 625],
        ]),
        4,
      ),
    ],
  ),
  Picture(
    'animals',
    'panda',
    'Panda',
    [white, black],
    [
      Part('head', smooth(bearHead), 0, outline: true),
      Part('ear', circle(724, 285, 42), 1),
      Part('ear', circle(300, 285, 42), 1),
      Part('patch', ellipse(422, 485, 55, 72, rot: 30), 1),
      Part('patch', ellipse(602, 485, 55, 72, rot: -30), 1),
      Part.detail('brow', brow(428, 475, 22, 22)),
      Part.detail('brow', brow(596, 475, 22, 22)),
      Part('nose', ellipse(512, 610, 44, 30), 1),
    ],
  ),
];

/// A point [r] from the peacock's fan centre at [deg] degrees.
Pt fanPoint(num deg, num r) => [
  512 + r * math.cos(deg * math.pi / 180),
  600 - r * math.sin(deg * math.pi / 180),
];

final moreBirds = <Picture>[
  Picture(
    'birds',
    'hen',
    'Hen',
    ['#FFF8E1', '#E53935', '#FB8C00', black, '#FFE0B2'],
    [
      Part(
        'comb',
        poly([
          [652, 248],
          [662, 190],
          [690, 218],
          [712, 172],
          [736, 214],
          [762, 196],
          [768, 268],
          [720, 232],
        ]),
        1,
        outline: true,
      ),
      Part(
        'beak',
        poly([
          [775, 330],
          [850, 355],
          [772, 382],
        ]),
        2,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [250, 330],
            [330, 420],
            [450, 450],
            [560, 420],
            [600, 330],
            [640, 250],
            [720, 230],
            [770, 280],
            [780, 370],
            [760, 470],
            [720, 600],
            [620, 720],
            [460, 760],
            [320, 700],
            [250, 580],
            [230, 450],
          ],
          corners: {0},
        ),
        0,
        outline: true,
      ),
      Part('wattle', ellipse(745, 412, 22, 30), 1),
      Part.detail('brow', brow(705, 300, 22, 22)),
      Part(
        'wing',
        smooth([
          [380, 520],
          [520, 500],
          [600, 560],
          [520, 650],
          [400, 640],
        ]),
        4,
      ),
    ],
  ),
  Picture(
    'birds',
    'swan',
    'Swan',
    [white, '#FB8C00', black, '#ECEFF1', '#4FC3F7'],
    [
      Part('water', ellipse(580, 815, 380, 60), 4, outline: true),
      Part(
        'beak',
        poly([
          [300, 250],
          [218, 275],
          [296, 298],
        ]),
        1,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [290, 240],
            [340, 195],
            [400, 215],
            [415, 290],
            [392, 370],
            [365, 450],
            [375, 530],
            [450, 560],
            [600, 520],
            [760, 500],
            [880, 430],
            [850, 580],
            [760, 700],
            [560, 745],
            [400, 725],
            [310, 650],
            [300, 560],
            [312, 470],
            [338, 370],
            [345, 300],
            [300, 298],
          ],
          corners: {10},
        ),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(352, 250, 22, 22)),
      Part(
        'wing',
        smooth([
          [520, 600],
          [660, 560],
          [800, 560],
          [740, 660],
          [580, 685],
        ]),
        3,
      ),
    ],
  ),
  Picture(
    'birds',
    'toucan',
    'Toucan',
    ['#263238', '#FDD835', '#FB8C00', '#29B6F6', black],
    [
      Part(
        'beak',
        smooth(
          [
            [632, 292],
            [760, 295],
            [862, 365],
            [760, 390],
            [640, 392],
          ],
          corners: {0, 2, 4},
        ),
        2,
        outline: true,
      ),
      Part(
        'body',
        smooth(
          [
            [480, 250],
            [560, 240],
            [620, 280],
            [640, 360],
            [620, 480],
            [600, 620],
            [560, 760],
            [520, 880],
            [460, 880],
            [450, 760],
            [420, 620],
            [410, 480],
            [420, 340],
          ],
          corners: {7, 8},
        ),
        0,
        outline: true,
      ),
      Part(
        'chest',
        smooth([
          [500, 390],
          [590, 400],
          [600, 490],
          [550, 550],
          [480, 510],
          [470, 430],
        ]),
        1,
      ),
      Part.detail('brow', brow(560, 318, 36, 36)),
    ],
  ),
  Picture(
    'birds',
    'peacock',
    'Peacock',
    ['#26A69A', '#1E88E5', '#1565C0', '#FB8C00', black],
    [
      Part(
        'tail',
        smooth([
          [112, 600],
          [150, 400],
          [280, 240],
          [512, 180],
          [744, 240],
          [874, 400],
          [912, 600],
          [700, 660],
          [512, 672],
          [324, 660],
        ]),
        0,
        outline: true,
      ),
      for (final deg in [160, 135, 112, 68, 45, 20])
        Part(
          'spot',
          circle(fanPoint(deg, 320)[0], fanPoint(deg, 320)[1], 40),
          1,
        ),
      Part(
        'body',
        smooth([
          [512, 330],
          [560, 350],
          [565, 420],
          [545, 480],
          [600, 560],
          [610, 620],
          [512, 652],
          [414, 620],
          [424, 560],
          [479, 480],
          [459, 420],
          [464, 350],
        ]),
        2,
      ),
      Part(
        'beak',
        poly([
          [560, 362],
          [612, 380],
          [560, 406],
        ]),
        3,
      ),
      Part.detail('brow', brow(520, 375, 22, 22)),
    ],
  ),
];

final moreFruits = <Picture>[
  Picture(
    'fruits',
    'banana',
    'Banana',
    ['#FDD835', '#6D4C41'],
    [
      Part(
        'stem',
        poly([
          [858, 338],
          [892, 250],
          [936, 266],
          [902, 340],
        ]),
        1,
        outline: true,
      ),
      Part(
        'banana',
        smooth(
          [
            [190, 330],
            [240, 520],
            [380, 660],
            [560, 700],
            [740, 620],
            [850, 460],
            [880, 330],
            [800, 420],
            [680, 560],
            [540, 600],
            [380, 560],
            [270, 430],
          ],
          corners: {0, 6},
        ),
        0,
        outline: true,
      ),
    ],
  ),
  Picture(
    'fruits',
    'cherries',
    'Cherries',
    ['#C62828', '#6D4C41', '#43A047', '#EF9A9A'],
    [
      Part(
        'stem',
        poly([
          [370, 545],
          [540, 245],
          [575, 262],
          [402, 550],
        ]),
        1,
        outline: true,
      ),
      Part(
        'stem',
        poly([
          [640, 575],
          [560, 262],
          [592, 252],
          [672, 578],
        ]),
        1,
        outline: true,
      ),
      Part('leaf', ellipse(680, 236, 88, 38, rot: -20), 2, outline: true),
      Part('cherry', circle(380, 650, 110), 0, outline: true),
      Part('cherry', circle(650, 685, 110), 0, outline: true),
      Part('shine', ellipse(338, 612, 24, 40, rot: 25), 3),
      Part('shine', ellipse(608, 647, 24, 40, rot: 25), 3),
    ],
  ),
  Picture(
    'fruits',
    'pineapple',
    'Pineapple',
    ['#FFB300', '#43A047', '#F57C00'],
    [
      Part(
        'leaves',
        poly([
          [430, 372],
          [400, 250],
          [460, 300],
          [470, 160],
          [512, 280],
          [554, 160],
          [564, 300],
          [624, 250],
          [594, 372],
          [512, 362],
        ]),
        1,
        outline: true,
      ),
      Part('pineapple', ellipse(512, 620, 200, 260), 0, outline: true),
      for (final (x, y) in [
        (452, 470),
        (572, 470),
        (392, 580),
        (512, 580),
        (632, 580),
        (452, 690),
        (572, 690),
        (512, 795),
      ])
        Part(
          'scale',
          poly([
            [x, y - 36],
            [x + 36, y],
            [x, y + 36],
            [x - 36, y],
          ]),
          2,
        ),
    ],
  ),
  Picture(
    'fruits',
    'lemon',
    'Lemon',
    ['#FDD835', '#43A047', '#FFF9C4'],
    [
      Part('leaf', ellipse(700, 290, 70, 32, rot: -30), 1, outline: true),
      Part(
        'lemon',
        smooth(
          [
            [180, 520],
            [300, 340],
            [512, 280],
            [724, 340],
            [844, 520],
            [724, 700],
            [512, 760],
            [300, 700],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      Part('shine', ellipse(390, 440, 40, 72, rot: 60), 2),
    ],
  ),
];

/// Vegetables (FR-CNT-02): lines inside a shape (kernels, pumpkin ribs,
/// onion rings) are [Part.detail]s, so the child fills one big region.
final moreVegetables = <Picture>[
  Picture(
    'vegetables',
    'carrot',
    'Carrot',
    ['#FB8C00', '#43A047'],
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
        1,
        outline: true,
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
        0,
        outline: true,
      ),
      Part.detail('line', dash(430, 440, 500, 430)),
      Part.detail('line', dash(530, 600, 590, 590)),
    ],
  ),
  Picture(
    'vegetables',
    'tomato',
    'Tomato',
    ['#E53935', '#43A047', '#FFCDD2'],
    [
      Part('tomato', circle(512, 560, 300), 0, outline: true),
      Part(
        'leaves',
        poly([
          for (var i = 0; i < 10; i++)
            [
              512 + (i.isEven ? 100 : 45) * math.sin(i * math.pi / 5),
              370 - (i.isEven ? 100 : 45) * math.cos(i * math.pi / 5),
            ],
        ]),
        1,
        outline: true,
      ),
      Part('shine', ellipse(380, 560, 40, 80, rot: 20), 2),
    ],
  ),
  Picture(
    'vegetables',
    'corn',
    'Corn',
    ['#FDD835', '#43A047'],
    [
      Part('leaf', ellipse(260, 600, 55, 210, rot: 20), 1, outline: true),
      Part('leaf', ellipse(764, 600, 55, 210, rot: -20), 1, outline: true),
      Part('corn', ellipse(512, 480, 130, 320), 0, outline: true),
      for (final y in [290, 370, 450, 530, 610, 690])
        for (final x in [452, 512, 572])
          Part.detail('kernel', circle(x, y, 22)),
    ],
  ),
  Picture(
    'vegetables',
    'pumpkin',
    'Pumpkin',
    ['#F57C00', '#6D4C41'],
    [
      Part(
        'stem',
        poly([
          [486, 180],
          [540, 170],
          [548, 300],
          [476, 300],
        ]),
        1,
        outline: true,
      ),
      Part(
        'pumpkin',
        smooth([
          [512, 300],
          [700, 290],
          [850, 400],
          [880, 580],
          [800, 760],
          [512, 820],
          [224, 760],
          [144, 580],
          [174, 400],
          [324, 290],
        ]),
        0,
        outline: true,
      ),
      Part.detail('rib', ellipse(512, 560, 110, 250)),
      Part.detail('rib', ellipse(512, 560, 250, 245)),
    ],
  ),
  Picture(
    'vegetables',
    'eggplant',
    'Eggplant',
    ['#6A1B9A', '#43A047', '#CE93D8'],
    [
      Part(
        'stem',
        poly([
          [490, 150],
          [534, 150],
          [534, 252],
          [490, 252],
        ]),
        1,
        outline: true,
      ),
      Part(
        'eggplant',
        smooth([
          [512, 250],
          [600, 270],
          [640, 380],
          [720, 560],
          [740, 720],
          [640, 850],
          [512, 870],
          [384, 830],
          [330, 700],
          [380, 520],
          [420, 380],
          [440, 270],
        ]),
        0,
        outline: true,
      ),
      Part(
        'cap',
        poly([
          [460, 290],
          [512, 272],
          [570, 290],
          [600, 400],
          [556, 360],
          [512, 420],
          [468, 360],
          [436, 400],
        ]),
        1,
      ),
      Part('shine', ellipse(440, 660, 36, 80, rot: 15), 2),
    ],
  ),
  Picture(
    'vegetables',
    'broccoli',
    'Broccoli',
    ['#2E7D32', '#9CCC65'],
    [
      Part(
        'stalk',
        poly([
          [424, 488],
          [600, 488],
          [580, 860],
          [444, 860],
        ]),
        1,
        outline: true,
      ),
      Part(
        'florets',
        smooth([
          [512, 170],
          [620, 200],
          [700, 180],
          [790, 260],
          [800, 380],
          [740, 470],
          [620, 495],
          [512, 485],
          [404, 495],
          [284, 470],
          [224, 380],
          [234, 260],
          [324, 180],
          [404, 200],
        ]),
        0,
        outline: true,
      ),
    ],
  ),
  Picture(
    'vegetables',
    'peas',
    'Peas',
    ['#43A047', '#AED581'],
    [
      Part(
        'pod',
        smooth(
          [
            [150, 540],
            [300, 410],
            [512, 380],
            [724, 410],
            [874, 540],
            [724, 650],
            [512, 670],
            [300, 650],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      for (final x in [330, 512, 694]) Part('pea', circle(x, 530, 70), 1),
    ],
  ),
  Picture(
    'vegetables',
    'mushroom',
    'Mushroom',
    ['#E53935', '#FFF3E0', '#FFFFFF'],
    [
      Part(
        'stem',
        smooth(
          [
            [404, 596],
            [620, 596],
            [660, 840],
            [512, 880],
            [364, 840],
          ],
          corners: {0, 1},
        ),
        1,
        outline: true,
      ),
      Part(
        'cap',
        smooth(
          [
            [160, 560],
            [240, 340],
            [512, 220],
            [784, 340],
            [864, 560],
            [512, 600],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      Part('spot', circle(400, 400, 50), 2),
      Part('spot', circle(620, 360, 44), 2),
      Part('spot', circle(700, 490, 36), 2),
      Part('spot', circle(300, 500, 32), 2),
    ],
  ),
  Picture(
    'vegetables',
    'potato',
    'Potato',
    ['#BC8A5F', '#8D6E63'],
    [
      Part(
        'potato',
        smooth([
          [300, 330],
          [520, 280],
          [760, 340],
          [860, 500],
          [800, 680],
          [560, 760],
          [320, 720],
          [180, 560],
        ]),
        0,
        outline: true,
      ),
      Part('spot', ellipse(380, 460, 26, 24), 1),
      Part('spot', ellipse(640, 420, 26, 24), 1),
      Part('spot', ellipse(560, 600, 26, 24), 1),
      Part('spot', ellipse(330, 620, 26, 24), 1),
      Part('spot', ellipse(740, 580, 26, 24), 1),
    ],
  ),
  Picture(
    'vegetables',
    'onion',
    'Onion',
    ['#AB47BC', '#43A047'],
    [
      Part(
        'sprout',
        poly([
          [488, 110],
          [536, 110],
          [530, 236],
          [494, 236],
        ]),
        1,
        outline: true,
      ),
      Part(
        'onion',
        smooth(
          [
            [512, 230],
            [600, 340],
            [760, 500],
            [780, 640],
            [680, 800],
            [512, 840],
            [344, 800],
            [244, 640],
            [264, 500],
            [424, 340],
          ],
          corners: {0},
        ),
        0,
        outline: true,
      ),
      Part.detail('ring', ellipse(512, 580, 110, 230)),
    ],
  ),
];

/// Vehicles (FR-CNT): side views. Wheels sit under the body, touching it,
/// so no edge crosses a filled region.
final moreVehicles = <Picture>[
  Picture(
    'vehicles',
    'car',
    'Car',
    ['#E53935', '#B3E5FC', '#424242', '#FFEB3B'],
    [
      Part(
        'car',
        poly([
          [150, 640],
          [874, 640],
          [874, 480],
          [700, 470],
          [620, 340],
          [380, 340],
          [300, 470],
          [150, 480],
        ]),
        0,
        outline: true,
      ),
      Part(
        'window',
        poly([
          [390, 375],
          [500, 375],
          [500, 465],
          [335, 465],
        ]),
        1,
      ),
      Part(
        'window',
        poly([
          [530, 375],
          [610, 375],
          [670, 465],
          [530, 465],
        ]),
        1,
      ),
      Part('light', ellipse(840, 530, 26, 30), 3),
      Part('wheel', circle(310, 700, 60), 2, outline: true),
      Part('wheel', circle(714, 700, 60), 2, outline: true),
    ],
  ),
  Picture(
    'vehicles',
    'bus',
    'Bus',
    ['#FDD835', '#B3E5FC', '#424242', '#FB8C00'],
    [
      Part(
        'bus',
        poly([
          [140, 300],
          [884, 300],
          [884, 700],
          [140, 700],
        ]),
        0,
        outline: true,
      ),
      for (final x in [190, 340, 490, 640])
        Part(
          'window',
          poly([
            [x, 360],
            [x + 120, 360],
            [x + 120, 480],
            [x, 480],
          ]),
          1,
        ),
      Part(
        'door',
        poly([
          [790, 360],
          [850, 360],
          [850, 690],
          [790, 690],
        ]),
        3,
      ),
      Part('wheel', circle(300, 760, 60), 2, outline: true),
      Part('wheel', circle(724, 760, 60), 2, outline: true),
    ],
  ),
  Picture(
    'vehicles',
    'truck',
    'Truck',
    ['#1E88E5', '#E53935', '#B3E5FC', '#424242'],
    [
      Part(
        'box',
        poly([
          [120, 300],
          [620, 300],
          [620, 660],
          [120, 660],
        ]),
        0,
        outline: true,
      ),
      Part(
        'cab',
        poly([
          [620, 420],
          [780, 420],
          [880, 540],
          [880, 660],
          [620, 660],
        ]),
        1,
        outline: true,
      ),
      Part(
        'window',
        poly([
          [650, 450],
          [760, 450],
          [830, 540],
          [650, 540],
        ]),
        2,
      ),
      for (final x in [260, 520, 780])
        Part('wheel', circle(x, 720, 60), 3, outline: true),
    ],
  ),
  Picture(
    'vehicles',
    'train',
    'Train',
    ['#43A047', '#E53935', '#B3E5FC', '#424242'],
    [
      Part(
        'chimney',
        poly([
          [250, 420],
          [250, 300],
          [330, 300],
          [330, 420],
        ]),
        1,
        outline: true,
      ),
      Part(
        'train',
        poly([
          [160, 420],
          [720, 420],
          [720, 300],
          [880, 300],
          [880, 680],
          [160, 680],
        ]),
        0,
        outline: true,
      ),
      Part(
        'window',
        poly([
          [750, 340],
          [850, 340],
          [850, 440],
          [750, 440],
        ]),
        2,
      ),
      for (final x in [260, 440, 760])
        Part('wheel', circle(x, 740, 60), 3, outline: true),
    ],
  ),
  Picture(
    'vehicles',
    'boat',
    'Boat',
    ['#8D6E63', '#FFFFFF', '#E53935', '#B3E5FC'],
    [
      Part(
        'mast',
        poly([
          [496, 180],
          [540, 180],
          [540, 560],
          [496, 560],
        ]),
        0,
        outline: true,
      ),
      Part(
        'sail',
        poly([
          [560, 210],
          [560, 520],
          [790, 520],
        ]),
        1,
        outline: true,
      ),
      Part(
        'sail',
        poly([
          [476, 250],
          [476, 520],
          [300, 520],
        ]),
        2,
        outline: true,
      ),
      Part(
        'hull',
        poly([
          [150, 560],
          [874, 560],
          [760, 760],
          [264, 760],
        ]),
        0,
        outline: true,
      ),
      for (final x in [400, 512, 624]) Part('window', circle(x, 650, 34), 3),
    ],
  ),
  Picture(
    'vehicles',
    'plane',
    'Plane',
    ['#ECEFF1', '#1E88E5', '#B3E5FC'],
    [
      Part(
        'wing',
        poly([
          [440, 432],
          [600, 432],
          [480, 200],
          [400, 200],
        ]),
        1,
        outline: true,
      ),
      Part(
        'wing',
        poly([
          [440, 608],
          [600, 608],
          [480, 840],
          [400, 840],
        ]),
        1,
        outline: true,
      ),
      Part(
        'tail',
        poly([
          [200, 469],
          [260, 453],
          [220, 300],
          [160, 300],
        ]),
        1,
        outline: true,
      ),
      Part('plane', ellipse(512, 520, 380, 90), 0, outline: true),
      for (final x in [560, 640, 720]) Part('window', circle(x, 500, 24), 2),
    ],
  ),
  Picture(
    'vehicles',
    'rocket',
    'Rocket',
    ['#ECEFF1', '#E53935', '#4FC3F7', '#FFB300'],
    [
      Part(
        'rocket',
        poly([
          [512, 150],
          [600, 280],
          [640, 560],
          [600, 760],
          [424, 760],
          [384, 560],
          [424, 280],
        ]),
        0,
        outline: true,
      ),
      Part(
        'fin',
        poly([
          [384, 560],
          [424, 760],
          [300, 820],
          [290, 660],
        ]),
        1,
        outline: true,
      ),
      Part(
        'fin',
        poly([
          [640, 560],
          [734, 660],
          [724, 820],
          [600, 760],
        ]),
        1,
        outline: true,
      ),
      Part(
        'flame',
        poly([
          [440, 760],
          [584, 760],
          [512, 900],
        ]),
        3,
        outline: true,
      ),
      Part('window', circle(512, 430, 64), 2),
    ],
  ),
  Picture(
    'vehicles',
    'submarine',
    'Submarine',
    ['#FDD835', '#B3E5FC', '#FB8C00'],
    [
      Part(
        'periscope',
        poly([
          [490, 300],
          [540, 300],
          [540, 200],
          [490, 200],
        ]),
        2,
        outline: true,
      ),
      Part(
        'periscope',
        poly([
          [540, 200],
          [600, 200],
          [600, 250],
          [540, 250],
        ]),
        2,
        outline: true,
      ),
      Part(
        'tower',
        poly([
          [440, 403],
          [600, 405],
          [590, 300],
          [450, 300],
        ]),
        2,
        outline: true,
      ),
      Part('submarine', ellipse(512, 560, 360, 160), 0, outline: true),
      for (final x in [380, 512, 644]) Part('window', circle(x, 560, 40), 1),
    ],
  ),
  Picture(
    'vehicles',
    'tractor',
    'Tractor',
    ['#43A047', '#B3E5FC', '#424242', '#FDD835'],
    [
      Part(
        'pipe',
        poly([
          [716, 500],
          [764, 500],
          [764, 380],
          [716, 380],
        ]),
        2,
        outline: true,
      ),
      Part(
        'tractor',
        poly([
          [300, 620],
          [800, 620],
          [800, 500],
          [560, 500],
          [560, 300],
          [340, 300],
          [340, 500],
          [300, 500],
        ]),
        0,
        outline: true,
      ),
      Part(
        'window',
        poly([
          [380, 340],
          [520, 340],
          [520, 480],
          [380, 480],
        ]),
        1,
      ),
      Part('wheel', circle(400, 740, 120), 2, outline: true),
      Part('hub', circle(400, 740, 44), 3),
      Part('wheel', circle(700, 700, 80), 2, outline: true),
      Part('hub', circle(700, 700, 30), 3),
    ],
  ),
  Picture(
    'vehicles',
    'balloon',
    'Balloon',
    ['#E53935', '#FDD835', '#8D6E63'],
    [
      Part('balloon', circle(512, 400, 260), 0, outline: true),
      Part.detail('stripe', ellipse(512, 400, 110, 258)),
      Part.detail('rope', dash(420, 640, 452, 780)),
      Part.detail('rope', dash(604, 640, 572, 780)),
      Part(
        'basket',
        poly([
          [440, 780],
          [584, 780],
          [570, 880],
          [454, 880],
        ]),
        2,
        outline: true,
      ),
    ],
  ),
];

/// Pictures for letters that had none (I, J, K, N, U, V, X, Y, Z), so letter
/// to picture works for them: mostly a "things" group, plus the jellyfish
/// and zebra (animals, with brows) and the van (vehicles).
final moreForLetters = <Picture>[
  Picture(
    'animals',
    'zebra',
    'Zebra',
    ['#FAFAFA', '#424242', '#BDBDBD'],
    [
      Part(
        'ear',
        poly([
          [380, 230],
          [300, 100],
          [320, 330],
        ]),
        0,
        outline: true,
      ),
      Part(
        'ear',
        poly([
          [644, 230],
          [724, 100],
          [704, 330],
        ]),
        0,
        outline: true,
      ),
      Part(
        'zebra',
        smooth([
          [512, 200],
          [644, 230],
          [704, 330],
          [689, 500],
          [644, 700],
          [584, 820],
          [512, 840],
          [440, 820],
          [380, 700],
          [335, 500],
          [320, 330],
          [380, 230],
        ]),
        0,
        outline: true,
      ),
      // Stripes run right across the face, so none looks like an eye.
      Part('stripe', ellipse(512, 290, 130, 24), 1),
      Part('stripe', ellipse(512, 520, 150, 24), 1),
      Part('stripe', ellipse(512, 590, 130, 22), 1),
      Part('muzzle', ellipse(512, 720, 100, 80), 2),
      Part.detail('nose', circle(477, 740, 12)),
      Part.detail('nose', circle(547, 740, 12)),
      Part.detail('brow', brow(450, 420, 44, 30)),
      Part.detail('brow', brow(574, 420, 44, 30)),
    ],
  ),
  Picture(
    'things',
    'icecream',
    'Ice cream',
    ['#F8BBD0', '#D7A86E', '#E53935'],
    [
      Part(
        'cone',
        poly([
          [352, 500],
          [672, 500],
          [512, 900],
        ]),
        1,
        outline: true,
      ),
      Part.detail('line', dash(420, 600, 560, 760)),
      Part.detail('line', dash(604, 600, 464, 760)),
      Part(
        'scoop',
        smooth(
          [
            [342, 500],
            [350, 380],
            [420, 280],
            [512, 250],
            [604, 280],
            [674, 380],
            [682, 500],
          ],
          corners: {0, 6},
        ),
        0,
        outline: true,
      ),
      Part('cherry', circle(512, 206, 40), 2, outline: true),
    ],
  ),
  Picture(
    'animals',
    'jellyfish',
    'Jellyfish',
    ['#CE93D8', '#F3E5F5'],
    [
      Part(
        'jellyfish',
        smooth(
          [
            [262, 520],
            [300, 330],
            [512, 220],
            [724, 330],
            [762, 520],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      Part.detail('brow', brow(430, 420, 40, 30)),
      Part.detail('brow', brow(594, 420, 40, 30)),
      for (final x in [340, 450, 574, 684])
        Part('tentacle', ellipse(x, 650, 30, 120), 1, outline: true),
    ],
  ),
  Picture(
    'things',
    'kite',
    'Kite',
    ['#E53935', '#FDD835', '#1E88E5'],
    [
      Part(
        'kite',
        poly([
          [512, 150],
          [720, 420],
          [512, 420],
        ]),
        0,
        outline: true,
      ),
      Part(
        'kite',
        poly([
          [512, 150],
          [512, 420],
          [304, 420],
        ]),
        1,
        outline: true,
      ),
      Part(
        'kite',
        poly([
          [304, 420],
          [512, 420],
          [512, 690],
        ]),
        0,
        outline: true,
      ),
      Part(
        'kite',
        poly([
          [512, 420],
          [720, 420],
          [512, 690],
        ]),
        1,
        outline: true,
      ),
      Part.detail('tail', dash(512, 690, 560, 750)),
      Part(
        'bow',
        poly([
          [560, 750],
          [595, 780],
          [560, 810],
          [525, 780],
        ]),
        2,
        outline: true,
      ),
      Part.detail('tail', dash(560, 810, 480, 860)),
      Part(
        'bow',
        poly([
          [480, 860],
          [515, 890],
          [480, 920],
          [445, 890],
        ]),
        2,
        outline: true,
      ),
    ],
  ),
  Picture(
    'things',
    'nest',
    'Nest',
    ['#8D6E63', '#E3F2FD'],
    [
      for (final x in [400, 512, 624])
        Part('egg', ellipse(x, 480, 56, 80), 1, outline: true),
      Part('nest', halfDisc(512, 560, 300), 0, outline: true),
      Part.detail('twig', dash(300, 640, 724, 640)),
      Part.detail('twig', dash(340, 740, 684, 740)),
    ],
  ),
  Picture(
    'things',
    'umbrella',
    'Umbrella',
    ['#E53935', '#6D4C41'],
    [
      Part(
        'umbrella',
        smooth(
          [
            [192, 520],
            [230, 340],
            [512, 200],
            [794, 340],
            [832, 520],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      Part.detail('rib', dash(512, 210, 380, 515)),
      Part.detail('rib', dash(512, 210, 644, 515)),
      Part(
        'handle',
        poly([
          [490, 520],
          [534, 520],
          [534, 800],
          [490, 800],
        ]),
        1,
        outline: true,
      ),
      Part(
        'hook',
        poly([
          [490, 800],
          [534, 800],
          [534, 860],
          [420, 860],
          [420, 780],
          [464, 780],
          [464, 816],
          [490, 816],
        ]),
        1,
        outline: true,
      ),
    ],
  ),
  Picture(
    'vehicles',
    'van',
    'Van',
    ['#29B6F6', '#E1F5FE', '#424242'],
    [
      Part(
        'van',
        poly([
          [150, 640],
          [874, 640],
          [874, 420],
          [760, 300],
          [150, 300],
        ]),
        0,
        outline: true,
      ),
      Part(
        'window',
        poly([
          [700, 330],
          [750, 330],
          [840, 430],
          [700, 430],
        ]),
        1,
      ),
      for (final x in [200, 360, 520])
        Part(
          'window',
          poly([
            [x, 340],
            [x + 120, 340],
            [x + 120, 430],
            [x, 430],
          ]),
          1,
        ),
      Part('wheel', circle(300, 700, 60), 2, outline: true),
      Part('wheel', circle(724, 700, 60), 2, outline: true),
    ],
  ),
  Picture(
    'things',
    'xylophone',
    'Xylophone',
    ['#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', '#6D4C41'],
    [
      for (final (i, h) in [460, 410, 360, 310, 260].indexed)
        Part(
          'bar',
          poly([
            [180 + i * 110, 500 - h / 2],
            [270 + i * 110, 500 - h / 2],
            [270 + i * 110, 500 + h / 2],
            [180 + i * 110, 500 + h / 2],
          ]),
          i,
          outline: true,
        ),
      Part.detail('stick', dash(800, 300, 700, 430)),
      Part('mallet', circle(830, 262, 44), 5, outline: true),
    ],
  ),
  Picture(
    'things',
    'yoyo',
    'Yo-yo',
    ['#43A047', '#FDD835'],
    [
      Part.detail(
        'string',
        poly([
          [506, 140],
          [518, 140],
          [518, 320],
          [506, 320],
        ]),
      ),
      Part.detail('loop', circle(512, 110, 30)),
      Part('yoyo', circle(512, 560, 240), 0, outline: true),
      Part('middle', circle(512, 560, 90), 1),
      Part.detail('groove', circle(512, 560, 170)),
    ],
  ),
];

/// The Play games of a picture card, in turn order.
List<String> playGamesOf(Picture pic) => [
  'picture_memory',
  'picture_sort',
  if (pic.category != 'things') 'odd_one_out',
];

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : 'assets/packs/nature';
  Directory('$root/cards').createSync(recursive: true);
  Directory('$root/pages').createSync(recursive: true);
  Directory('$root/games').createSync(recursive: true);
  const enc = JsonEncoder.withIndent('  ');
  File('$root/pack.json').writeAsStringSync(
    '${enc.convert({
      'id': 'nature',
      'type': 'pictures',
      'version': 1,
      'minAppVersion': '1.0.0',
      'worlds': ['natureGarden'],
    })}\n',
  );
  var order = 0;
  for (final pic in pictures) {
    order++;
    final regions = pic.parts.where((p) => !p.detail).toList();
    // Only colours some region uses, so colour by number never shows a
    // swatch with nothing to fill; targets are renumbered to match.
    final used = {for (final p in regions) p.color}.toList()..sort();
    final remap = {for (final (i, c) in used.indexed) c: i};
    final page = {
      'id': 'page_${pic.id}',
      'theme': pic.category,
      'width': 1024,
      'height': 1024,
      'outlinePath': [
        for (final p in pic.parts)
          if (p.outline || p.detail) p.path,
      ].join(' '),
      'regions': [
        for (final (i, p) in regions.indexed)
          {
            'id': 'r${i + 1}',
            'path': p.path,
            'targetColor': remap[p.color],
            'label': p.label,
          },
      ],
      'palette': [for (final c in used) pic.palette[c]],
    };
    File('$root/pages/page_${pic.id}.json')
        .writeAsStringSync('${enc.convert(page)}\n');
    final card = {
      'id': pic.id,
      'type': 'picture',
      'category': pic.category,
      'world': 'natureGarden',
      'order': order,
      'display': pic.display,
      'names': {'en': 'audio/${pic.category}/${pic.name}.m4a'},
      'coloringPageId': 'page_${pic.id}',
      // Play takes turns through these (ADR-032); neighbouring cards start
      // on different ones. Things are no group a child knows, so they skip
      // odd one out.
      'gameIds': [
        for (var k = 0; k < playGamesOf(pic).length; k++)
          playGamesOf(pic)[(order + k) % playGamesOf(pic).length],
      ],
    };
    File('$root/cards/${pic.id}.json')
        .writeAsStringSync('${enc.convert(card)}\n');
  }
  // Word cards (FR-CNT-01): short words spelled with the uppercase letter
  // cards, each shown and coloured as one of the pictures above. They sit on
  // the ABC map after Z.
  for (final (i, (word, picture)) in words.indexed) {
    final id = 'words_${word.toLowerCase()}';
    final card = {
      'id': id,
      'type': 'word',
      'category': 'words',
      'world': 'abcForest',
      'order': 101 + i,
      'display': word,
      'names': {'en': 'audio/words/${word.toLowerCase()}.m4a'},
      'letters': [for (final ch in word.split('')) 'latin_$ch'],
      'coloringPageId': 'page_$picture',
      'gameIds': ['word_picture'],
    };
    File('$root/cards/$id.json').writeAsStringSync('${enc.convert(card)}\n');
  }
  // Picture memory (Play for picture cards): faces are the cards of the
  // child's group, so animals match animals.
  final byGroup = <String, Map<String, List<String>>>{};
  for (final pic in pictures) {
    (byGroup[pic.category] ??= {'faces': []})['faces']!.add(pic.id);
  }
  File('$root/games/picture_memory.json').writeAsStringSync(
    '${enc.convert({
      'id': 'picture_memory',
      'skill': 'memory',
      'roundsPerSession': 3,
      'levels': [
        {'level': 1, 'pairs': 3},
        {'level': 2, 'pairs': 4},
        {'level': 3, 'pairs': 6},
      ],
      'byGroup': byGroup,
    })}\n',
  );
  // Picture sort (Play for picture cards, FR-CNT-04): drop each picture in
  // the bucket of its colour.
  File('$root/games/picture_sort.json').writeAsStringSync(
    '${enc.convert({
      'id': 'picture_sort',
      'skill': 'colors',
      'roundsPerSession': 3,
      'levels': [
        {'level': 1, 'colors': 2, 'perColor': 2},
        {'level': 2, 'colors': 3, 'perColor': 2},
        {'level': 3, 'colors': 4, 'perColor': 2},
      ],
      'colors': [
        // `card`: the colour card (Colors world) this colour belongs to.
        for (final (name, rgb, pics) in sortColors) {'name': name, 'rgb': rgb, 'card': 'colors_$name', 'pictures': pics},
      ],
    })}\n',
  );
  // Odd one out (FR-GAM-01, Play for picture cards): pictures of one group
  // and one of another; tap the odd one. Level 3 takes the odd one from a
  // group that is easy to mix up.
  File('$root/games/odd_one_out.json').writeAsStringSync(
    '${enc.convert({
      'id': 'odd_one_out',
      'skill': 'classification',
      'roundsPerSession': 3,
      'levels': [
        {'level': 1, 'choices': 3},
        {'level': 2, 'choices': 4},
        {'level': 3, 'choices': 4, 'near': true},
      ],
      'groups': {for (final e in byGroup.entries)
        if (e.key != 'things') e.key: e.value['faces']},
      'near': [
        ['fruits', 'vegetables'],
        ['animals', 'birds'],
      ],
    })}\n',
  );
  // Letter to picture (Play for letter cards that have pictures): the
  // letter is shown and spoken, the child taps the picture whose name
  // starts with it (B: bus, boat, bear).
  File('$root/games/letter_picture.json').writeAsStringSync(
    '${enc.convert({
      'id': 'letter_picture',
      'skill': 'letter sounds',
      'roundsPerSession': 3,
      'levels': [
        {'level': 1, 'choices': 2},
        {'level': 2, 'choices': 3},
        {'level': 3, 'choices': 4},
        // The last level shows the small letter (FR-DRG-02).
        {'level': 4, 'choices': 4, 'lowercase': true},
      ],
      'pairs': [
        for (final pic in pictures) {'word': 'latin_${pic.display[0].toUpperCase()}', 'picture': pic.id},
      ],
      // A lowercase letter plays its capital's pairs (ADR-044).
      'alias': {
        for (final l in {for (final pic in pictures) pic.display[0].toLowerCase()}.toList()..sort()) 'latin_lower_$l': 'latin_${l.toUpperCase()}',
      },
    })}\n',
  );
  // Sound safari (FR-GAM-01, Play for letter cards that have an animal or a
  // bird): the letter's sound is heard, never shown, and the child taps the
  // animal whose name starts with it. Levels 1 and 2 use animals only; a
  // letter with only birds (O, H, S, T) brings its birds in (ADR-059).
  const safariGroups = ['animals', 'birds'];
  final safari = [
    for (final pic in pictures)
      if (safariGroups.contains(pic.category)) pic,
  ];
  File('$root/games/sound_safari.json').writeAsStringSync(
    '${enc.convert({
      'id': 'sound_safari',
      'skill': 'phonics',
      'roundsPerSession': 3,
      'levels': [
        {
          'level': 1,
          'choices': 2,
          'groups': ['animals'],
        },
        {
          'level': 2,
          'choices': 3,
          'groups': ['animals'],
        },
        {'level': 3, 'choices': 4, 'groups': safariGroups},
      ],
      'pairs': [
        for (final pic in safari) {'letter': 'latin_${pic.display[0].toUpperCase()}', 'picture': pic.id, 'group': pic.category},
      ],
      // A lowercase letter plays its capital's animals (ADR-044).
      'alias': {
        for (final l in {for (final pic in safari) pic.display[0].toLowerCase()}.toList()..sort()) 'latin_lower_$l': 'latin_${l.toUpperCase()}',
      },
    })}\n',
  );
  // Word to picture (Play for word cards): read the word, tap its picture
  // among 2, 3 or 4.
  File('$root/games/word_picture.json').writeAsStringSync(
    '${enc.convert({
      'id': 'word_picture',
      'skill': 'reading',
      'roundsPerSession': 3,
      'levels': [
        {'level': 1, 'choices': 2},
        {'level': 2, 'choices': 3},
        {'level': 3, 'choices': 4},
      ],
      'pairs': [
        for (final (word, picture) in words) {'word': 'words_${word.toLowerCase()}', 'picture': picture},
      ],
    })}\n',
  );
  stdout.writeln('Wrote ${pictures.length} pictures to $root');
}

/// Word cards: the word (uppercase, A–Z only) and the picture it shows.
const words = [
  ('CAT', 'animals_cat'),
  ('DOG', 'animals_dog'),
  ('PIG', 'animals_pig'),
  ('HEN', 'birds_hen'),
  ('OWL', 'birds_owl'),
  ('BEAR', 'animals_bear'),
  ('FISH', 'animals_fish'),
  ('FROG', 'animals_frog'),
  ('DUCK', 'birds_duck'),
  ('LION', 'animals_lion'),
  ('CAR', 'vehicles_car'),
  ('BUS', 'vehicles_bus'),
  ('BOAT', 'vehicles_boat'),
  ('CORN', 'vegetables_corn'),
  ('PEAS', 'vegetables_peas'),
];

/// A short straight line from ([x1], [y1]) to ([x2], [y2]), 6 units thick:
/// a [Part.detail] mark such as the ridges on a carrot.
String dash(num x1, num y1, num x2, num y2) => poly([
  [x1, y1],
  [x2, y2],
  [x2, y2 + 6],
  [x1, y1 + 6],
]);

/// Picture sort colours: name (spoken), bucket colour, and the pictures
/// whose main colour it is.
const sortColors = [
  (
    'red',
    '#E53935',
    [
      'fruits_apple',
      'fruits_strawberry',
      'fruits_cherries',
      'vegetables_tomato',
      'vegetables_mushroom',
      'vehicles_car',
      'vehicles_balloon',
    ],
  ),
  (
    'yellow',
    '#FDD835',
    [
      'fruits_banana',
      'fruits_lemon',
      'vegetables_corn',
      'vehicles_bus',
      'vehicles_submarine',
      'birds_chick',
    ],
  ),
  (
    'green',
    '#43A047',
    [
      'animals_frog',
      'vegetables_peas',
      'vegetables_broccoli',
      'vehicles_train',
      'vehicles_tractor',
    ],
  ),
  (
    'orange',
    '#FB8C00',
    ['fruits_orange', 'vegetables_carrot', 'vegetables_pumpkin', 'animals_cat'],
  ),
  (
    'purple',
    '#8E24AA',
    ['fruits_grapes', 'vegetables_eggplant', 'vegetables_onion'],
  ),
  // Added with the colour cards (ADR-043), so all ten colours have
  // pictures to sort. The penguin is black and white; it counts as black.
  ('blue', '#1E88E5', ['vehicles_truck', 'animals_fish', 'vehicles_van']),
  ('pink', '#F48FB1', ['animals_pig', 'things_icecream']),
  (
    'brown',
    '#795548',
    ['animals_bear', 'birds_owl', 'vegetables_potato', 'things_nest'],
  ),
  ('black', '#212121', ['birds_toucan', 'birds_penguin']),
  ('white', '#FFFFFF', ['birds_swan', 'birds_duck']),
];
