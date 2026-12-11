// Does every stroke point lie on the glyph of its coloring page? The rule
// of test/tool/uppercase_fit_test.dart (ADR-058), for the stroke editor
// (FR-TRC-11, ADR-068): a point is on the glyph when it is inside a glyph
// region and not inside a counter, or within [slack] page px of such a
// spot (16 directions); at least 90 % of points should be [margin] px or
// more inside (all 16 directions at half and full margin on the glyph).
import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// Page px a point may lie off the glyph (uppercase_fit_test).
const defaultSlack = 16.0;

/// Page px from the edge that counts as well inside (uppercase_fit_test).
const defaultMargin = 15.0;

/// Share of points that must be well inside.
const deepShare = 0.9;

/// Region labels that are the glyph itself; other labels (ground, objects
/// around the letter) are not. Counters are holes cut out of it.
const glyphLabels = {'letter', 'digit'};
const counterLabel = 'counter';

/// The glyph of a coloring page: its letter (or digit) regions less its
/// counters, parsed by the app's SVG path parser.
class Glyph {
  Glyph(this.ink, this.counters, this.body);

  /// The glyph regions of [page]: those labelled `letter` or `digit`, or
  /// the first region when none is (a shape page). [body] is the first
  /// such region's box (the letter body; Q's tail is a second region).
  factory Glyph.fromPage(ColoringPage page) {
    var ink = [
      for (final r in page.regions)
        if (glyphLabels.contains(r.label)) r,
    ];
    if (ink.isEmpty && page.regions.isNotEmpty) ink = [page.regions.first];
    final paths = [for (final r in ink) parseSvgPath(r.path)];
    return Glyph(paths, [
      for (final r in page.regions)
        if (r.label == counterLabel) parseSvgPath(r.path),
    ], paths.isEmpty ? Rect.zero : paths.first.getBounds());
  }

  final List<Path> ink;
  final List<Path> counters;
  final Rect body;

  /// Box around every glyph region.
  Rect get bounds => ink.isEmpty
      ? Rect.zero
      : ink.map((p) => p.getBounds()).reduce((a, b) => a.expandToInclude(b));

  bool on(Offset p) =>
      ink.any((r) => r.contains(p)) && !counters.any((r) => r.contains(p));

  bool near(Offset p, double r) => [
    for (var k = 0; k < 16; k++) p + Offset.fromDirection(k * math.pi / 8, r),
  ].any(on);

  bool deep(Offset p, double r) =>
      on(p) &&
      [
        for (final f in [0.5, 1.0])
          for (var k = 0; k < 16; k++)
            p + Offset.fromDirection(k * math.pi / 8, r * f),
      ].every(on);
}

/// How the stroke square (0–1) sits on the page: page = offset + unit ×
/// scale, the same scale on both axes.
class GlyphFrame {
  const GlyphFrame(this.scale, this.offset);

  /// The uppercase rule (ADR-058): [body], inset [inset] px at top and
  /// bottom, becomes [top]–[base] on the stroke square, centred at x = 0.5.
  factory GlyphFrame.glyphBox(
    Rect body, {
    double inset = 55,
    double top = 0.1,
    double base = 0.85,
  }) {
    final s = (body.height - 2 * inset) / (base - top);
    return GlyphFrame(
      s,
      Offset(body.center.dx - 0.5 * s, body.top + inset - top * s),
    );
  }

  /// The strokes' own box ([strokes], 0–1 units) scaled to fit inside
  /// [glyph] inset [inset] px on every side, and centred on it. Suits sets
  /// generated together with their page, whose glyph is the strokes drawn
  /// thick (lowercase: half a line is 52 px; a digit: 54 px).
  factory GlyphFrame.fitStrokes(Rect glyph, Rect strokes, {double inset = 0}) {
    final byHeight = strokes.height > 0.01
        ? (glyph.height - 2 * inset) / strokes.height
        : double.infinity;
    final byWidth = strokes.width > 0.01
        ? (glyph.width - 2 * inset) / strokes.width
        : double.infinity;
    var s = math.min(byHeight, byWidth);
    if (!s.isFinite || s <= 0) s = glyph.shortestSide;
    return GlyphFrame(s, glyph.center - strokes.center * s);
  }

  /// The unit square stretched over a page [size] wide (no glyph).
  factory GlyphFrame.page(Size size) => GlyphFrame(size.width, Offset.zero);

  final double scale;
  final Offset offset;

  Offset toPage(Offset unit) => offset + unit * scale;

  Offset toUnit(Offset page) => (page - offset) / scale;
}

/// Box around every point of [set] in 0–1 units (zero when empty).
Rect strokeBounds(StrokeSet set) {
  final pts = set.strokes.expand((s) => s.points).toList();
  if (pts.isEmpty) return Rect.zero;
  var r = Rect.fromLTRB(pts.first.dx, pts.first.dy, pts.first.dx, pts.first.dy);
  for (final p in pts) {
    r = r.expandToInclude(Rect.fromLTRB(p.dx, p.dy, p.dx, p.dy));
  }
  return r;
}

/// One point's verdict.
class PointCheck {
  const PointCheck(
    this.stroke,
    this.index, {
    required this.ok,
    required this.deep,
  });

  final int stroke;
  final int index;

  /// On the glyph or within slack of it.
  final bool ok;

  /// Well inside (margin px from every edge).
  final bool deep;
}

class GlyphReport {
  const GlyphReport(this.points);

  final List<PointCheck> points;

  /// Points off the glyph.
  List<PointCheck> get offending => [
    for (final p in points)
      if (!p.ok) p,
  ];

  double get deepRatio =>
      points.isEmpty ? 1 : points.where((p) => p.deep).length / points.length;

  /// Every point on the glyph and nearly every point well inside: what
  /// uppercase_fit_test demands of the capitals.
  bool get passes => offending.isEmpty && deepRatio >= deepShare;

  bool isOk(int stroke, int index) =>
      points.any((p) => p.stroke == stroke && p.index == index && p.ok);
}

/// Every point of [set] checked against [glyph], mapped by [frame].
GlyphReport checkOnGlyph(
  StrokeSet set,
  Glyph glyph,
  GlyphFrame frame, {
  double slack = defaultSlack,
  double margin = defaultMargin,
}) => GlyphReport([
  for (final (si, s) in set.strokes.indexed)
    for (final (pi, q) in s.points.indexed)
      () {
        final p = frame.toPage(q);
        return PointCheck(
          si,
          pi,
          ok: glyph.on(p) || glyph.near(p, slack),
          deep: glyph.deep(p, margin),
        );
      }(),
]);
