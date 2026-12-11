import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/reveal_mask.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

import 'coloring_engine_test.dart' show page;

/// A 1000 × 500 page whose left half is one region; the right half is
/// background and never counts.
PageGeometry leftHalf() => PageGeometry.fromPage(
  page(const [Region(id: 'a', path: 'M0 0 L500 0 L500 500 L0 500 Z')]),
);

/// Rubs left to right in rows [step] apart across the left half.
void sweep(RevealMask mask, {required double step, double right = 500}) {
  for (var y = 0.0; y <= 500; y += step) {
    mask
      ..start(Offset(0, y))
      ..extend(Offset(right, y));
  }
}

void main() {
  group('magic reveal (FR-COL-05)', () {
    test('a fresh cover reveals nothing', () {
      final mask = RevealMask(leftHalf());
      expect(mask.revealed, 0);
      expect(mask.isDone, isFalse);
    });

    test('one dab clears about its circle of the picture', () {
      final mask = RevealMask(leftHalf(), radius: 50)
        ..start(const Offset(250, 250));
      // π·50² over 500·500 is about 3%.
      expect(mask.revealed, closeTo(0.031, 0.01));
      expect(mask.rubs, hasLength(1));
    });

    test('rubbing outside the picture reveals nothing', () {
      final mask = RevealMask(leftHalf(), radius: 40);
      sweep(mask, step: 40, right: 1000);
      // Rubbing the background half as well changes nothing.
      final picture = mask.revealed;
      final background = RevealMask(leftHalf(), radius: 40)
        ..start(const Offset(800, 250))
        ..extend(const Offset(950, 250));
      expect(background.revealed, 0);
      expect(picture, 1);
    });

    test('half rubbed is not done; rubbing it all is', () {
      final mask = RevealMask(leftHalf(), radius: 35);
      sweep(mask, step: 60, right: 250);
      expect(mask.revealed, closeTo(0.5, 0.08));
      expect(mask.isDone, isFalse);
      sweep(mask, step: 60);
      expect(mask.isDone, isTrue);
    });

    test('done at 90 %, not before', () {
      final mask = RevealMask(leftHalf(), radius: 20);
      // Rub everything but a strip of about 12 % at the bottom.
      sweep(mask, step: 30, right: 500);
      expect(mask.isDone, isTrue);
      final partial = RevealMask(leftHalf(), radius: 20);
      for (var y = 0.0; y <= 420; y += 30) {
        partial
          ..start(Offset(0, y))
          ..extend(Offset(500, y));
      }
      expect(partial.revealed, lessThan(RevealMask.doneAt));
    });

    test('a long fast swipe clears its whole path', () {
      final mask = RevealMask(leftHalf(), radius: 30)
        ..start(const Offset(0, 250))
        ..extend(const Offset(500, 250));
      final dab = RevealMask(leftHalf(), radius: 30)
        ..start(const Offset(250, 250));
      // 500 long, 60 wide, plus the round ends: about 13 % of the half.
      expect(mask.revealed, greaterThan(dab.revealed * 3));
    });

    test('the cover hides the picture except where rubbed', () async {
      final geo = leftHalf();
      const blue = Color(0xFF1E88E5);
      const size = Size(400, 200);
      final mask = RevealMask(geo, radius: 60)..start(const Offset(250, 250));
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      paintColoringPage(
        canvas,
        size,
        geo,
        const ColoringDocument().withFill('a', const SolidFill(blue)),
      );
      paintRevealCover(canvas, size, geo, mask);
      final image = await recorder.endRecording().toImage(400, 200);
      final d = (await image.toByteData())!;
      Color at(Offset pagePoint) {
        final c = geo.fit(size).toCanvas(pagePoint);
        final i = (c.dy.round() * 400 + c.dx.round()) * 4;
        return Color.fromARGB(
          255,
          d.getUint8(i),
          d.getUint8(i + 1),
          d.getUint8(i + 2),
        );
      }

      expect(at(const Offset(250, 250)), blue); // rubbed
      expect(at(const Offset(100, 100)), isNot(blue)); // still covered
      expect(at(const Offset(100, 100)), isNot(const Color(0xFFFFFFFF)));
    });

    test('a faded cover shows the whole picture', () async {
      final geo = leftHalf();
      const blue = Color(0xFF1E88E5);
      final recorder = PictureRecorder();
      final canvas = Canvas(recorder);
      paintColoringPage(
        canvas,
        const Size(400, 200),
        geo,
        const ColoringDocument().withFill('a', const SolidFill(blue)),
      );
      paintRevealCover(
        canvas,
        const Size(400, 200),
        geo,
        RevealMask(geo),
        opacity: 0,
      );
      final image = await recorder.endRecording().toImage(400, 200);
      final d = (await image.toByteData())!;
      const i = (40 * 400 + 40) * 4;
      expect(
        Color.fromARGB(
          255,
          d.getUint8(i),
          d.getUint8(i + 1),
          d.getUint8(i + 2),
        ),
        blue,
      );
    });
  });

  test('reveal turns the page into the picture, undoably', () {
    final s = ColoringSession(regionIds: ['a', 'b'])
      ..fill('a', const SolidFill(Color(0xFF000000)))
      ..reveal({
        'a': const SolidFill(Color(0xFF1E88E5)),
        'b': const SolidFill(Color(0xFFE53935)),
        'zz': const SolidFill(Color(0xFFE53935)),
      });
    expect(s.isComplete, isTrue);
    expect(s.document.fills.keys, ['a', 'b']);
    expect(s.undo(), isTrue);
    expect(s.document.fills['a'], const SolidFill(Color(0xFF000000)));
  });
}
