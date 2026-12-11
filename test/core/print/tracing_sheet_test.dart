import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_layout.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_pdf.dart';
import 'package:smart_kids_doodle/core/print/tracing_sheet_sets.dart';

import '../content/content_repository_test.dart' show DiskPackAssets;

/// Every point a mark covers, widened by its stroke or radius.
Rect markBounds(SheetMark m) {
  Rect around(Iterable<Offset> pts, double pad) {
    final xs = pts.map((p) => p.dx);
    final ys = pts.map((p) => p.dy);
    return Rect.fromLTRB(
      xs.reduce((a, b) => a < b ? a : b) - pad,
      ys.reduce((a, b) => a < b ? a : b) - pad,
      xs.reduce((a, b) => a > b ? a : b) + pad,
      ys.reduce((a, b) => a > b ? a : b) + pad,
    );
  }

  return switch (m) {
    SheetLine(:final points, :final width) => around(points, width / 2),
    SheetDisc(:final center, :final radius) => around([center], radius),
    SheetPolygon(:final points) => around(points, 0),
    // Helvetica caps are under 0.75 em; text width is checked loosely.
    SheetText(:final at, :final size, :final text) => Rect.fromLTRB(
      at.dx,
      at.dy - size * 0.75,
      at.dx + text.length * size * 0.6,
      at.dy + size * 0.25,
    ),
  };
}

int pageObjects(List<int> pdf) =>
    RegExp(r'/Type\s*/Page(?![a-zA-Z])').allMatches(latin1.decode(pdf)).length;

