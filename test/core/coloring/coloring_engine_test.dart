import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

ColoringPage page(List<Region> regions) => ColoringPage(
  id: 'p',
  theme: 't',
  width: 1000,
  height: 500,
  outlinePath: 'M0 0 L10 0 L10 10 Z',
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

  group('shipped pages', () {
    late ContentRepository repo;
    setUpAll(() async => repo = await ContentRepository.load(DiskPackAssets()));

    test('every page parses and every region can be tapped', () {
      final pages = [
        for (final c in repo.cardsFor(WorldId.abcForest))
          repo.page(c.coloringPageId!)!,
      ];
      expect(pages, hasLength(26));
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
