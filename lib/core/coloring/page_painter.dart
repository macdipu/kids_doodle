import 'dart:typed_data';
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';

/// Draws a coloring page: fills, region edges, then the outline on top.
/// Shared by the on-screen painter and the thumbnail renderer so a saved
/// preview always matches what the child saw.
void paintColoringPage(
  Canvas canvas,
  Size size,
  PageGeometry geometry,
  ColoringDocument document,
) {
  final fit = geometry.fit(size);
  canvas
    ..save()
    ..translate(fit.offset.dx, fit.offset.dy)
    ..scale(fit.scale);

  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 3
    ..color = const Color(0xFF9E9E9E);
  for (final r in geometry.regions) {
    final color = switch (document.fills[r.id]) {
      SolidFill(:final color) => color,
      null => const Color(0xFFFFFFFF),
    };
    canvas
      ..drawPath(r.path, Paint()..color = color)
      ..drawPath(r.path, edge);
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