void main() {
  late ContentRepository content;
  setUpAll(
    () async => content = await ContentRepository.load(DiskPackAssets()),
  );

  test('each set lists its single-glyph cards in teaching order', () {
    List<String> ids(TracingSheetSet s) =>
        tracingSheetGlyphs(content, s).map((g) => g.cardId).toList();
    expect(ids(TracingSheetSet.uppercase), [
      for (var c = 65; c <= 90; c++) 'latin_${String.fromCharCode(c)}',
    ]);
    expect(ids(TracingSheetSet.lowercase), [
      for (var c = 97; c <= 122; c++) 'latin_lower_${String.fromCharCode(c)}',
    ]);
    // 10–20 are traced digit by digit, so only 0–9 print.
    expect(ids(TracingSheetSet.numbers), [
      for (var n = 0; n < 10; n++) 'latin_$n',
    ]);
    expect(ids(TracingSheetSet.shapes), hasLength(12));
    expect(ids(TracingSheetSet.shapes), everyElement(startsWith('shapes_')));
  });

  test('one row per card: every card is placed once, in order', () {
    for (final set in TracingSheetSet.values) {
      final glyphs = tracingSheetGlyphs(content, set);
      for (final rows in [4, 6]) {
        final pages = layoutTracingSheets(
          TracingSheetRequest(
            title: set.label,
            glyphs: glyphs,
            rowsPerPage: rows,
          ),
        );
        expect(pages, hasLength((glyphs.length / rows).ceil()));
        expect(
          pages.expand((p) => p.cardIds).toList(),
          glyphs.map((g) => g.cardId).toList(),
        );
        for (final p in pages) {
          expect(p.cardIds.length, lessThanOrEqualTo(rows));
          // One direction arrow per row, on the model.
          expect(
            p.marks.whereType<SheetPolygon>(),
            hasLength(p.cardIds.length),
          );
        }
      }
    }
  });

  test('all guides and glyphs stay inside the page margins', () {
    for (final paper in SheetPaper.values) {
      final area = SheetMetrics.content(paper);
      for (final set in TracingSheetSet.values) {
        final pages = layoutTracingSheets(
          TracingSheetRequest(
            title: 'Tracing - ${set.label}',
            glyphs: tracingSheetGlyphs(content, set),
            childName: 'Mia',
            paper: paper,
          ),
        );
        for (final p in pages) {
          for (final m in p.marks) {
            final b = markBounds(m);
            expect(
              area.inflate(0.01).contains(b.topLeft) &&
                  area.inflate(0.01).contains(b.bottomRight),
              isTrue,
              reason: '$paper ${set.name} ${p.cardIds} $m $b outside $area',
            );
          }
        }
      }
    }
  });

  test('copies fade out across the row and the last slot is left empty', () {
    final g = tracingSheetGlyphs(content, TracingSheetSet.uppercase).first;
    final page = layoutTracingSheets(
      TracingSheetRequest(title: 'A', glyphs: [g], rowsPerPage: 6),
    ).single;
    final glyphLines = page.marks
        .whereType<SheetLine>()
        .where((l) => l.width > 2)
        .toList();
    final grays = glyphLines.map((l) => l.gray).toSet().toList()..sort();
    expect(grays.first, lessThan(0.2)); // the dark model
    expect(grays.length, greaterThanOrEqualTo(3)); // then fading copies
    expect(grays.last, lessThan(0.9)); // still visible on paper
    // Nothing drawn in the right-hand slot, apart from the handwriting lines.
    final area = SheetMetrics.content(SheetPaper.a4);
    final rightmost = glyphLines
        .expand((l) => l.points)
        .map((p) => p.dx)
        .reduce((a, b) => a > b ? a : b);
    expect(rightmost, lessThan(area.right - 60));
  });

  test('dashes follow the stroke with gaps', () {
    const line = StrokeSet(
      id: 'test_line',
      width: 1000,
      height: 1000,
      strokes: [
        Stroke(order: 1, points: [Offset(0.5, 0.1), Offset(0.5, 0.85)]),
      ],
    );
    final page = layoutTracingSheets(
      const TracingSheetRequest(
        title: 'I',
        glyphs: [SheetGlyph('test_line', line)],
        midline: false,
      ),
    ).single;
    final model = page.marks
        .whereType<SheetLine>()
        .where((l) => l.gray == 0.15)
        .toList();
    expect(model.length, greaterThan(5));
    for (final d in model) {
      expect(d.points.first.dx, closeTo(d.points.last.dx, 1e-9));
    }
    // Gaps between dashes, so it is not a solid line.
    expect(model[1].points.first.dy, greaterThan(model[0].points.last.dy));
  });

  test('the PDF is valid, one page per 6 rows', () async {
    final glyphs = tracingSheetGlyphs(content, TracingSheetSet.uppercase);
    final pdf = await buildTracingSheetPdf(
      TracingSheetRequest(title: 'Tracing', glyphs: glyphs, childName: 'Mia'),
      compress: false,
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
    expect(
      latin1.decode(pdf.sublist(pdf.length - 7)).trim(),
      endsWith('%%EOF'),
    );
    expect(pageObjects(pdf), 5); // 26 cards / 6 rows
    expect(latin1.decode(pdf), contains('(Mia)'));

    final letter = await buildTracingSheetPdf(
      TracingSheetRequest(
        title: 'Shapes',
        glyphs: tracingSheetGlyphs(content, TracingSheetSet.shapes),
        paper: SheetPaper.letter,
        rowsPerPage: 4,
        midline: false,
      ),
      compress: false,
    );
    expect(pageObjects(letter), 3);
    expect(latin1.decode(letter), contains('/MediaBox[0 0 612 792]'));

    // The compressed file the app shares is valid too.
    final small = await buildTracingSheetPdf(
      TracingSheetRequest(title: 'Tracing', glyphs: glyphs),
    );
    expect(ascii.decode(small.sublist(0, 5)), '%PDF-');
    expect(small.length, lessThan(pdf.length));
  });

  test('a name the PDF font cannot draw leaves the name line blank', () async {
    final glyphs = tracingSheetGlyphs(content, TracingSheetSet.numbers);
    const name = 'মিয়া';
    final page = layoutTracingSheets(
      TracingSheetRequest(title: 'Numbers', glyphs: glyphs, childName: name),
    ).first;
    expect(
      page.marks.whereType<SheetText>().map((t) => t.text),
      isNot(contains(name)),
    );
    final pdf = await buildTracingSheetPdf(
      TracingSheetRequest(title: 'Numbers', glyphs: glyphs, childName: name),
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });
}
