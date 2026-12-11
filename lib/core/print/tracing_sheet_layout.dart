import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// Paper sizes for tracing sheets, in PDF points (1/72 inch).
enum SheetPaper {
  a4(595.28, 841.89),
  letter(612, 792);

  SheetPaper(this.width, this.height);

  final double width;
  final double height;
}

/// One card to print: its id (for checks) and its stroke set (0–1 square,
/// baseline 0.85, docs/CONTENT_SPEC.md).
class SheetGlyph {
  const SheetGlyph(this.cardId, this.strokes);

  final String cardId;
  final StrokeSet strokes;
}

/// What to print. Plain data, so it can cross into an isolate.
class TracingSheetRequest {
  const TracingSheetRequest({
    required this.title,
    required this.glyphs,
    this.childName,
    this.paper = SheetPaper.a4,
    this.rowsPerPage = 6,
    this.midline = true,
  });

  /// Printed in the page header (Parent Zone text, not for the child).
  final String title;
  final List<SheetGlyph> glyphs;

  /// Printed after "Name:"; a blank line when null or not printable.
  final String? childName;
  final SheetPaper paper;

  /// One card per row.
  final int rowsPerPage;

  /// Draw the dashed x-height line (0.4); off for shapes.
  final bool midline;
}

/// Something to draw on a page. Coordinates are points from the top left.
sealed class SheetMark {
  const SheetMark(this.gray);

  /// 0 is black, 1 is white.
  final double gray;
}

/// An open polyline stroked with round caps.
class SheetLine extends SheetMark {
  const SheetLine(this.points, this.width, super.gray);

  final List<Offset> points;
  final double width;
}

/// A filled circle.
class SheetDisc extends SheetMark {
  const SheetDisc(this.center, this.radius, super.gray);

  final Offset center;
  final double radius;
}

/// A filled polygon (the direction arrowhead).
class SheetPolygon extends SheetMark {
  const SheetPolygon(this.points, super.gray);

  final List<Offset> points;
}

/// Text in the built-in Helvetica; [at] is the left end of the baseline.
class SheetText extends SheetMark {
  const SheetText(this.text, this.at, this.size, super.gray);

  final String text;
  final Offset at;
  final double size;
}

class SheetPage {
  const SheetPage(this.marks, this.cardIds);

  final List<SheetMark> marks;

  /// The cards on this page, top row first.
  final List<String> cardIds;
}

/// Page geometry shared by the layout and its tests.
abstract final class SheetMetrics {
  static const margin = 36.0;
  static const header = 44.0;

  /// The normalised y drawn at the top of a row; 0.98 (descender) stays
  /// inside the row pitch.
  static const rowTopY = 0.06;
  static const capY = 0.1;
  static const midY = 0.4;
  static const baseY = 0.85;

  /// The rect that every mark must stay inside.
  static Rect content(SheetPaper paper) => Rect.fromLTRB(
    margin,
    margin,
    paper.width - margin,
    paper.height - margin,
  );
}

/// Lays out tracing sheets: one card per row on handwriting lines, a
/// dark model with start dots and a direction arrow, then copies whose
/// dashed guides fade out, and an empty slot to write alone.
///
/// Pure: the same request always gives the same pages.
List<SheetPage> layoutTracingSheets(TracingSheetRequest r) {
  final rows = math.max(1, r.rowsPerPage);
  final area = SheetMetrics.content(r.paper);
  final top = area.top + SheetMetrics.header;
  final pitch = (area.bottom - top) / rows;
  final s = pitch; // side of the glyph's 0–1 square
  final pageCount = math.max(1, (r.glyphs.length / rows).ceil());
  final pages = <SheetPage>[];
  for (var p = 0; p < pageCount; p++) {
    final marks = <SheetMark>[..._header(r, area, p, pageCount)];
    final ids = <String>[];
    for (var i = 0; i < rows; i++) {
      final index = p * rows + i;
      if (index >= r.glyphs.length) break;
      final g = r.glyphs[index];
      ids.add(g.cardId);
      final rowTop = top + i * pitch;
      marks
        ..addAll(_guides(area, rowTop, s, midline: r.midline))
        ..addAll(_row(g.strokes, area, rowTop, s));
    }
    pages.add(SheetPage(marks, ids));
  }
  return pages;
}

