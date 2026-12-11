// Generates the picture-card pack (FR-CNT-02 to 04): coloring pages and
// cards for animals, birds and fruits, from simple shapes.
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
  const Part(this.label, this.path, this.color, {this.outline = false});

  final String label;
  final String path;

  /// Index into the picture's palette: the colour-by-number target.
  final int color;

  /// Part of the bold outer outline (the big shapes, not details).
  final bool outline;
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
      Part('eye', ellipse(420, 530, 44, 58), 2),
      Part('eye', ellipse(604, 530, 44, 58), 2),
      Part('pupil', ellipse(420, 540, 22, 38), 3),
      Part('pupil', ellipse(604, 540, 22, 38), 3),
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
      Part('eye', circle(420, 470, 30), 3),
      Part('eye', circle(612, 470, 30), 3),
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
      Part('eye', ellipse(410, 465, 26, 36), 3),
      Part('eye', ellipse(614, 465, 26, 36), 3),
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
      Part('eye', ellipse(418, 478, 28, 36), 2),
      Part('eye', ellipse(606, 478, 28, 36), 2),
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
      Part('eye', circle(320, 480, 44), 2),
      Part('pupil', circle(328, 486, 24), 3),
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
      Part('eye', circle(722, 330, 56), 1),
      Part('eye', circle(302, 330, 56), 1),
      Part('pupil', circle(722, 342, 28), 2),
      Part('pupil', circle(302, 342, 28), 2),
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
      Part('eye', circle(448, 330, 24), 2),
      Part('eye', circle(576, 330, 24), 2),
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
      Part('eye', circle(422, 380, 78), 1),
      Part('eye', circle(602, 380, 78), 1),
      Part('pupil', circle(422, 390, 38), 2),
      Part('pupil', circle(602, 390, 38), 2),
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
      Part('eye', circle(398, 310, 24), 2),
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
      Part('eye', circle(522, 300, 34), 3),
      Part('pupil', circle(526, 304, 22), 4),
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
      Part('eye', circle(458, 290, 30), 1),
      Part('eye', circle(566, 290, 30), 1),
      Part('pupil', circle(462, 294, 22), 3),
      Part('pupil', circle(562, 294, 22), 3),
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
      Part('eye', circle(675, 392, 24), 3),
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
];

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : 'assets/packs/nature';
  Directory('$root/cards').createSync(recursive: true);
  Directory('$root/pages').createSync(recursive: true);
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
    final page = {
      'id': 'page_${pic.id}',
      'theme': pic.category,
      'width': 1024,
      'height': 1024,
      'outlinePath': [
        for (final p in pic.parts)
          if (p.outline) p.path,
      ].join(' '),
      'regions': [
        for (final (i, p) in pic.parts.indexed)
          {
            'id': 'r${i + 1}',
            'path': p.path,
            'targetColor': p.color,
            'label': p.label,
          },
      ],
      'palette': pic.palette,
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
      'gameIds': <String>[],
    };
    File('$root/cards/${pic.id}.json')
        .writeAsStringSync('${enc.convert(card)}\n');
  }
  stdout.writeln('Wrote ${pictures.length} pictures to $root');
}
