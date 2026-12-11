// Generates the pictures for letters' picture words (FR-TRC-01) that no
// picture card already draws: a coloring page per word, built from simple
// shapes like the picture cards (tool/gen_pictures.dart), written into
// `script_latin/pages/page_meet_<name>.json`. They are pages only, with no
// card: the Meet step draws them fully coloured beside the letter. A picture
// word names its page in the letter card's JSON (`"picture"`), so the Meet
// step never needs Dart changes for a new word (ADR-056).
//
// Animals have brows, not eyes (ADR-027). The rules of gen_pictures.dart
// hold: a part lies fully inside the part under it or only touches its
// neighbours, because every region edge is drawn on top of all fills.
//
// Run from the project root: dart run tool/gen_meet_pictures.dart
// Then: dart run tool/validate_content.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'gen_pictures.dart'
    show Part, Picture, Pt, brow, circle, dash, ellipse, poly, smooth;

const white = '#FFFFFF';

/// A thin vertical line from ([x], [y1]) down to ([x], [y2]): a detail.
String vline(num x, num y1, num y2) => poly([
  [x - 5, y1],
  [x + 5, y1],
  [x + 5, y2],
  [x - 5, y2],
]);

/// Upper half of a disc centred on ([cx], [cy]): a dome, a rainbow band.
String upperHalf(num cx, num cy, num r) => poly([
  for (var i = 0; i <= 32; i++)
    [
      cx + r * math.cos(math.pi + math.pi * i / 32),
      cy + r * math.sin(math.pi + math.pi * i / 32),
    ],
]);

/// The part of the disc ([cx], [cy], [r]) outside the disc ([bx], [by],
/// [br]): a crescent moon.
String crescent(num cx, num cy, num r, num bx, num by, num br) {
  const n = 180;
  bool inB(Pt p) => math.pow(p[0] - bx, 2) + math.pow(p[1] - by, 2) < br * br;
  bool inA(Pt p) => math.pow(p[0] - cx, 2) + math.pow(p[1] - cy, 2) < r * r;
  List<Pt> ring(num x, num y, num rr) => [
    for (var i = 0; i < n; i++)
      [
        x + rr * math.cos(2 * math.pi * i / n),
        y + rr * math.sin(2 * math.pi * i / n),
      ],
  ];
  // The run of [pts] for which [keep] holds, in order, across the wrap.
  List<Pt> run(List<Pt> pts, bool Function(Pt) keep) {
    final start = List.generate(
      n,
      (i) => i,
    ).firstWhere((i) => !keep(pts[i]) && keep(pts[(i + 1) % n]));
    final out = <Pt>[];
    for (var k = 1; k <= n; k++) {
      final p = pts[(start + k) % n];
      if (!keep(p)) break;
      out.add(p);
    }
    return out;
  }

  final outer = run(ring(cx, cy, r), (p) => !inB(p));
  var inner = run(ring(bx, by, br), inA);
  double d(Pt a, Pt b) =>
      math.sqrt(math.pow(a[0] - b[0], 2) + math.pow(a[1] - b[1], 2));
  if (d(outer.last, inner.first) > d(outer.last, inner.last)) {
    inner = inner.reversed.toList();
  }
  return poly([...outer, ...inner]);
}

/// One tooth of the zip, 48 x 46 with its top left at ([x], [y]).
String tooth(num x, num y) => poly([
  [x, y],
  [x + 48, y],
  [x + 48, y + 46],
  [x, y + 46],
]);

/// A five-pointed star centred on ([cx], [cy]).
String star(num cx, num cy, num outer, num inner) => poly([
  for (var i = 0; i < 10; i++)
    [
      cx +
          (i.isEven ? outer : inner) * math.cos(-math.pi / 2 + math.pi * i / 5),
      cy +
          (i.isEven ? outer : inner) * math.sin(-math.pi / 2 + math.pi * i / 5),
    ],
]);

/// A head seen from the front with horns on its top corners, shared by the
/// cow and the yak: 12 points, horns based between points 1–2 and 10–11.
const cowHead = <Pt>[
  [512, 270],
  [600, 272],
  [680, 300],
  [710, 420],
  [690, 560],
  [640, 700],
  [512, 745],
  [384, 700],
  [334, 560],
  [314, 420],
  [344, 300],
  [424, 272],
];

