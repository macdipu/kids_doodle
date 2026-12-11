import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/brush_renderer.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

const side = 96;

DrawStroke line(
  BrushType brush, {
  bool mirror = false,
  List<double>? pressures,
  int seed = 1,
  List<Offset>? points,
  String? shape,
}) {
  final pts =
      points ?? const [Offset(0.2, 0.3), Offset(0.4, 0.5), Offset(0.5, 0.45)];
  return DrawStroke(
    brush: brush,
    color: 0xFFE53935,
    width: 0.05,
    points: pts,
    times: [for (var i = 0; i < pts.length; i++) i * 10],
    seed: seed,
    mirror: mirror,
    pressures: pressures,
    shape: shape,
  );
}

Future<Uint8List> pixels(
  List<DrawStroke> strokes, {
  String background = 'white',
}) async {
  final recorder = PictureRecorder();
  paintDrawing(Canvas(recorder), const Size(96, 96), background, strokes);
  final picture = recorder.endRecording();
  final image = await picture.toImage(side, side);
  final data = await image.toByteData();
  return data!.buffer.asUint8List();
}

/// Count of pixels that are not the plain white page.
int inked(Uint8List rgba) {
  var n = 0;
  for (var i = 0; i < rgba.length; i += 4) {
    if (rgba[i] != 255 || rgba[i + 1] != 255 || rgba[i + 2] != 255) n++;
  }
  return n;
}

