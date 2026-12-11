import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/brush_renderer.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/drawing/drawing_thumbnailer.dart';

DrawStroke stroke(BrushType brush, {int seed = 1}) {
  const pts = [Offset(0.2, 0.3), Offset(0.5, 0.5), Offset(0.8, 0.45)];
  return DrawStroke(
    brush: brush,
    color: 0xFFE53935,
    width: 0.05,
    points: pts,
    times: const [0, 10, 20],
    seed: seed,
  );
}

/// A solid image standing in for the drawing pad's baked strokes.
Image solid(Color color, int side) {
  final recorder = PictureRecorder();
  Canvas(recorder).drawRect(
    Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(side, side);
  picture.dispose();
  return image;
}

Future<(int, int, Uint8List)> decode(Uint8List png) async {
  final codec = await instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  final image = frame.image;
  final data = await image.toByteData();
  final result = (image.width, image.height, data!.buffer.asUint8List());
  image.dispose();
  codec.dispose();
  return result;
}

Future<Uint8List> rgba(
  List<DrawStroke> strokes, {
  required bool texture,
}) async {
  final recorder = PictureRecorder();
  paintDrawing(
    Canvas(recorder),
    const Size(96, 96),
    'white',
    strokes,
    texture: texture,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(96, 96);
  final data = await image.toByteData();
  image.dispose();
  picture.dispose();
  return data!.buffer.asUint8List();
}

void main() {
  test(
    'a 256 px PNG is drawn from the strokes when nothing is baked',
    () async {
      final t = DrawingThumbnailer();
      final png = await t.thumbnail(
        DrawingDocument(strokes: [stroke(BrushType.chalk)]),
      );
      final (w, h, pixels) = await decode(png);
      expect((w, h), (256, 256));
      expect(pixels.any((v) => v != 255), isTrue, reason: 'the stroke shows');
      expect(t.renders, 1);
    },
  );

  test('an unchanged drawing reuses the last PNG without drawing', () async {
    final t = DrawingThumbnailer();
    final a = stroke(BrushType.crayon);
    final first = await t.thumbnail(DrawingDocument(strokes: [a]));
    // A fresh document with the very same strokes, as a later save makes.
    final again = await t.thumbnail(DrawingDocument(strokes: [a]));
    expect(identical(first, again), isTrue);
    expect(t.renders, 1);

    await t.thumbnail(DrawingDocument(strokes: [a, stroke(BrushType.chalk)]));
    expect(t.renders, 2, reason: 'a new stroke is drawn');
    await t.thumbnail(DrawingDocument(background: 'sky', strokes: [a]));
    expect(t.renders, 3, reason: 'a new background is drawn');
  });

  test(
    'the thumbnail is scaled from the baked image, which is disposed',
    () async {
      final t = DrawingThumbnailer();
      final baked = solid(const Color(0xFF1E88E5), 900);
      final png = await t.thumbnail(
        DrawingDocument(strokes: [stroke(BrushType.chalk)]),
        baked: baked,
      );
      expect(baked.debugDisposed, isTrue);
      final (w, h, pixels) = await decode(png);
      expect((w, h), (256, 256));
      // Every pixel is the baked blue: the strokes were not redrawn.
      for (var i = 0; i < pixels.length; i += 4) {
        expect(
          [pixels[i], pixels[i + 1], pixels[i + 2]],
          [0x1E, 0x88, 0xE5],
          reason: 'pixel ${i ~/ 4}',
        );
      }
    },
  );

  test('a wide drawing is letterboxed in the square (ADR-066)', () async {
    final t = DrawingThumbnailer();
    // Twice as wide as tall: a 256 x 128 band in the middle.
    final baked = solid(const Color(0xFF1E88E5), 64);
    final png = await t.thumbnail(
      DrawingDocument(
        background: 'night',
        aspect: 2,
        strokes: [stroke(BrushType.chalk)],
      ),
      baked: baked,
    );
    final (w, h, pixels) = await decode(png);
    expect((w, h), (256, 256));
    List<int> at(int x, int y) {
      final i = (y * w + x) * 4;
      return [pixels[i], pixels[i + 1], pixels[i + 2]];
    }

    // Bands above and below in the night sky's top and bottom colours.
    expect(at(128, 10), [0x1A, 0x23, 0x7E]);
    expect(at(128, 245), [0x45, 0x27, 0xA0]);
    // The drawing fills the middle edge to edge, undistorted.
    expect(at(2, 128), [0x1E, 0x88, 0xE5]);
    expect(at(128, 70), [0x1E, 0x88, 0xE5]);
    expect(at(128, 185), [0x1E, 0x88, 0xE5]);
  });

  test('a tall drawing is letterboxed with its background', () async {
    final t = DrawingThumbnailer();
    final png = await t.thumbnail(
      const DrawingDocument(background: 'cream', aspect: 0.5),
    );
    final (w, h, pixels) = await decode(png);
    expect((w, h), (256, 256));
    // Cream everywhere: bands left and right match the drawing.
    for (final x in [5, 128, 250]) {
      final i = (128 * w + x) * 4;
      expect([pixels[i], pixels[i + 1], pixels[i + 2]], [0xFF, 0xF8, 0xE1]);
    }
    // A new shape is a new picture.
    await t.thumbnail(const DrawingDocument(background: 'cream'));
    expect(t.renders, 2);
  });

  test('a reused PNG still disposes the baked image it was handed', () async {
    final t = DrawingThumbnailer();
    final doc = DrawingDocument(strokes: [stroke(BrushType.marker)]);
    await t.thumbnail(doc);
    final baked = solid(const Color(0xFF000000), 64);
    await t.thumbnail(doc, baked: baked);
    expect(baked.debugDisposed, isTrue);
    expect(t.renders, 1);
  });

  test(
    'the texture-free preview skips the specks but keeps the line',
    () async {
      for (final brush in [
        BrushType.chalk,
        BrushType.crayon,
        BrushType.glitter,
      ]) {
        final strokes = [stroke(brush)];
        final full = await rgba(strokes, texture: true);
        final lite = await rgba(strokes, texture: false);
        expect(full, isNot(lite), reason: '${brush.name} drops its specks');
        expect(lite.any((v) => v != 255), isTrue, reason: '${brush.name} line');
      }
      // Brushes without specks look the same either way.
      final marker = [stroke(BrushType.marker)];
      expect(
        await rgba(marker, texture: false),
        await rgba(marker, texture: true),
      );
    },
  );
}