/// Only Latin-1 can be drawn with the built-in PDF font.
bool sheetTextPrintable(String s) => s.runes.every((c) => c >= 32 && c <= 255);

List<SheetMark> _header(
  TracingSheetRequest r,
  Rect area,
  int page,
  int pageCount,
) {
  const size = 14.0;
  final y = area.top + size;
  final name = r.childName?.trim();
  const nameX = 0.55;
  final nameLeft = area.left + area.width * nameX;
  return [
    SheetText(
      sheetTextPrintable(r.title) ? r.title : 'Tracing',
      Offset(area.left, y),
      size,
      0,
    ),
    SheetText('Name:', Offset(nameLeft, y), size, 0),
    if (name != null && name.isNotEmpty && sheetTextPrintable(name))
      SheetText(name, Offset(nameLeft + 48, y), size, 0),
    SheetLine(
      [Offset(nameLeft + 44, y + 3), Offset(area.right - 0.3, y + 3)],
      0.6,
      0.4,
    ),
    if (pageCount > 1)
      SheetText(
        '${page + 1} / $pageCount',
        Offset(area.right - 30, area.bottom - 3),
        9,
        0.5,
      ),
  ];
}

double _rowY(double rowTop, double s, double ny) =>
    rowTop + (ny - SheetMetrics.rowTopY) * s;

List<SheetMark> _guides(
  Rect area,
  double rowTop,
  double s, {
  required bool midline,
}) {
  // Round caps reach half a line width past the ends.
  List<Offset> across(double ny, double width) => [
    Offset(area.left + width / 2, _rowY(rowTop, s, ny)),
    Offset(area.right - width / 2, _rowY(rowTop, s, ny)),
  ];
  final midDash = s * 0.04;
  return [
    SheetLine(across(SheetMetrics.capY, 0.6), 0.6, 0.65),
    if (midline)
      for (final d in _dashes(across(SheetMetrics.midY, 0.6), midDash, midDash))
        SheetLine(d, 0.6, 0.7),
    SheetLine(across(SheetMetrics.baseY, 1.2), 1.2, 0.35),
  ];
}

List<SheetMark> _row(StrokeSet set, Rect area, double rowTop, double s) {
  final all = [for (final st in set.strokes) ...st.points];
  if (all.isEmpty) return const [];
  final minX = all.map((p) => p.dx).reduce(math.min);
  final maxX = all.map((p) => p.dx).reduce(math.max);
  final minY = all.map((p) => p.dy).reduce(math.min);
  final maxY = all.map((p) => p.dy).reduce(math.max);
  // Narrow glyphs (1, l, I) still get a fair slot.
  final w = math.max(maxX - minX, 0.25) * s;
  final gap = s * 0.22;
  // Room on the left for the model's direction arrow.
  final left = area.left + s * 0.1;
  final room = area.right - left;
  final count = math.max(1, ((room + gap) / (w + gap)).floor());
  final slot = room / count;
  final ordered = [...set.strokes]..sort((a, b) => a.order.compareTo(b.order));
  final marks = <SheetMark>[];
  // The last slot stays empty to write alone once there are three or more.
  final traced = count >= 3 ? count - 1 : count;
  for (var c = 0; c < traced; c++) {
    final centre = left + slot * (c + 0.5);
    final dx = centre - (minX + maxX) / 2 * s;
    Offset map(Offset p) => Offset(dx + p.dx * s, _rowY(rowTop, s, p.dy));
    final model = c == 0;
    // Model 0.15; then fades from 0.45 to 0.82.
    final gray = model
        ? 0.15
        : 0.45 + (traced <= 2 ? 0 : (c - 1) / (traced - 2)) * 0.37;
    final width = s * (model ? 0.03 : 0.024);
    for (final st in ordered) {
      final pts = [for (final p in st.points) map(p)];
      if (st.isDot || pts.length < 2) {
        marks.add(SheetDisc(pts.first, s * 0.022, gray));
        continue;
      }
      for (final d in _dashes(pts, s * 0.045, s * 0.035)) {
        marks.add(SheetLine(d, width, gray));
      }
      if (model || st == ordered.first) {
        marks.add(SheetDisc(pts.first, s * (model ? 0.03 : 0.022), gray));
      }
    }
    if (model) {
      final mid = Offset((minX + maxX) / 2, (minY + maxY) / 2);
      marks.addAll(_arrow(ordered, map, map(mid), s));
    }
  }
  return marks;
}