/// Ink in the left or right half of the canvas.
int inkedIn(Uint8List rgba, {required bool left}) {
  var n = 0;
  for (var y = 0; y < side; y++) {
    for (var x = 0; x < side; x++) {
      final inLeft = x < side / 2;
      if (inLeft != left) continue;
      final i = (y * side + x) * 4;
      if (rgba[i] != 255 || rgba[i + 1] != 255 || rgba[i + 2] != 255) n++;
    }
  }
  return n;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final brush in drawingBrushes) {
    test('${brush.name} leaves ink on the page', () async {
      final shape = brush == BrushType.stamp ? 'heart' : null;
      expect(
        inked(await pixels([line(brush, shape: shape)])),
        greaterThan(100),
      );
    });
  }

  test('a single tap draws a dot with every brush', () async {
    for (final brush in drawingBrushes) {
      final px = await pixels([
        line(brush, points: const [Offset(0.5, 0.5)], shape: 'star'),
      ]);
      expect(inked(px), greaterThan(20), reason: brush.name);
    }
  });

  test('the same stroke and seed redraw identically', () async {
    for (final brush in [
      BrushType.glitter,
      BrushType.chalk,
      BrushType.crayon,
    ]) {
      final a = await pixels([line(brush, seed: 5)]);
      final b = await pixels([line(brush, seed: 5)]);
      expect(a, b, reason: brush.name);
      final c = await pixels([line(brush, seed: 6)]);
      expect(a, isNot(c), reason: '${brush.name} texture follows the seed');
    }
  });

  test(
    'mirror mode draws the reflection on the other half (FR-DRW-02)',
    () async {
      final one = await pixels([line(BrushType.marker)]);
      final both = await pixels([line(BrushType.marker, mirror: true)]);
      expect(
        inkedIn(one, left: false),
        lessThan(inkedIn(one, left: true) ~/ 3),
      );
      final l = inkedIn(both, left: true);
      final r = inkedIn(both, left: false);
      expect(r, greaterThan(l ~/ 2));
      expect((l - r).abs(), lessThan(l ~/ 4)); // roughly symmetric
    },
  );

  test('pressure changes the line width (FR-DRW-06)', () async {
    final light = await pixels([
      line(BrushType.marker, pressures: const [0.1, 0.1, 0.1]),
    ]);
    final hard = await pixels([
      line(BrushType.marker, pressures: const [1, 1, 1]),
    ]);
    expect(inked(hard), greaterThan(inked(light)));
  });

  test(
    'backgrounds differ, and strokes stay when switching (FR-DRW-04)',
    () async {
      final seen = <int>{};
      for (final id in drawingBackgrounds) {
        final px = await pixels(const [], background: id);
        seen.add(Object.hashAll(px));
      }
      expect(seen, hasLength(drawingBackgrounds.length));
      final onNight = await pixels([
        line(BrushType.crayon),
      ], background: 'night');
      final emptyNight = await pixels(const [], background: 'night');
      expect(onNight, isNot(emptyNight));
    },
  );

  test('renderDrawingPng makes a PNG of the requested size', () async {
    final png = await renderDrawingPng(
      DrawingDocument(strokes: [line(BrushType.neon)]),
      size: 64,
    );
    expect(png.sublist(0, 4), [137, 80, 78, 71]);
    final bd = ByteData.sublistView(png);
    expect(bd.getUint32(16), 64);
    expect(bd.getUint32(20), 64);
  });

  group('canvas aspect (ADR-066)', () {
    Future<(int, int, Uint8List)> decode(Uint8List png) async {
      final codec = await instantiateImageCodec(png);
      final image = (await codec.getNextFrame()).image;
      final data = await image.toByteData();
      final out = (image.width, image.height, data!.buffer.asUint8List());
      image.dispose();
      codec.dispose();
      return out;
    }

    bool inkAt(Uint8List rgba, int w, int x, int y) {
      final i = (y * w + x) * 4;
      return rgba[i] != 255 || rgba[i + 1] != 255 || rgba[i + 2] != 255;
    }

    final across = line(
      BrushType.marker,
      points: const [Offset(0.2, 0.3), Offset(0.8, 0.3)],
    );

    test('an old (version 1) drawing renders exactly as before', () async {
      final old = DrawingDocument.fromJson({
        'version': 1,
        'background': 'white',
        'strokes': [across.toJson()],
      });
      expect(old.aspect, 1);
      final png = await renderDrawingPng(old, size: side);
      final (w, h, rgba) = await decode(png);
      expect((w, h), (side, side));
      // Pixel for pixel what the square canvas painted before ADR-066
      // (fractions scaled by the side on both axes).
      expect(rgba, await pixels([across]));
      expect(inkAt(rgba, w, 48, 29), isTrue); // y = 0.3 * 96
      expect(inkAt(rgba, w, 48, 70), isFalse);
    });

    test('points scale by the width on a tall canvas', () async {
      // Half as wide as tall: y runs 0..2. A line at y = 1.5 sits three
      // quarters of the way down; the width is 5% of the canvas width.
      final doc = DrawingDocument(
        aspect: 0.5,
        strokes: [
          line(
            BrushType.marker,
            points: const [Offset(0.2, 1.5), Offset(0.8, 1.5)],
          ),
        ],
      );
      final (w, h, rgba) = await decode(await renderDrawingPng(doc, size: 128));
      expect((w, h), (64, 128));
      expect(inkAt(rgba, w, 32, 96), isTrue);
      expect(inkAt(rgba, w, 32, 32), isFalse);
      expect(inkAt(rgba, w, 32, 101), isFalse); // 5% of 64 = 3.2 px wide
    });

    test('the export keeps a wide drawing wide at full size', () async {
      final png = await renderDrawingPng(
        DrawingDocument(aspect: 1.6, strokes: [across]),
        size: 1536,
      );
      final bd = ByteData.sublistView(png);
      expect(bd.getUint32(16), 1536);
      expect(bd.getUint32(20), 960);
    });

    test(
      'mirror reflects about the vertical centre of a wide canvas',
      () async {
        final doc = DrawingDocument(
          aspect: 2,
          strokes: [
            line(
              BrushType.marker,
              mirror: true,
              points: const [Offset(0.1, 0.1), Offset(0.1, 0.4)],
            ),
          ],
        );
        final (w, h, rgba) = await decode(
          await renderDrawingPng(doc, size: 128),
        );
        expect((w, h), (128, 64));
        // The stroke at x = 0.1 and its twin at x = 0.9, both down to y = 0.4
        // (51 px), nothing in the middle.
        expect(inkAt(rgba, w, 13, 40), isTrue);
        expect(inkAt(rgba, w, 115, 40), isTrue);
        expect(inkAt(rgba, w, 64, 40), isFalse);
        expect(inkAt(rgba, w, 115, 60), isFalse);
      },
    );

    test('drawingPixelSize keeps the long side', () {
      expect(drawingPixelSize(1, 256), (256, 256));
      expect(drawingPixelSize(2, 256), (256, 128));
      expect(drawingPixelSize(0.5, 256), (128, 256));
    });
  });
}
