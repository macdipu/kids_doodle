import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/sticker_gesture.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';

import 'coloring_engine_test.dart' show page;

const star = StickerPlacement(
  shape: 'star',
  center: Offset(100, 100),
  size: 50,
);

StickerGesture grab([StickerPlacement s = star]) =>
    StickerGesture(s, minSize: 20, maxSize: 200);

void main() {
  group('sticker placements (FR-COL-06)', () {
    test('save and load; a bad sticker is dropped', () {
      final doc = const ColoringDocument().withStickers([
        star,
        star.copyWith(rotation: math.pi / 4),
      ]);
      final back = ColoringDocument.fromJson(doc.toJson());
      expect(back.stickers.first, star);
      expect(back.stickers.last.rotation, closeTo(math.pi / 4, 0.001));
      // No rotation is not written.
      expect(star.toJson().containsKey('rot'), isFalse);
      final mixed = ColoringDocument.fromJson({
        'fills': <String, dynamic>{},
        'stickers': [
          star.toJson(),
          {'shape': 'heart', 'x': 1, 'y': 2},
          {'shape': 'heart', 'x': 1, 'y': 2, 'size': -3},
          'nope',
        ],
      });
      expect(mixed.stickers, [star]);
    });

    test('stickers count as painted and survive a region change', () {
      final doc = const ColoringDocument().withStickers([star]);
      expect(doc.isEmpty, isFalse);
      expect(doc.onlyRegions(const ['zz']).stickers, [star]);
      // A fill keeps the stickers.
      expect(doc.withFill('a', const SolidFill(Color(0xFF000000))).stickers, [
        star,
      ]);
    });

    test('place, move and remove are each one undo step', () {
      final s = ColoringSession(regionIds: ['a'])..placeSticker(star);
      final moved = star.copyWith(center: const Offset(300, 200));
      expect(s.updateSticker(0, moved), isTrue);
      expect(s.updateSticker(0, moved), isFalse); // no change, no step
      expect(s.updateSticker(5, moved), isFalse);
      expect(s.removeSticker(0), isTrue);
      expect(s.document.stickers, isEmpty);
      s.undo();
      expect(s.document.stickers, [moved]);
      s.undo();
      expect(s.document.stickers, [star]);
      // A fill and clear keep the undo story straight.
      s
        ..fill('a', const SolidFill(Color(0xFF000000)))
        ..clear();
      expect(s.document.isEmpty, isTrue);
      s.undo();
      expect(s.document.stickers, [star]);
    });
  });

  group('sticker gesture', () {
    test('one finger drags', () {
      final g = grab()
        ..add(1, const Offset(110, 100))
        ..move(1, const Offset(160, 130));
      expect(g.sticker.center, const Offset(150, 130));
      expect(g.sticker.size, 50);
      g.remove(1);
      expect(g.isActive, isFalse);
    });

    test('two fingers pinch about their midpoint and turn', () {
      final g = grab()
        ..add(1, const Offset(80, 100))
        ..add(2, const Offset(120, 100))
        // Spread to twice the distance and turn a quarter.
        ..move(1, const Offset(100, 60))
        ..move(2, const Offset(100, 140));
      expect(g.sticker.size, closeTo(100, 0.01));
      expect(g.sticker.rotation, closeTo(math.pi / 2, 0.001));
      expect(g.sticker.center.dx, closeTo(100, 0.01));
      expect(g.sticker.center.dy, closeTo(100, 0.01));
    });

    test('size stays within its limits', () {
      final g = grab()
        ..add(1, const Offset(90, 100))
        ..add(2, const Offset(110, 100))
        ..move(2, const Offset(1000, 100));
      expect(g.sticker.size, 200);
      g.move(2, const Offset(91, 100));
      expect(g.sticker.size, 20);
    });

    test('a finger joining or lifting never makes it jump', () {
      final g = grab()
        ..add(1, const Offset(100, 100))
        ..move(1, const Offset(150, 100));
      final before = g.sticker;
      g.add(2, const Offset(300, 300));
      expect(g.sticker, before);
      g
        ..move(2, const Offset(320, 300))
        ..remove(2);
      final after = g.sticker;
      g.move(1, const Offset(151, 100));
      expect((g.sticker.center - after.center).distance, closeTo(1, 0.01));
      // A third finger is ignored.
      g
        ..add(2, const Offset(10, 10))
        ..add(3, const Offset(20, 20));
      expect(g.has(3), isFalse);
    });
  });

  test('a sticker paints its colour on the page, under the outline', () async {
    final geo = PageGeometry.fromPage(
      page(const [Region(id: 'a', path: 'M0 0 L1000 0 L1000 500 L0 500 Z')]),
    );
    final recorder = PictureRecorder();
    paintColoringPage(
      Canvas(recorder),
      const Size(400, 200),
      geo,
      const ColoringDocument().withStickers([
        const StickerPlacement(
          shape: 'circle',
          center: Offset(500, 250),
          size: 200,
        ),
      ]),
    );
    final image = await recorder.endRecording().toImage(400, 200);
    final d = (await image.toByteData())!;
    Color at(int x, int y) {
      final i = (y * 400 + x) * 4;
      return Color.fromARGB(
        255,
        d.getUint8(i),
        d.getUint8(i + 1),
        d.getUint8(i + 2),
      );
    }

    expect(at(200, 100), shapeColors['circle']);
    expect(at(40, 40), const Color(0xFFFFFFFF));
    expect(stickerShapes.every(shapeColors.containsKey), isTrue);
  });
}
