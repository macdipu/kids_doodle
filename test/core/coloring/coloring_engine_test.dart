import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

ColoringPage page(
  List<Region> regions, {
  String outline = 'M0 0 L10 0 L10 10 Z',
}) => ColoringPage(
  id: 'p',
  theme: 't',
  width: 1000,
  height: 500,
  outlinePath: outline,
  regions: regions,
  palette: const ['#E53935'],
);

void main() {
  group('parseSvgPath', () {
    test('lines and close', () {
      final p = parseSvgPath('M0 0 L100 0 L100 50 L0 50 Z');
      expect(p.getBounds(), const Rect.fromLTRB(0, 0, 100, 50));
      expect(p.contains(const Offset(50, 25)), isTrue);
      expect(p.contains(const Offset(150, 25)), isFalse);
    });

    test('curves and implicit lineTo after M', () {
      final q = parseSvgPath('M0 0 Q50 -20 100 0 L100 50 L0 50 Z');
      expect(q.getBounds().width, 100);
      final implicit = parseSvgPath('M0 0 100 0 100 50 0 50 Z');
      expect(implicit.contains(const Offset(50, 25)), isTrue);
      final c = parseSvgPath('M0 0 C 0 100 100 100 100 0 Z');
      expect(c.getBounds().bottom, greaterThan(50));
    });

    test('negative and decimal numbers', () {
      final p = parseSvgPath('M-5.5 -5.5 L5.5 -5.5 L0 5 Z');
      expect(p.getBounds().left, -5.5);
    });

    test('rejects anything outside the supported subset', () {
      expect(() => parseSvgPath('M0 0 l10 10 Z'), throwsFormatException);
      expect(
        () => parseSvgPath('M0 0 A5 5 0 0 1 10 10 Z'),
        throwsFormatException,
      );
      expect(() => parseSvgPath('L10 10 Z'), throwsFormatException);
      expect(() => parseSvgPath('M0 0 L10'), throwsFormatException);
      expect(() => parseSvgPath('10 10'), throwsFormatException);
    });
  });

  group('PageGeometry', () {
    final geo = PageGeometry.fromPage(
      page(const [
        Region(id: 'big', path: 'M100 100 L500 100 L500 400 L100 400 Z'),
        Region(id: 'top', path: 'M200 200 L300 200 L300 300 L200 300 Z'),
      ]),
    );

    test('the topmost region wins where regions overlap', () {
      expect(geo.hit(const Offset(250, 250)), 'top');
      expect(geo.hit(const Offset(120, 120)), 'big');
      expect(geo.hit(const Offset(700, 450)), isNull);
    });

    test('fit centres the page and maps points both ways', () {
      final fit = geo.fit(const Size(500, 500));
      expect(fit.scale, 0.5); // 1000 wide page into 500
      expect(fit.offset, const Offset(0, 125));
      final p = fit.toPage(const Offset(250, 250));
      expect(p, const Offset(500, 250));
      expect(fit.toCanvas(p), const Offset(250, 250));
    });
  });

  group('ColoringSession', () {
    const red = SolidFill(Color(0xFFE53935));
    const blue = SolidFill(Color(0xFF1E88E5));
    ColoringSession make() => ColoringSession(regionIds: ['a', 'b']);

    test(
      'fills, ignores no-ops and unknown regions, completes when all done',
      () {
        final s = make();
        expect(s.fill('a', red), isTrue);
        expect(s.fill('a', red), isFalse);
        expect(s.fill('zzz', red), isFalse);
        expect(s.isComplete, isFalse);
        s.fill('b', blue);
        expect(s.isComplete, isTrue);
      },
    );

    test('undo restores the exact previous document', () {
      final s = make()..fill('a', red);
      final before = s.document;
      s.fill('a', blue);
      expect(s.undo(), isTrue);
      expect(s.document, same(before));
      expect(s.undo(), isTrue);
      expect(s.document.fills, isEmpty);
      expect(s.undo(), isFalse);
    });

    test('clear is undoable', () {
      final s = make()
        ..fill('a', red)
        ..fill('b', blue);
      s.clear();
      expect(s.document.fills, isEmpty);
      s.undo();
      expect(s.document.filledCount, 2);
    });

    test('keeps only the last 20 steps', () {
      final s = ColoringSession(regionIds: ['a']);
      for (var i = 0; i < 30; i++) {
        s.fill('a', SolidFill(Color(0xFF000000 + i)));
      }
      var undone = 0;
      while (s.undo()) {
        undone++;
      }
      expect(undone, ColoringSession.undoLimit);
    });
  });

  test('the ripple spreads the new fill from the finger (FR-COL-01)', () async {
    final geo = PageGeometry.fromPage(
      page(const [Region(id: 'a', path: 'M0 0 L1000 0 L1000 500 L0 500 Z')]),
    );
    const red = Color(0xFFE53935);
    const blue = Color(0xFF1E88E5);
    const size = Size(400, 200);
    Future<ByteData> frame(double t) async {
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      paintColoringPage(
        canvas,
        size,
        geo,
        const ColoringDocument().withFill('a', const SolidFill(blue)),
      );
      paintRipple(
        canvas,
        size,
        geo,
        regionId: 'a',
        center: const Offset(50, 250),
        previous: const SolidFill(red),
        t: t,
      );
      final image = await recorder.endRecording().toImage(400, 200);
      return (await image.toByteData())!;
    }

    Color at(ByteData d, Offset pagePoint) {
      final c = geo.fit(size).toCanvas(pagePoint);
      final i = (c.dy.round() * 400 + c.dx.round()) * 4;
      return Color.fromARGB(
        255,
        d.getUint8(i),
        d.getUint8(i + 1),
        d.getUint8(i + 2),
      );
    }

    final half = await frame(0.5);
    expect(at(half, const Offset(100, 250)), blue); // near the finger
    expect(at(half, const Offset(950, 250)), red); // not reached yet
    final done = await frame(1);
    expect(at(done, const Offset(950, 250)), blue);
  });

  group('pattern fills (FR-COL-06)', () {
    test('save and load; an unknown pattern is dropped', () {
      const fill = PatternFill(Color(0xFF1E88E5), PatternKind.checks);
      final back = ColoringDocument.fromJson(
        const ColoringDocument().withFill('a', fill).toJson(),
      );
      expect(back.fills['a'], fill);
      expect(
        Fill.fromJson({'type': 'pattern', 'kind': 'zebra', 'color': 0}),
        isNull,
      );
      expect(
        fill,
        isNot(const PatternFill(Color(0xFF1E88E5), PatternKind.dots)),
      );
    });

    test('each pattern shows its colour over a pale tint', () async {
      final geo = PageGeometry.fromPage(
        page(const [Region(id: 'a', path: 'M0 0 L1000 0 L1000 500 L0 500 Z')]),
      );
      const blue = Color(0xFF1E88E5);
      final tint = Color.lerp(blue, const Color(0xFFFFFFFF), 0.75)!;
      int close(Color a, Color b) =>
          ((a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs()) < 0.03
          ? 1
          : 0;
      for (final kind in PatternKind.values) {
        final recorder = PictureRecorder();
        paintColoringPage(
          Canvas(recorder),
          const Size(400, 200),
          geo,
          const ColoringDocument().withFill('a', PatternFill(blue, kind)),
        );
        final image = await recorder.endRecording().toImage(400, 200);
        final d = (await image.toByteData())!;
        var ink = 0;
        var pale = 0;
        // Sample the middle, away from the outline.
        for (var y = 60; y < 140; y += 3) {
          for (var x = 100; x < 300; x += 3) {
            final i = (y * 400 + x) * 4;
            final c = Color.fromARGB(
              255,
              d.getUint8(i),
              d.getUint8(i + 1),
              d.getUint8(i + 2),
            );
            ink += close(c, blue);
            pale += close(c, tint);
          }
        }
        expect(ink, greaterThan(100), reason: '$kind ink');
        expect(pale, greaterThan(100), reason: '$kind tint');
      }
    });
  });

  group('rainbow and glitter fills (FR-COL-07)', () {
    test('save and load; glitter keeps its seed', () {
      final doc = const ColoringDocument()
          .withFill('a', const RainbowFill())
          .withFill('b', const GlitterFill(Color(0xFFFFC107), 42));
      final back = ColoringDocument.fromJson(doc.toJson());
      expect(back.fills['a'], const RainbowFill());
      final glitter = back.fills['b']! as GlitterFill;
      expect(glitter.color, const Color(0xFFFFC107));
      expect(glitter.seed, 42);
      // A glitter fill without a seed is dropped, not guessed.
      expect(
        ColoringDocument.fromJson({
          'fills': {
            'a': {'type': 'glitter', 'color': 1},
          },
        }).fills,
        isEmpty,
      );
    });

    test('glitter again on glitter changes nothing, whatever the seed', () {
      final s = ColoringSession(regionIds: ['a']);
      expect(s.fill('a', const GlitterFill(Color(0xFFFFC107), 1)), isTrue);
      expect(s.fill('a', const GlitterFill(Color(0xFFFFC107), 2)), isFalse);
      expect(s.fill('a', const RainbowFill()), isTrue);
      expect(s.fill('a', const RainbowFill()), isFalse);
    });

    test('glitter draws the same every time; rainbow has every band', () async {
      final geo = PageGeometry.fromPage(
        page(const [Region(id: 'a', path: 'M0 0 L1000 0 L1000 500 L0 500 Z')]),
      );
      Future<ByteData> render(Fill fill) async {
        final recorder = PictureRecorder();
        paintColoringPage(
          Canvas(recorder),
          const Size(400, 200),
          geo,
          const ColoringDocument().withFill('a', fill),
        );
        final image = await recorder.endRecording().toImage(400, 200);
        return (await image.toByteData())!;
      }

      const glitter = GlitterFill(Color(0xFFFFC107), 7);
      final a = (await render(glitter)).buffer.asUint8List();
      final b = (await render(glitter)).buffer.asUint8List();
      expect(a, b);
      // Some pixels sparkle (lighter than the base colour).
      var sparkles = 0;
      for (var i = 0; i < a.length; i += 4) {
        if (a[i + 2] > 0x40) sparkles++; // the base has blue 0x07
      }
      expect(sparkles, greaterThan(100));

      final rainbow = await render(const RainbowFill());
      final seen = <Color>{};
      for (var x = 10; x < 400; x += 20) {
        final i = (100 * 400 + x) * 4;
        seen.add(
          Color.fromARGB(
            255,
            rainbow.getUint8(i),
            rainbow.getUint8(i + 1),
            rainbow.getUint8(i + 2),
          ),
        );
      }
      expect(seen, containsAll(rainbowColors));
    });
  });

  group('brush strokes (FR-COL-02)', () {
    const red = SolidFill(Color(0xFFE53935));
    PaintStroke stroke(String region) => PaintStroke(
      regionId: region,
      color: const Color(0xFF1E88E5),
      width: 40,
      points: const [Offset(10.04, 20), Offset(30, 40.06)],
    );

    test('add, undo, clear; unknown regions and empty strokes refused', () {
      final s = ColoringSession(regionIds: ['a', 'b']);
      expect(s.addStroke(stroke('zzz')), isFalse);
      expect(
        s.addStroke(
          const PaintStroke(
            regionId: 'a',
            color: Color(0xFF000000),
            width: 4,
            points: [],
          ),
        ),
        isFalse,
      );
      expect(s.addStroke(stroke('a')), isTrue);
      expect(s.document.strokes, hasLength(1));
      // Strokes do not complete a page; only fills or the done button do.
      expect(s.isComplete, isFalse);
      expect(s.undo(), isTrue);
      expect(s.document.isEmpty, isTrue);
      s
        ..addStroke(stroke('a'))
        ..clear();
      expect(s.document.isEmpty, isTrue);
      s.undo();
      expect(s.document.strokes, hasLength(1));
    });

    test('a bucket fill covers the strokes in its region; undo restores', () {
      final s = ColoringSession(regionIds: ['a', 'b'])
        ..addStroke(stroke('a'))
        ..addStroke(stroke('b'));
      expect(s.fill('a', red), isTrue);
      expect(s.document.strokes.map((x) => x.regionId), ['b']);
      // Same colour again over clean paint changes nothing.
      expect(s.fill('a', red), isFalse);
      s.undo();
      expect(s.document.strokes, hasLength(2));
    });

    test('JSON round trip rounds points; bad strokes are dropped', () {
      final doc = const ColoringDocument().withStroke(stroke('a'));
      final json = doc.toJson();
      expect((json['strokes'] as List).single, {
        'region': 'a',
        'color': 0xFF1E88E5,
        'width': 40.0,
        'points': [10.0, 20.0, 30.0, 40.1],
      });
      final back = ColoringDocument.fromJson({
        ...json,
        'strokes': [
          ...json['strokes'] as List,
          {
            'region': 'a',
            'color': 1,
            'width': 4,
            'points': [1, 2, 3],
          },
          {'region': 7},
          'junk',
        ],
      });
      expect(back.strokes, hasLength(1));
      expect(back.strokes.single.points.last, const Offset(30, 40.1));
      // A page without strokes saves as before.
      expect(const ColoringDocument().toJson().containsKey('strokes'), isFalse);
      expect(back.onlyRegions(['b']).isEmpty, isTrue);
    });

    test('paint never crosses the outline of its region', () async {
      final geo = PageGeometry.fromPage(
        page(const [
          Region(id: 'a', path: 'M0 0 L500 0 L500 500 L0 500 Z'),
          Region(id: 'b', path: 'M500 0 L1000 0 L1000 500 L500 500 Z'),
        ]),
      );
      // A thick stroke from region a right across region b.
      final doc = const ColoringDocument().withStroke(
        const PaintStroke(
          regionId: 'a',
          color: Color(0xFF1E88E5),
          width: 80,
          points: [Offset(100, 250), Offset(900, 250)],
        ),
      );
      const size = Size(400, 400);
      final recorder = PictureRecorder();
      paintColoringPage(Canvas(recorder), size, geo, doc);
      final image = await recorder.endRecording().toImage(400, 400);
      final bytes = (await image.toByteData())!;
      Color at(Offset pagePoint) {
        final c = geo.fit(size).toCanvas(pagePoint);
        final i = (c.dy.round() * 400 + c.dx.round()) * 4;
        return Color.fromARGB(
          bytes.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      expect(at(const Offset(300, 250)), const Color(0xFF1E88E5));
      expect(at(const Offset(700, 250)), const Color(0xFFFFFFFF));
      // Off the stroke inside a: still white.
      expect(at(const Offset(300, 100)), const Color(0xFFFFFFFF));
    });

    test('free paint has no region: kept by fills, saved without one', () {
      const free = PaintStroke(
        regionId: null,
        color: Color(0xFF43A047),
        width: 20,
        points: [Offset(1, 2), Offset(3, 4)],
      );
      final s = ColoringSession(regionIds: ['a'])..addStroke(free);
      expect(s.document.strokes, hasLength(1));
      s.fill('a', const SolidFill(Color(0xFFE53935)));
      // The bucket covers brush strokes in a region, not free paint.
      expect(s.document.strokes, hasLength(1));
      final json = free.toJson();
      expect(json.containsKey('region'), isFalse);
      expect(PaintStroke.fromJson(json)!.regionId, isNull);
      expect(s.document.onlyRegions(['zzz']).strokes, hasLength(1));
    });

    test('free paint crosses regions; the outline stays on top', () async {
      final geo = PageGeometry.fromPage(
        page(const [
          Region(id: 'a', path: 'M0 0 L500 0 L500 500 L0 500 Z'),
          Region(id: 'b', path: 'M500 0 L1000 0 L1000 500 L500 500 Z'),
        ], outline: 'M100 150 L900 150'),
      );
      final doc = const ColoringDocument().withStroke(
        const PaintStroke(
          regionId: null,
          color: Color(0xFF1E88E5),
          width: 400,
          points: [Offset(100, 250), Offset(900, 250)],
        ),
      );
      const size = Size(400, 400);
      final recorder = PictureRecorder();
      paintColoringPage(Canvas(recorder), size, geo, doc);
      final image = await recorder.endRecording().toImage(400, 400);
      final bytes = (await image.toByteData())!;
      Color at(Offset pagePoint) {
        final c = geo.fit(size).toCanvas(pagePoint);
        final i = (c.dy.round() * 400 + c.dx.round()) * 4;
        return Color.fromARGB(
          bytes.getUint8(i + 3),
          bytes.getUint8(i),
          bytes.getUint8(i + 1),
          bytes.getUint8(i + 2),
        );
      }

      expect(at(const Offset(300, 250)), const Color(0xFF1E88E5));
      expect(at(const Offset(700, 250)), const Color(0xFF1E88E5));
      // The outline line runs through the paint and is still drawn over it.
      expect(at(const Offset(400, 150)), const Color(0xFF212121));
    });
  });

  group('shipped pages', () {
    late ContentRepository repo;
    setUpAll(() async => repo = await ContentRepository.load(DiskPackAssets()));

    test('every region has a number spot inside its visible part', () {
      for (final c in paged(repo)) {
        final pg = repo.page(c.coloringPageId!)!;
        final geo = PageGeometry.fromPage(pg);
        final spots = geo.labelSpots();
        for (final r in geo.regions) {
          final spot = spots[r.id]!;
          expect(geo.hit(spot.center), r.id, reason: '${pg.id} ${r.id}');
          expect(spot.radius, greaterThan(5), reason: '${pg.id} ${r.id}');
        }
        // The ground (letter pages) is a long bar: its number sits near the
        // middle.
        final ground = pg.regions.where((r) => r.label == 'ground').firstOrNull;
        if (ground == null) continue;
        final bar = geo.regions.firstWhere((r) => r.id == ground.id).bounds;
        expect(
          (spots[ground.id]!.center.dx - bar.center.dx).abs(),
          lessThan(bar.width * 0.1),
          reason: pg.id,
        );
      }
    });

    test('every page palette colour has a spoken name', () {
      expect(colorName(parseHexColor('#90CAF9')!), 'Sky blue');
      expect(colorName(parseHexColor('#E53935')!), 'Red');
      expect(parseHexColor('red'), isNull);
      for (final c in paged(repo)) {
        for (final hex in repo.page(c.coloringPageId!)!.palette) {
          expect(parseHexColor(hex), isNotNull, reason: hex);
        }
      }
    });

    test('every page parses and every region can be tapped', () {
      final pages = [
        for (final c in paged(repo)) repo.page(c.coloringPageId!)!,
      ];
      expect(pages, hasLength(26 + 26 + 21 + 12 + 10 + 59));
      for (final pg in pages) {
        final geo = PageGeometry.fromPage(pg);
        for (final r in geo.regions) {
          // Find a point that lands on this region (not hidden under another).
          var found = false;
          for (var y = r.bounds.top; y <= r.bounds.bottom && !found; y += 6) {
            for (var x = r.bounds.left; x <= r.bounds.right && !found; x += 6) {
              if (geo.hit(Offset(x, y)) == r.id) found = true;
            }
          }
          expect(
            found,
            isTrue,
            reason: '${pg.id} ${r.id} has no tappable area',
          );
        }
      }
    });
  });
}

/// Cards with a shipped coloring page: letters, numbers, shapes, colours
/// and pictures.
List<ContentCard> paged(ContentRepository repo) => [
  // Words reuse the picture pages, so only the letters here.
  for (final c in repo.cardsFor(WorldId.abcForest))
    if (!c.isWord) c,
  ...repo.cardsFor(WorldId.beach123),
  ...repo.cardsFor(WorldId.shapeMountain),
  ...repo.cardsFor(WorldId.colorLake),
  ...repo.cardsFor(WorldId.natureGarden),
];
