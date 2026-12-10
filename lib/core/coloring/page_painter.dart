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
    final color = switch (document.fills[r.id]) {
      SolidFill(:final color) => color,
      null => const Color(0xFFFFFFFF),
    };
    canvas.drawPath(r.path, Paint()..color = color);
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
