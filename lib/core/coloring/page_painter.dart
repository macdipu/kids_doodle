import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';

/// Draws a coloring page: fills, brush strokes (clipped to their regions,
/// free paint to the page), region edges, then the outline on top. Shared by
/// the on-screen painter and the thumbnail renderer so a saved preview
/// always matches what the child saw. [live] is a stroke still being drawn.
void paintColoringPage(
  Canvas canvas,
  Size size,
  PageGeometry geometry,
  ColoringDocument document, {
  PaintStroke? live,
}) {
  final fit = geometry.fit(size);
  canvas
    ..save()
    ..translate(fit.offset.dx, fit.offset.dy)
    ..scale(fit.scale);

  for (final r in geometry.regions) {
    paintFill(canvas, r, document.fills[r.id]);
  }

  // Strokes in the order they were drawn, so free paint and brush strokes
  // layer as the child made them. A run of strokes sharing a clip (a region,
  // or the page edge for free paint) shares one save and clip.
  final strokes = [...document.strokes, ?live];
  final shapes = {for (final r in geometry.regions) r.id: r.path};
  final page = Offset.zero & geometry.pageSize;
  var i = 0;
  while (i < strokes.length) {
    final region = strokes[i].regionId;
    var end = i + 1;
    while (end < strokes.length && strokes[end].regionId == region) {
      end++;
    }
    final shape = region == null ? null : shapes[region];
    canvas.save();
    if (shape != null) {
      canvas.clipPath(shape);
    } else {
      canvas.clipRect(page);
    }
    for (final s in strokes.sublist(i, end)) {
      _paintStroke(canvas, s);
    }
    canvas.restore();
    i = end;
  }

  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 3
    ..color = const Color(0xFF9E9E9E);
  for (final r in geometry.regions) {
    canvas.drawPath(r.path, edge);
  }
  canvas
    ..drawPath(
      geometry.outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 6
        ..color = const Color(0xFF212121),
    )
    ..restore();
}

/// Rainbow bands, red to violet.
const rainbowColors = [
  Color(0xFFE53935),
  Color(0xFFFB8C00),
  Color(0xFFFDD835),
  Color(0xFF43A047),
  Color(0xFF1E88E5),
  Color(0xFF3949AB),
  Color(0xFF8E24AA),
];

/// Paints [region] with [fill] (white when unfilled), in page units. Also
/// used for the ripple, which shows the old fill shrinking away.
void paintFill(Canvas canvas, RegionShape region, Fill? fill) {
  switch (fill) {
    case null:
      canvas.drawPath(region.path, Paint()..color = const Color(0xFFFFFFFF));
    case SolidFill(:final color):
      canvas.drawPath(region.path, Paint()..color = color);
    case RainbowFill():
      final b = region.bounds;
      // Hard bands, not a blur: each colour is clearly there.
      final stops = <double>[];
      final colors = <Color>[];
      for (var i = 0; i < rainbowColors.length; i++) {
        stops.addAll([
          i / rainbowColors.length,
          (i + 1) / rainbowColors.length,
        ]);
        colors.addAll([rainbowColors[i], rainbowColors[i]]);
      }
      canvas.drawPath(
        region.path,
        Paint()
          ..shader = Gradient.linear(
            b.centerLeft,
            b.centerRight,
            colors,
            stops,
          ),
      );
    case GlitterFill(:final color, :final seed):
      canvas
        ..drawPath(region.path, Paint()..color = color)
        ..save()
        ..clipPath(region.path);
      final b = region.bounds;
      final rng = math.Random(seed);
      // About one sparkle per 30 × 30 page units, 12 to 400 of them.
      final count = (b.width * b.height / 900).clamp(12, 400).round();
      final side = b.shortestSide.clamp(40.0, 400.0);
      for (var i = 0; i < count; i++) {
        final at = Offset(
          b.left + rng.nextDouble() * b.width,
          b.top + rng.nextDouble() * b.height,
        );
        final r = side * (0.01 + rng.nextDouble() * 0.02);
        final sparkle = Paint()
          ..color = rng.nextBool()
              ? const Color(0xEEFFFFFF)
              : const Color(0xCCFFF59D);
        if (rng.nextInt(3) == 0) {
          // A four-point star.
          final star = Path()
            ..moveTo(at.dx, at.dy - r * 2)
            ..lineTo(at.dx + r * 0.5, at.dy - r * 0.5)
            ..lineTo(at.dx + r * 2, at.dy)
            ..lineTo(at.dx + r * 0.5, at.dy + r * 0.5)
            ..lineTo(at.dx, at.dy + r * 2)
            ..lineTo(at.dx - r * 0.5, at.dy + r * 0.5)
            ..lineTo(at.dx - r * 2, at.dy)
            ..lineTo(at.dx - r * 0.5, at.dy - r * 0.5)
            ..close();
          canvas.drawPath(star, sparkle);
        } else {
          canvas.drawCircle(at, r, sparkle);
        }
      }
      canvas.restore();
  }
}

void _paintStroke(Canvas canvas, PaintStroke s) {
  final paint = Paint()
    ..color = s.color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = s.width;
  if (s.points.length == 1) {
    // A dab: a round dot.
    canvas.drawCircle(
      s.points.single,
      s.width / 2,
      paint..style = PaintingStyle.fill,
    );
    return;
  }
  final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
  for (final p in s.points.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  canvas.drawPath(path, paint);
}

/// Renders the page to a square PNG of [size] px (default 256, a gallery
/// thumbnail).
Future<Uint8List> renderPagePng(
  PageGeometry geometry,
  ColoringDocument document, {
  int size = 256,
}) async {
  final canvasSize = Size(size.toDouble(), size.toDouble());
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      Offset.zero & canvasSize,
      Paint()..color = const Color(0xFFFFFFFF),
    );
  paintColoringPage(canvas, canvasSize, geometry, document);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  try {
    final data = await image.toByteData(format: ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}