/// The watch's top strap; its foot follows the case's circle in short
/// chords, so the two only touch.
const watchStrap = <Pt>[
  [432, 160],
  [592, 160],
  [592, 329],
  [552, 316],
  [512, 312],
  [472, 316],
  [432, 329],
];

/// Mirror of [pts] across the page's horizontal centre line.
List<Pt> flipY(List<Pt> pts) => [
  for (final p in pts) [p[0], 1024 - p[1]],
];

/// Mirror of [pts] across the page's vertical centre line.
List<Pt> mirror(List<Pt> pts) => [
  for (final p in pts) [1024 - p[0], p[1]],
];

final meetPictures = <Picture>[
  // ------------------------------------------------------------------ A
  Picture(
    'meet',
    'ant',
    'Ant',
    ['#6D4C41'],
    [
      Part.detail('antenna', dash(225, 388, 170, 250)),
      Part.detail('antenna', dash(275, 388, 330, 250)),
      Part('head', circle(250, 490, 100), 0, outline: true),
      Part('body', ellipse(445, 520, 95, 70), 0, outline: true),
      Part('body', ellipse(710, 500, 170, 130), 0, outline: true),
      Part.detail('leg', dash(410, 585, 340, 760)),
      Part.detail('leg', vline(445, 590, 770)),
      Part.detail('leg', dash(480, 585, 550, 760)),
      Part.detail('brow', brow(270, 470, 32, 32)),
    ],
  ),
  // ------------------------------------------------------------------ B
  Picture(
    'meet',
    'ball',
    'Ball',
    ['#E53935', white, '#1E88E5'],
    [
      Part('ball', circle(512, 512, 300), 0, outline: true),
      Part('stripe', ellipse(512, 512, 150, 300), 1),
      Part('stripe', ellipse(512, 512, 50, 300), 2),
    ],
  ),
  // ------------------------------------------------------------------ C
  Picture(
    'meet',
    'cow',
    'Cow',
    ['#FAFAFA', '#424242', '#F8BBD0', '#FFE082'],
    [
      Part(
        'horn',
        poly([
          [600, 272],
          [740, 180],
          [680, 300],
        ]),
        3,
        outline: true,
      ),
      Part(
        'horn',
        poly(
          mirror([
            [600, 272],
            [740, 180],
            [680, 300],
          ]),
        ),
        3,
        outline: true,
      ),
      Part(
        'ear',
        poly([
          [680, 300],
          [830, 330],
          [710, 420],
        ]),
        0,
        outline: true,
      ),
      Part(
        'ear',
        poly(
          mirror([
            [680, 300],
            [830, 330],
            [710, 420],
          ]),
        ),
        0,
        outline: true,
      ),
      Part('head', smooth(cowHead), 0, outline: true),
      Part('spot', ellipse(620, 400, 55, 45), 1),
      Part('spot', ellipse(410, 335, 40, 30), 1),
      Part('muzzle', ellipse(512, 640, 130, 75), 2),
      Part.detail('nostril', circle(470, 650, 14)),
      Part.detail('nostril', circle(554, 650, 14)),
      Part.detail('brow', brow(440, 470, 36, 30)),
      Part.detail('brow', brow(584, 470, 36, 30)),
    ],
  ),
  // ------------------------------------------------------------------ E
  Picture(
    'meet',
    'egg',
    'Egg',
    ['#FFE0B2', '#BCAAA4'],
    [
      Part(
        'egg',
        smooth([
          [512, 180],
          [680, 300],
          [740, 560],
          [660, 780],
          [512, 840],
          [364, 780],
          [284, 560],
          [344, 300],
        ]),
        0,
        outline: true,
      ),
      Part('speckle', circle(440, 420, 26), 1),
      Part('speckle', circle(600, 520, 28), 1),
      Part('speckle', circle(470, 650, 25), 1),
    ],
  ),
  Picture(
    'meet',
    'elephant',
    'Elephant',
    ['#90A4AE', '#B0BEC5'],
    [
      Part.detail('tail', dash(845, 470, 900, 590)),
      Part(
        'elephant',
        smooth(
          [
            [110, 800],
            [150, 690],
            [190, 540],
            [230, 420],
            [270, 330],
            [380, 250],
            [540, 250],
            [700, 275],
            [810, 350],
            [850, 480],
            [845, 620],
            [840, 770],
            [740, 770],
            [740, 650],
            [620, 640],
            [510, 650],
            [510, 770],
            [400, 770],
            [400, 640],
            [330, 600],
            [270, 580],
            [225, 700],
            [175, 810],
          ],
          corners: {0, 11, 12, 13, 15, 16, 17, 18, 22},
        ),
        0,
        outline: true,
      ),
      Part('ear', ellipse(430, 420, 90, 120), 1),
      Part.detail('brow', brow(295, 385, 22, 22)),
    ],
  ),
  // ------------------------------------------------------------------ G
  Picture(
    'meet',
    'goat',
    'Goat',
    ['#D7CCC8', '#8D6E63', '#BCAAA4', '#F8BBD0'],
    [
      Part(
        'horn',
        poly([
          [590, 265],
          [620, 170],
          [700, 110],
          [750, 130],
          [680, 170],
          [650, 300],
        ]),
        1,
        outline: true,
      ),
      Part(
        'horn',
        poly(
          mirror([
            [590, 265],
            [620, 170],
            [700, 110],
            [750, 130],
            [680, 170],
            [650, 300],
          ]),
        ),
        1,
        outline: true,
      ),
      Part(
        'ear',
        poly([
          [650, 300],
          [800, 360],
          [760, 400],
          [670, 420],
        ]),
        0,
        outline: true,
      ),
      Part(
        'ear',
        poly(
          mirror([
            [650, 300],
            [800, 360],
            [760, 400],
            [670, 420],
          ]),
        ),
        0,
        outline: true,
      ),
      Part(
        'beard',
        poly([
          [560, 738],
          [512, 880],
          [464, 738],
        ]),
        2,
        outline: true,
      ),
      Part(
        'head',
        smooth([
          [512, 260],
          [590, 265],
          [650, 300],
          [670, 420],
          [640, 580],
          [580, 720],
          [512, 750],
          [444, 720],
          [384, 580],
          [354, 420],
          [374, 300],
          [434, 265],
        ]),
        0,
        outline: true,
      ),
      Part('muzzle', ellipse(512, 630, 90, 65), 3),
      Part.detail('nostril', circle(485, 625, 10)),
      Part.detail('nostril', circle(539, 625, 10)),
      Part.detail('brow', brow(450, 450, 34, 28)),
      Part.detail('brow', brow(574, 450, 34, 28)),
    ],
  ),
  // ------------------------------------------------------------------ H
  Picture(
    'meet',
    'hat',
    'Hat',
    ['#5C6BC0', '#E53935', '#3949AB'],
    [
      Part(
        'hat',
        poly([
          [372, 250],
          [652, 250],
          [652, 640],
          [372, 640],
        ]),
        0,
        outline: true,
      ),
      Part(
        'band',
        poly([
          [372, 540],
          [652, 540],
          [652, 640],
          [372, 640],
        ]),
        1,
      ),
      Part(
        'brim',
        smooth(
          [
            [212, 640],
            [812, 640],
            [842, 670],
            [812, 700],
            [212, 700],
            [182, 670],
          ],
          corners: {0, 1, 3, 4},
        ),
        2,
        outline: true,
      ),
    ],
  ),
  Picture(
    'meet',
    'house',
    'House',
    ['#FFCC80', '#E53935', '#8D6E63', '#81D4FA'],
    [
      // The chimney's foot lies on the roof's slope, so the two only touch.
      Part(
        'chimney',
        poly([
          [620, 200 + 108 * 280 / 312],
          [620, 200],
          [680, 200],
          [680, 200 + 168 * 280 / 312],
        ]),
        2,
        outline: true,
      ),
      Part(
        'roof',
        poly([
          [200, 480],
          [512, 200],
          [824, 480],
        ]),
        1,
        outline: true,
      ),
      Part(
        'wall',
        poly([
          [250, 480],
          [774, 480],
          [774, 820],
          [250, 820],
        ]),
        0,
        outline: true,
      ),
      Part(
        'door',
        poly([
          [450, 640],
          [574, 640],
          [574, 820],
          [450, 820],
        ]),
        2,
      ),
      for (final x in [300, 624])
        Part(
          'window',
          poly([
            [x, 540],
            [x + 100, 540],
            [x + 100, 640],
            [x, 640],
          ]),
          3,
        ),
      Part.detail('frame', vline(350, 540, 640)),
      Part.detail('frame', vline(674, 540, 640)),
      Part.detail('frame', dash(300, 587, 400, 587)),
      Part.detail('frame', dash(624, 587, 724, 587)),
      Part.detail('knob', circle(550, 730, 10)),
    ],
  ),
  // ------------------------------------------------------------------ I
  Picture(
    'meet',
    'igloo',
    'Igloo',
    ['#E3F2FD', '#37474F'],
    [
      Part('igloo', upperHalf(512, 760, 320), 0, outline: true),
      Part('door', upperHalf(512, 760, 90), 1),
      Part.detail('ice', dash(212, 680, 466, 680)),
      Part.detail('ice', dash(558, 680, 812, 680)),
      Part.detail('ice', dash(245, 600, 779, 600)),
      Part.detail('ice', dash(311, 520, 713, 520)),
      Part.detail('ice', vline(380, 606, 680)),
      Part.detail('ice', vline(644, 606, 680)),
      Part.detail('ice', vline(512, 526, 600)),
    ],
  ),
  // ------------------------------------------------------------------ J
  Picture(
    'meet',
    'jam',
    'Jam',
    ['#C62828', '#FFB300', '#FFF8E1', '#E53935'],
    [
      Part(
        'lid',
        poly([
          [340, 300],
          [684, 300],
          [684, 380],
          [340, 380],
        ]),
        1,
        outline: true,
      ),
      Part(
        'jar',
        poly([
          [330, 380],
          [694, 380],
          [734, 440],
          [734, 800],
          [694, 840],
          [330, 840],
          [290, 800],
          [290, 440],
        ]),
        0,
        outline: true,
      ),
      Part(
        'label',
        poly([
          [290, 520],
          [734, 520],
          [734, 720],
          [290, 720],
        ]),
        2,
      ),
      Part('berry', circle(512, 620, 50), 3),
    ],
  ),
  // ------------------------------------------------------------------ K
  Picture(
    'meet',
    'key',
    'Key',
    ['#FFC107', white],
    [
      Part('bow', circle(330, 512, 150), 0, outline: true),
      Part('hole', circle(330, 512, 60), 1),
      Part(
        'shaft',
        poly([
          [480, 482],
          [850, 482],
          [850, 542],
          [480, 542],
        ]),
        0,
        outline: true,
      ),
      Part(
        'tooth',
        poly([
          [700, 542],
          [750, 542],
          [750, 620],
          [700, 620],
        ]),
        0,
        outline: true,
      ),
      Part(
        'tooth',
        poly([
          [790, 542],
          [850, 542],
          [850, 640],
          [790, 640],
        ]),
        0,
        outline: true,
      ),
    ],
  ),
  // ------------------------------------------------------------------ M
  Picture(
    'meet',
    'monkey',
    'Monkey',
    ['#8D6E63', '#FFE0B2'],
    [
      Part(
        'head',
        smooth([
          [512, 230],
          [640, 250],
          [720, 320],
          [760, 380],
          [840, 360],
          [880, 440],
          [850, 530],
          [770, 540],
          [760, 620],
          [700, 750],
          [512, 800],
          [324, 750],
          [264, 620],
          [254, 540],
          [174, 530],
          [144, 440],
          [184, 360],
          [264, 380],
          [304, 320],
          [384, 250],
        ]),
        0,
        outline: true,
      ),
      Part('ear', ellipse(820, 450, 35, 55), 1),
      Part('ear', ellipse(204, 450, 35, 55), 1),
      Part(
        'face',
        smooth([
          [512, 400],
          [580, 340],
          [670, 380],
          [680, 500],
          [640, 640],
          [512, 720],
          [384, 640],
          [344, 500],
          [354, 380],
          [444, 340],
        ]),
        1,
      ),
      Part.detail('brow', brow(440, 470, 36, 30)),
      Part.detail('brow', brow(584, 470, 36, 30)),
      Part.detail('nostril', circle(490, 575, 10)),
      Part.detail('nostril', circle(534, 575, 10)),
      Part.detail('mouth', dash(460, 640, 564, 640)),
    ],
  ),
  Picture(
    'meet',
    'moon',
    'Moon',
    ['#FFD54F'],
    [Part('moon', crescent(512, 512, 300, 640, 430, 250), 0, outline: true)],
  ),
  // ------------------------------------------------------------------ Q
  Picture(
    'meet',
    'crown',
    'Queen',
    ['#FFC107', '#E53935', '#1E88E5', '#FFA000'],
    [
      Part(
        'crown',
        poly([
          [260, 720],
          [220, 360],
          [380, 520],
          [512, 280],
          [644, 520],
          [804, 360],
          [764, 720],
        ]),
        0,
        outline: true,
      ),
      Part('ball', circle(220, 336, 24), 3, outline: true),
      Part('ball', circle(512, 256, 24), 3, outline: true),
      Part('ball', circle(804, 336, 24), 3, outline: true),
      Part('jewel', circle(512, 610, 40), 1),
      Part('jewel', circle(370, 640, 30), 2),
      Part('jewel', circle(654, 640, 30), 2),
      Part(
        'band',
        poly([
          [260, 720],
          [764, 720],
          [764, 800],
          [260, 800],
        ]),
        3,
        outline: true,
      ),
    ],
  ),
  Picture(
    'meet',
    'quilt',
    'Quilt',
    ['#F48FB1', '#FFF59D', '#81D4FA', '#A5D6A7'],
    [
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 3; j++)
          Part(
            'patch',
            poly([
              [212 + 200 * i, 212 + 200 * j],
              [412 + 200 * i, 212 + 200 * j],
              [412 + 200 * i, 412 + 200 * j],
              [212 + 200 * i, 412 + 200 * j],
            ]),
            (i + 2 * j) % 4,
            outline: true,
          ),
    ],
  ),
  // ------------------------------------------------------------------ R
  Picture(
    'meet',
    'rainbow',
    'Rainbow',
    ['#E53935', '#FB8C00', '#FDD835', '#43A047', '#1E88E5', white],
    [
      for (final (i, r) in [400, 340, 280, 220, 160, 100].indexed)
        Part('band', upperHalf(512, 720, r), i, outline: i == 0),
    ],
  ),
  Picture(
    'meet',
    'robot',
    'Robot',
    ['#90A4AE', '#4FC3F7', '#FFCA28', '#E53935'],
    [
      Part.detail('antenna', vline(512, 180, 230)),
      Part('antenna', circle(512, 150, 30), 3, outline: true),
      Part(
        'head',
        poly([
          [372, 230],
          [652, 230],
          [652, 420],
          [372, 420],
        ]),
        0,
        outline: true,
      ),
      // A visor, not eyes: the robot stays as minimal as the animals.
      Part(
        'visor',
        poly([
          [412, 280],
          [612, 280],
          [612, 350],
          [412, 350],
        ]),
        1,
      ),
      Part.detail('mouth', dash(452, 382, 572, 382)),
      Part(
        'neck',
        poly([
          [476, 420],
          [548, 420],
          [548, 466],
          [476, 466],
        ]),
        0,
        outline: true,
      ),
      Part(
        'body',
        poly([
          [332, 466],
          [692, 466],
          [692, 766],
          [332, 766],
        ]),
        0,
        outline: true,
      ),
      Part(
        'panel',
        poly([
          [432, 520],
          [592, 520],
          [592, 640],
          [432, 640],
        ]),
        2,
      ),
      Part('button', circle(472, 580, 25), 3),
      Part('button', circle(552, 580, 25), 3),
      for (final side in [0, 1])
        for (final pts in [
          [
            [232, 486],
            [332, 486],
            [332, 546],
            [232, 546],
          ],
          [
            [232, 546],
            [292, 546],
            [292, 686],
            [232, 686],
          ],
        ])
          Part('arm', poly(side == 0 ? pts : mirror(pts)), 0, outline: true),
      for (final x in [392, 552])
        Part(
          'leg',
          poly([
            [x, 766],
            [x + 80, 766],
            [x + 80, 886],
            [x, 886],
          ]),
          0,
          outline: true,
        ),
    ],
  ),
  // ------------------------------------------------------------------ S
  Picture(
    'meet',
    'star',
    'Star',
    ['#FDD835'],
    [Part('star', star(512, 530, 340, 150), 0, outline: true)],
  ),
  // ------------------------------------------------------------------ T
  Picture(
    'meet',
    'tree',
    'Tree',
    ['#43A047', '#795548', '#E53935'],
    [
      Part(
        'leaves',
        smooth(
          [
            [400, 640],
            [260, 580],
            [220, 440],
            [300, 300],
            [420, 220],
            [600, 220],
            [724, 300],
            [804, 440],
            [764, 580],
            [624, 640],
          ],
          corners: {0, 9},
        ),
        0,
        outline: true,
      ),
      Part(
        'trunk',
        poly([
          [462, 640],
          [562, 640],
          [562, 880],
          [462, 880],
        ]),
        1,
        outline: true,
      ),
      Part('apple', circle(400, 420, 30), 2),
      Part('apple', circle(620, 400, 30), 2),
      Part('apple', circle(520, 540, 30), 2),
    ],
  ),
  Picture(
    'meet',
    'turtle',
    'Turtle',
    ['#43A047', '#A5D6A7', '#C5E1A5', '#2E7D32'],
    [
      Part(
        'shell',
        smooth(
          [
            [230, 600],
            [300, 400],
            [512, 300],
            [724, 400],
            [794, 600],
          ],
          corners: {0, 4},
        ),
        0,
        outline: true,
      ),
      Part(
        'plate',
        poly([
          [450, 400],
          [574, 400],
          [620, 490],
          [574, 570],
          [450, 570],
          [404, 490],
        ]),
        1,
      ),
      Part(
        'rim',
        poly([
          [200, 600],
          [824, 600],
          [824, 650],
          [200, 650],
        ]),
        3,
        outline: true,
      ),
      Part(
        'head',
        smooth(
          [
            [824, 610],
            [880, 560],
            [950, 580],
            [960, 650],
            [900, 680],
            [824, 650],
          ],
          corners: {0, 5},
        ),
        2,
        outline: true,
      ),
      Part(
        'tail',
        poly([
          [200, 604],
          [200, 650],
          [130, 650],
        ]),
        2,
        outline: true,
      ),
      for (final x in [280, 620])
        Part(
          'leg',
          poly([
            [x, 650],
            [x + 80, 650],
            [x + 80, 730],
            [x, 730],
          ]),
          2,
          outline: true,
        ),
      Part.detail('brow', brow(910, 600, 18, 16)),
    ],
  ),
  // ------------------------------------------------------------------ U
  Picture(
    'meet',
    'up',
    'Up',
    ['#43A047'],
    [
      Part(
        'arrow',
        poly([
          [512, 180],
          [780, 460],
          [620, 460],
          [620, 840],
          [404, 840],
          [404, 460],
          [244, 460],
        ]),
        0,
        outline: true,
      ),
    ],
  ),
  // ------------------------------------------------------------------ V
  Picture(
    'meet',
    'violin',
    'Violin',
    ['#A0522D', '#3E2723'],
    [
      Part('scroll', circle(512, 106, 34), 0, outline: true),
      Part(
        'neck',
        poly([
          [490, 140],
          [534, 140],
          [534, 331],
          [490, 331],
        ]),
        0,
        outline: true,
      ),
      Part(
        'violin',
        smooth([
          [512, 330],
          [600, 340],
          [640, 420],
          [600, 500],
          [650, 600],
          [660, 720],
          [600, 820],
          [512, 840],
          [424, 820],
          [364, 720],
          [374, 600],
          [424, 500],
          [384, 420],
          [424, 340],
        ]),
        0,
        outline: true,
      ),
      Part(
        'fingerboard',
        poly([
          [488, 350],
          [536, 350],
          [536, 620],
          [488, 620],
        ]),
        1,
      ),
      Part(
        'tailpiece',
        poly([
          [490, 700],
          [534, 700],
          [524, 800],
          [500, 800],
        ]),
        1,
      ),
      Part.detail('bridge', dash(462, 660, 562, 660)),
      Part.detail('hole', dash(430, 590, 445, 700)),
      Part.detail('hole', dash(594, 590, 579, 700)),
    ],
  ),
  // ------------------------------------------------------------------ W
  Picture(
    'meet',
    'watch',
    'Watch',
    ['#5D4037', '#FFB300', white],
    [
      for (final pts in [watchStrap, flipY(watchStrap)])
        Part('strap', poly(pts), 0, outline: true),
      Part('case', circle(512, 512, 200), 1, outline: true),
      Part('face', circle(512, 512, 160), 2),
      Part.detail('hole', circle(512, 220, 10)),
      Part.detail('hole', circle(512, 804, 10)),
      Part.detail('hand', vline(512, 420, 512)),
      Part.detail('hand', dash(512, 509, 600, 509)),
      Part.detail('mark', vline(512, 365, 390)),
      Part.detail('mark', vline(512, 634, 659)),
      Part.detail('mark', dash(365, 509, 390, 509)),
      Part.detail('mark', dash(634, 509, 659, 509)),
    ],
  ),
  // ------------------------------------------------------------------ X
  Picture(
    'meet',
    'box',
    'Box',
    ['#D7A86E', '#E6C08F', '#BF8C55', '#A1887F'],
    [
      Part(
        'box',
        poly([
          [250, 420],
          [650, 420],
          [650, 820],
          [250, 820],
        ]),
        0,
        outline: true,
      ),
      Part(
        'top',
        poly([
          [250, 420],
          [400, 300],
          [800, 300],
          [650, 420],
        ]),
        1,
        outline: true,
      ),
      Part(
        'tape',
        poly([
          [430, 420],
          [580, 300],
          [620, 300],
          [470, 420],
        ]),
        3,
      ),
      Part(
        'side',
        poly([
          [650, 420],
          [800, 300],
          [800, 700],
          [650, 820],
        ]),
        2,
        outline: true,
      ),
    ],
  ),
  // ------------------------------------------------------------------ Y
  Picture(
    'meet',
    'yak',
    'Yak',
    ['#5D4037', '#EEEEEE', '#3E2723', '#A1887F'],
    [
      Part(
        'horn',
        poly([
          [600, 272],
          [760, 250],
          [820, 140],
          [800, 290],
          [680, 300],
        ]),
        1,
        outline: true,
      ),
      Part(
        'horn',
        poly(
          mirror([
            [600, 272],
            [760, 250],
            [820, 140],
            [800, 290],
            [680, 300],
          ]),
        ),
        1,
        outline: true,
      ),
      Part(
        'ear',
        poly([
          [680, 300],
          [830, 360],
          [710, 420],
        ]),
        0,
        outline: true,
      ),
      Part(
        'ear',
        poly(
          mirror([
            [680, 300],
            [830, 360],
            [710, 420],
          ]),
        ),
        0,
        outline: true,
      ),
      Part('head', smooth(cowHead), 0, outline: true),
      Part(
        'fringe',
        poly([
          [400, 310],
          [624, 310],
          [600, 390],
          [570, 350],
          [540, 400],
          [512, 350],
          [484, 400],
          [454, 350],
          [424, 390],
        ]),
        2,
      ),
      Part('muzzle', ellipse(512, 640, 130, 75), 3),
      Part.detail('nostril', circle(470, 650, 14)),
      Part.detail('nostril', circle(554, 650, 14)),
      Part.detail('brow', brow(440, 480, 36, 30)),
      Part.detail('brow', brow(584, 480, 36, 30)),
    ],
  ),
  // ------------------------------------------------------------------ Z
  Picture(
    'meet',
    'zip',
    'Zip',
    ['#1E88E5', '#BDBDBD', '#757575'],
    [
      Part(
        'pull',
        poly([
          [480, 150],
          [544, 150],
          [544, 260],
          [480, 260],
        ]),
        2,
        outline: true,
      ),
      Part(
        'slider',
        poly([
          [430, 260],
          [594, 260],
          [560, 380],
          [464, 380],
        ]),
        2,
        outline: true,
      ),
      for (final side in [0, 1])
        Part(
          'tape',
          poly(
            side == 0
                ? [
                    [372, 380],
                    [512, 380],
                    [512, 900],
                    [372, 900],
                  ]
                : [
                    [512, 380],
                    [652, 380],
                    [652, 900],
                    [512, 900],
                  ],
          ),
          0,
          outline: true,
        ),
      for (var i = 0; i < 9; i++)
        Part('tooth', tooth(i.isEven ? 464 : 512, 400 + i * 55), 1),
    ],
  ),
];

void main(List<String> args) {
  final root = args.isNotEmpty ? args.first : 'assets/packs/script_latin';
  const enc = JsonEncoder.withIndent('  ');
  for (final pic in meetPictures) {
    final regions = pic.parts.where((p) => !p.detail).toList();
    // Only colours some region uses, renumbered to match (as the picture
    // cards do), so colour by number never shows an empty swatch.
    final used = {for (final p in regions) p.color}.toList()..sort();
    final remap = {for (final (i, c) in used.indexed) c: i};
    final page = {
      'id': 'page_${pic.id}',
      'theme': 'pictures',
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
  }
  stdout.writeln('Wrote ${meetPictures.length} picture-word pages to $root');
}
