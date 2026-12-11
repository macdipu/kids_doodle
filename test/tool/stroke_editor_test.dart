import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

import '../../tool/stroke_editor/glyph_check.dart';
import '../../tool/stroke_editor/stroke_edits.dart';
import '../../tool/stroke_editor/stroke_json.dart';
import '../../tool/stroke_editor/trace_replay.dart';

/// The stroke editor's pure logic (FR-TRC-11, ADR-068): edits, the
/// generators' resampling rule, the on-glyph check of uppercase_fit_test,
/// the simulated trace and the exact shipped file format.
void main() {
  const root = 'assets/packs/script_latin';
  final strokeFiles =
      Directory('$root/strokes')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  StrokeSet load(String id) =>
      parseStrokeSet(File('$root/strokes/$id.json').readAsStringSync());
  ColoringPage page(String id) => ColoringPage.fromJson(
    jsonDecode(File('$root/pages/$id.json').readAsStringSync())
        as Map<String, dynamic>,
  );

  final line = addStroke(emptyStrokeSet('latin_test'), const [
    Offset(0.1, 0.1),
    Offset(0.5, 0.1),
    Offset(0.9, 0.1),
  ]);

  group('file format', () {
    test('every shipped stroke set round-trips byte for byte', () {
      expect(strokeFiles, hasLength(greaterThanOrEqualTo(74)));
      for (final f in strokeFiles) {
        // As stored in git: a Windows checkout may turn LF into CRLF.
        final text = f.readAsStringSync().replaceAll('\r\n', '\n');
        expect(encodeStrokeSet(parseStrokeSet(text)), text, reason: f.path);
      }
    });

    test('numbers: 3 decimals, no trailing zeros, ints bare', () {
      expect(formatNumber(1000), '1000');
      expect(formatNumber(0), '0');
      expect(formatNumber(1), '1');
      expect(formatNumber(0.5), '0.5');
      expect(formatNumber(0.1 + 0.2), '0.3');
      expect(formatNumber(0.45149), '0.451');
      expect(formatNumber(0.4505), '0.451');
      expect(formatNumber(0.07), '0.07');
      expect(formatNumber(-0.25), '-0.25');
    });

    test('a dot is written after its points, and only when set', () {
      final s = addStroke(line, const [Offset(0.5, 0.25)], isDot: true);
      expect(
        encodeStrokeSet(s),
        '{"id":"latin_test","width":1000,"height":1000,"baseline":0.85,'
        '"strokes":[{"order":1,"points":[[0.1,0.1],[0.5,0.1],[0.9,0.1]]},'
        '{"order":2,"points":[[0.5,0.25]],"isDot":true}]}\n',
      );
    });
  });

  group('edits', () {
    test('move clamps to the square', () {
      final s = movePoint(line, 0, 1, const Offset(1.4, -0.2));
      expect(s.strokes[0].points[1], const Offset(1, 0));
      expect(line.strokes[0].points[1], const Offset(0.5, 0.1));
    });

    test('insert, split and delete points', () {
      var s = insertPoint(line, 0, 0, Offset.zero);
      expect(s.strokes[0].points.first, Offset.zero);
      expect(s.strokes[0].points, hasLength(4));
      s = splitAfter(line, 0, 0);
      expect(s.strokes[0].points[1], const Offset(0.3, 0.1));
      s = splitAfter(line, 0, 2); // past the end: extends the last segment
      expect(s.strokes[0].points.last.dx, closeTo(1, 1e-9));
      s = deletePoint(line, 0, 1);
      expect(s.strokes[0].points, const [Offset(0.1, 0.1), Offset(0.9, 0.1)]);
      expect(deletePoint(s, 0, 0), same(s), reason: 'keeps two points');
    });

    test('add, delete and reorder strokes keep orders 1..n', () {
      var s = addStroke(line, const [Offset(0.5, 0.1), Offset(0.5, 0.9)]);
      s = addStroke(s, const [Offset(0.2, 0.5), Offset(0.8, 0.5)]);
      expect([for (final x in s.strokes) x.order], [1, 2, 3]);
      final moved = moveStroke(s, 2, 0);
      expect(moved.strokes[0].points.first, const Offset(0.2, 0.5));
      expect([for (final x in moved.strokes) x.order], [1, 2, 3]);
      final gone = deleteStroke(moved, 0);
      expect(gone.strokes.first.points, line.strokes.first.points);
      expect([for (final x in gone.strokes) x.order], [1, 2]);
    });

    test('issues mirror the validator and the 12–40 rule', () {
      expect(strokeIssues(emptyStrokeSet('x')), ['no strokes (error)']);
      expect(strokeIssues(line), [contains('fewer than 12')]);
      expect(strokeIssues(resampleAll(line)), isEmpty);
      final one = addStroke(emptyStrokeSet('x'), const [Offset(0.5, 0.5)]);
      expect(strokeIssues(one), [contains('too few points')]);
      // Shipped sets have no errors. Some have warnings or advice: the top
      // bar of 5 has 8 points and the 8 has 41 (gen_numbers.dart).
      for (final f in strokeFiles) {
        final issues = strokeIssues(parseStrokeSet(f.readAsStringSync()));
        expect(
          issues.where((i) => i.contains('(error)')),
          isEmpty,
          reason: f.path,
        );
      }
    });

    test('reverse and dot', () {
      final r = reverseStroke(line, 0);
      expect(r.strokes[0].points.first, const Offset(0.9, 0.1));
      expect(reverseStroke(r, 0), line);
      final d = setDot(line, 0, isDot: true);
      expect(d.strokes[0].isDot, isTrue);
      expect(d.strokes[0].points, const [Offset(0.1, 0.1)]);
      expect(insertPoint(d, 0, 1, const Offset(0.2, 0.2)), same(d));
      expect(setDot(d, 0, isDot: false).strokes[0].points, hasLength(2));
    });
  });

  group('resample', () {
    test('a line becomes 12–40 evenly spaced points, ends kept', () {
      final pts = resampleStroke(line, 0).strokes[0].points;
      expect(pts.length, inInclusiveRange(minPoints, maxPoints));
      expect(pts.first, const Offset(0.1, 0.1));
      expect(pts.last, const Offset(0.9, 0.1));
      final gaps = [
        for (var i = 1; i < pts.length; i++) (pts[i] - pts[i - 1]).distance,
      ];
      for (final g in gaps) {
        expect(g, closeTo(gaps.first, 1e-9));
      }
    });

    test('corners are kept', () {
      // An L: down then right; the corner (0.2, 0.8) must stay a point.
      final pts = resamplePoints(const [
        Offset(0.2, 0.1),
        Offset(0.2, 0.8),
        Offset(0.7, 0.8),
      ]);
      expect(pts, contains(const Offset(0.2, 0.8)));
      expect(pts.length, inInclusiveRange(minPoints, maxPoints));
    });

    test('a short stroke still gets 12 points, a long one at most 40', () {
      final short = resamplePoints(const [Offset(0.5, 0.5), Offset(0.52, 0.5)]);
      expect(short, hasLength(minPoints));
      final zigzag = [
        for (var i = 0; i <= 30; i++) Offset(i / 30, i.isEven ? 0.1 : 0.9),
      ];
      expect(
        resamplePoints(zigzag, cornerDeg: 179).length,
        lessThanOrEqualTo(maxPoints),
      );
    });

    test('resampled shipped sets still trace and stay on their glyphs', () {
      for (final l in ['A', 'B', 'O', 'S']) {
        final set = resampleAll(load('latin_$l'));
        for (final s in set.strokes) {
          expect(s.points.length, inInclusiveRange(minPoints, maxPoints));
        }
        expect(simulateTrace(set).complete, isTrue, reason: l);
        final p = page('page_latin_$l');
        final g = Glyph.fromPage(p);
        final report = checkOnGlyph(set, g, GlyphFrame.glyphBox(g.body));
        expect(report.offending, isEmpty, reason: l);
      }
    });
  });

  group('on-glyph check', () {
    test('every shipped capital passes with the ADR-058 frame', () {
      for (var c = 65; c <= 90; c++) {
        final l = String.fromCharCode(c);
        final g = Glyph.fromPage(page('page_latin_$l'));
        final report = checkOnGlyph(
          load('latin_$l'),
          g,
          GlyphFrame.glyphBox(g.body),
        );
        expect(report.offending, isEmpty, reason: l);
        expect(report.passes, isTrue, reason: '$l ${report.deepRatio}');
      }
    });

    test('a point dragged off the glyph is flagged, and only it', () {
      final g = Glyph.fromPage(page('page_latin_O'));
      final frame = GlyphFrame.glyphBox(g.body);
      final o = load('latin_O');
      // The middle of the O's counter.
      final moved = movePoint(o, 0, 3, const Offset(0.5, 0.475));
      final report = checkOnGlyph(moved, g, frame);
      expect([for (final p in report.offending) (p.stroke, p.index)], [(0, 3)]);
      expect(report.passes, isFalse);
      expect(report.isOk(0, 3), isFalse);
      expect(report.isOk(0, 4), isTrue);
    });

    test('frames map the square onto the page and back', () {
      final g = Glyph.fromPage(page('page_latin_A'));
      final f = GlyphFrame.glyphBox(g.body);
      // A's body spans 160–880: inset 55 gives 215–825 for 0.1–0.85.
      expect(f.toPage(const Offset(0.5, 0.1)), const Offset(512, 215));
      expect(f.toPage(const Offset(0.5, 0.85)).dy, closeTo(825, 1e-9));
      expect(f.toUnit(f.toPage(const Offset(0.3, 0.7))).dx, closeTo(0.3, 1e-9));
      final digit = Glyph.fromPage(page('page_latin_3'));
      final set = load('latin_3');
      final fit = GlyphFrame.fitStrokes(
        digit.bounds,
        strokeBounds(set),
        inset: 54,
      );
      expect(checkOnGlyph(set, digit, fit).offending, isEmpty);
    });
  });

  group('simulate trace', () {
    test('every shipped set completes with three stars', () {
      for (final f in strokeFiles) {
        final r = simulateTrace(parseStrokeSet(f.readAsStringSync()));
        expect(r.complete, isTrue, reason: '${f.path}: $r');
        expect(r.score.stars, 3, reason: '${f.path}: $r');
      }
    });

    test('steps one event at a time and moves the finger', () {
      final replay = TraceReplay(line);
      expect(replay.step(), isTrue);
      expect(replay.finger, const Offset(100, 100));
      while (replay.step()) {}
      expect(replay.finished, isTrue);
      expect(replay.finger, isNull);
      expect(replay.result.complete, isTrue);
    });

    test('an empty set never completes', () {
      expect(simulateTrace(emptyStrokeSet('x')).complete, isFalse);
    });
  });

  test('the app never imports the editor, so it never ships', () {
    final offenders = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.readAsStringSync().contains(
              RegExp(r'''import\s+['"][./]*tool/'''),
            ))
          f.path,
    ];
    expect(offenders, isEmpty);
  });
}