/// A solid arrow beside the start of the first line stroke, on the side
/// away from the middle of the glyph, showing which way to go.
List<SheetMark> _arrow(
  List<Stroke> strokes,
  Offset Function(Offset) map,
  Offset middle,
  double s,
) {
  final first = strokes.where((st) => !st.isDot && st.points.length > 1);
  if (first.isEmpty) return const [];
  final pts = [for (final p in first.first.points) map(p)];
  final length = _length(pts);
  final from = math.min(s * 0.04, length * 0.1);
  final tipAt = math.min(s * 0.22, length * 0.6);
  final start = pts.first;
  final ahead = _pointAt(pts, math.min(s * 0.05, length * 0.3));
  if ((ahead - start).distance == 0) return const [];
  final d0 = (ahead - start) / (ahead - start).distance;
  var side = Offset(-d0.dy, d0.dx);
  final out = start - middle;
  if (side.dx * out.dx + side.dy * out.dy < 0) side = -side;
  final shift = side * (s * 0.075);
  // Follow the stroke, shifted aside, from just past the start dot.
  final path = <Offset>[_pointAt(pts, from) + shift];
  var run = 0.0;
  for (var i = 1; i < pts.length; i++) {
    run += (pts[i] - pts[i - 1]).distance;
    if (run >= tipAt) break;
    if (run > from) path.add(pts[i] + shift);
  }
  final tip = _pointAt(pts, tipAt) + shift;
  final back = _pointAt(pts, math.max(from, tipAt - s * 0.04)) + shift;
  final dir = tip - back;
  if (dir.distance == 0) return const [];
  final u = dir / dir.distance;
  final n = Offset(-u.dy, u.dx);
  final head = s * 0.06;
  final base = tip - u * head;
  // The shaft stops inside the head so the tip stays sharp.
  final shaft = [
    for (final p in path)
      if ((p - tip).distance > head) p,
    base + u * (head * 0.3),
  ];
  return [
    if (shaft.length > 1) SheetLine(shaft, s * 0.016, 0),
    SheetPolygon([tip, base + n * head * 0.55, base - n * head * 0.55], 0),
  ];
}

double _length(List<Offset> pts) {
  var total = 0.0;
  for (var i = 1; i < pts.length; i++) {
    total += (pts[i] - pts[i - 1]).distance;
  }
  return total;
}

Offset _pointAt(List<Offset> pts, double at) {
  var run = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final seg = (pts[i] - pts[i - 1]).distance;
    if (seg > 0 && run + seg >= at) {
      return Offset.lerp(pts[i - 1], pts[i], (at - run) / seg)!;
    }
    run += seg;
  }
  return pts.last;
}

/// Splits a polyline into dashes of [on] separated by gaps of [off],
/// following its corners.
List<List<Offset>> _dashes(List<Offset> pts, double on, double off) {
  final out = <List<Offset>>[];
  var current = <Offset>[pts.first];
  var drawing = true;
  var left = on; // length left in the current dash or gap
  for (var i = 1; i < pts.length; i++) {
    var a = pts[i - 1];
    final b = pts[i];
    var seg = (b - a).distance;
    while (seg > 0) {
      if (seg < left) {
        if (drawing) current.add(b);
        left -= seg;
        seg = 0;
      } else {
        final cut = Offset.lerp(a, b, left / seg)!;
        seg -= left;
        a = cut;
        if (drawing) {
          out.add(current..add(cut));
        } else {
          current = [cut];
        }
        drawing = !drawing;
        left = drawing ? on : off;
      }
    }
  }
  if (drawing && current.length > 1) out.add(current);
  return out;
}
