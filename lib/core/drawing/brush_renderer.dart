import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/drawing/drawing_session.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';

/// Draws a drawing's background and strokes with `dart:ui` only, so the same
/// code serves the screen, the saved thumbnail and the parent's export.
/// Every random detail (glitter, chalk) comes from the stroke's seed, so a
/// redraw looks exactly like the first time. With [texture] false the chalk
/// dust, crayon grain and glitter sparkles are left out: a cheap, small
/// preview (ADR-064) where those specks would hardly show anyway.
void paintDrawing(
  Canvas canvas,
  Size size,
  String background,
  Iterable<DrawStroke> strokes, {
  bool texture = true,
}) {
  paintDrawingBackground(canvas, size, background);
  for (final s in strokes) {
    paintStroke(canvas, size, s, texture: texture);
  }
}

/// Paints a drawing of [aspect] fitted (centred, undistorted) into a box of
/// [size], filling the margin left around it from the background
/// (ADR-066): the gallery thumbnail is square whatever the drawing's shape.
/// [paintInside] paints the drawing itself into the given rect.
void paintLetterboxed(
  Canvas canvas,
  Size size,
  double aspect,
  String background,
  void Function(Rect inside) paintInside,
) {
  final fit = fitDrawingCanvas(aspect, size);
  final inside = Rect.fromCenter(
    center: size.center(Offset.zero),
    width: fit.width,
    height: fit.height,
  );
  if (inside.width < size.width - 0.5) {
    // Bands left and right: the drawing has the full height, so the whole
    // background lines up with it.
    paintDrawingBackground(canvas, size, background);
  } else if (inside.height < size.height - 0.5) {
    // Bands above and below: the background's top and bottom colours.
    final (top, bottom) = _edgeColors(background);
    canvas
      ..drawRect(
        Rect.fromLTRB(0, 0, size.width, inside.top),
        Paint()..color = top,
      )
      ..drawRect(
        Rect.fromLTRB(0, inside.bottom, size.width, size.height),
        Paint()..color = bottom,
      );
  }
  canvas
    ..save()
    ..clipRect(inside);
  paintInside(inside);
  canvas.restore();
}

/// Colours at the top and bottom edge of a background.
(Color, Color) _edgeColors(String id) => switch (id) {
  'cream' => (const Color(0xFFFFF8E1), const Color(0xFFFFF8E1)),
  'sky' => (const Color(0xFF4FC3F7), const Color(0xFFE1F5FE)),
  'grass' => (const Color(0xFFB3E5FC), const Color(0xFF81C784)),
  'night' => (const Color(0xFF1A237E), const Color(0xFF4527A0)),
  'sand' => (const Color(0xFFFFE0B2), const Color(0xFFFFE0B2)),
  _ => (const Color(0xFFFFFFFF), const Color(0xFFFFFFFF)),
};

void paintDrawingBackground(Canvas canvas, Size size, String id) {
  final rect = Offset.zero & size;
  Paint gradient(List<Color> colors) =>
      Paint()
        ..shader = Gradient.linear(rect.topCenter, rect.bottomCenter, colors);
  switch (id) {
    case 'cream':
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFFF8E1));
    case 'sky':
      canvas.drawRect(
        rect,
        gradient(const [Color(0xFF4FC3F7), Color(0xFFE1F5FE)]),
      );
    case 'grass':
      canvas
        ..drawRect(rect, Paint()..color = const Color(0xFFB3E5FC))
        ..drawRect(
          Rect.fromLTWH(0, size.height * 0.62, size.width, size.height * 0.38),
          Paint()..color = const Color(0xFF81C784),
        );
    case 'night':
      canvas.drawRect(
        rect,
        gradient(const [Color(0xFF1A237E), Color(0xFF4527A0)]),
      );
      final rng = Random(7);
      final star = Paint()..color = const Color(0xCCFFFFFF);
      for (var i = 0; i < 40; i++) {
        canvas.drawCircle(
          Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
          size.shortestSide * (0.002 + rng.nextDouble() * 0.003),
          star,
        );
      }
    case 'sand':
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFFE0B2));
      final rng = Random(3);
      final dot = Paint()..color = const Color(0x33A1887F);
      for (var i = 0; i < 60; i++) {
        canvas.drawCircle(
          Offset(rng.nextDouble() * size.width, rng.nextDouble() * size.height),
          size.shortestSide * 0.004,
          dot,
        );
      }
    default: // white
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
  }
}

/// Paints one stroke, and its reflection when mirror mode was on.
void paintStroke(
  Canvas canvas,
  Size size,
  DrawStroke s, {
  bool texture = true,
}) {
  _paint(canvas, size, s, mirrored: false, texture: texture);
  if (s.mirror) _paint(canvas, size, s, mirrored: true, texture: texture);
}

void _paint(
  Canvas canvas,
  Size size,
  DrawStroke s, {
  required bool mirrored,
  required bool texture,
}) {
  if (s.points.isEmpty) return;
  final pts = [
    for (final p in s.points) (mirrored ? mirrorPoint(p) : p) * size.width,
  ];
  // Points and widths are fractions of the canvas width (ADR-066).
  final w = s.width * size.width;
  final color = Color(s.color);
  final rng = Random(s.seed);
  // Stylus pressure thins or thickens the line (FR-DRW-06).
  final pressure = s.pressures;

  switch (s.brush) {
    case BrushType.marker:
      _line(
        canvas,
        pts,
        pressure,
        _stroke(color.withValues(alpha: 0.7), w * 1.2, cap: StrokeCap.square),
      );
    case BrushType.paint:
      _line(
        canvas,
        pts,
        pressure,
        _stroke(color, w * 1.1)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.15),
      );
    case BrushType.chalk:
      _line(
        canvas,
        pts,
        pressure,
        // Without its dust the line stands in for it, a little stronger.
        _stroke(color.withValues(alpha: texture ? 0.35 : 0.6), w * 0.9),
      );
      if (!texture) return;
      final dust = Paint()..color = color.withValues(alpha: 0.75);
      for (final p in _resample(pts, max(1, w * 0.25))) {
        for (var i = 0; i < 3; i++) {
          canvas.drawCircle(_jitter(p, w * 0.5, rng), w * 0.07, dust);
        }
      }
    case BrushType.rainbow:
      _rainbow(canvas, pts, w, size.width);
    case BrushType.glitter:
      _line(canvas, pts, pressure, _stroke(color.withValues(alpha: 0.45), w));
      if (!texture) return;
      const sparkle = [
        Color(0xFFFFFFFF),
        Color(0xFFFFD54F),
        Color(0xFFF48FB1),
        Color(0xFF80DEEA),
      ];
      for (final p in _resample(pts, max(1, w * 0.6))) {
        for (var i = 0; i < 2; i++) {
          canvas.drawCircle(
            _jitter(p, w * 0.6, rng),
            w * (0.05 + rng.nextDouble() * 0.08),
            Paint()..color = sparkle[rng.nextInt(sparkle.length)],
          );
        }
      }
    case BrushType.neon:
      final core = Color.lerp(color, const Color(0xFFFFFFFF), 0.8)!;
      _line(
        canvas,
        pts,
        pressure,
        _stroke(color.withValues(alpha: 0.6), w * 2.2)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.8),
      );
      _line(canvas, pts, pressure, _stroke(color, w * 1.1));
      _line(canvas, pts, pressure, _stroke(core, w * 0.4));
    case BrushType.stamp:
      final fill = Paint()..color = color;
      final stampSize = w * 2.2;
      for (final p in _resample(pts, stampSize * 0.9)) {
        canvas.drawPath(
          shapePath(
            s.shape ?? 'star',
            Rect.fromCenter(center: p, width: stampSize, height: stampSize),
          ),
          fill,
        );
      }
    case BrushType.crayon:
    case BrushType.sticker:
      _line(canvas, pts, pressure, _stroke(color.withValues(alpha: 0.9), w));
      if (!texture) return;
      // Waxy grain: pale specks across the line.
      final grain = Paint()..color = const Color(0x55FFFFFF);
      for (final p in _resample(pts, max(1, w * 0.4))) {
        canvas.drawCircle(_jitter(p, w * 0.45, rng), w * 0.09, grain);
      }
  }
}

Paint _stroke(Color c, double width, {StrokeCap cap = StrokeCap.round}) =>
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = cap
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width
      ..isAntiAlias = true
      ..color = c;

/// How much a stylus pressure (0..1) scales the line width.
double _pressureScale(double pressure) => 0.4 + 0.9 * pressure;

/// Draws the polyline smoothly; a single point becomes a dot. With pressure
/// the line is drawn segment by segment so its width can change.
void _line(
  Canvas canvas,
  List<Offset> pts,
  List<double>? pressures,
  Paint paint,
) {
  if (pts.length == 1) {
    canvas.drawCircle(
      pts.first,
      paint.strokeWidth / 2,
      Paint()
        ..color = paint.color
        ..maskFilter = paint.maskFilter,
    );
    return;
  }
  if (pressures != null) {
    for (var i = 1; i < pts.length; i++) {
      canvas.drawLine(
        pts[i - 1],
        pts[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = paint.strokeCap
          ..color = paint.color
          ..maskFilter = paint.maskFilter
          ..strokeWidth = paint.strokeWidth * _pressureScale(pressures[i]),
      );
    }
    return;
  }
  final path = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (var i = 1; i < pts.length - 1; i++) {
    final mid = Offset.lerp(pts[i], pts[i + 1], 0.5)!;
    path.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
  }
  path.lineTo(pts.last.dx, pts.last.dy);
  canvas.drawPath(path, paint);
}

void _rainbow(Canvas canvas, List<Offset> pts, double w, double width) {
  if (pts.length == 1) {
    canvas.drawCircle(pts.first, w / 2, Paint()..color = _hsv(0));
    return;
  }
  var length = 0.0;
  for (var i = 1; i < pts.length; i++) {
    length += (pts[i] - pts[i - 1]).distance;
    // One full colour cycle per quarter of the canvas width.
    final hue = (length / (width * 0.25) * 360) % 360;
    canvas.drawLine(pts[i - 1], pts[i], _stroke(_hsv(hue), w));
  }
}

/// Fully bright colour at [hue] degrees (saturation 0.85).
Color _hsv(double hue) {
  const s = 0.85;
  final h = (hue % 360) / 60;
  final x = 1 - ((h % 2) - 1).abs();
  final (r, g, b) = switch (h.floor()) {
    0 => (1.0, x, 0.0),
    1 => (x, 1.0, 0.0),
    2 => (0.0, 1.0, x),
    3 => (0.0, x, 1.0),
    4 => (x, 0.0, 1.0),
    _ => (1.0, 0.0, x),
  };
  int c(double v) => ((v * s + (1 - s)) * 255).round();
  return Color.fromARGB(255, c(r), c(g), c(b));
}

/// Points along the polyline every [spacing] px, starting at the first.
List<Offset> _resample(List<Offset> pts, double spacing) {
  final out = [pts.first];
  var carry = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1];
    final b = pts[i];
    final seg = (b - a).distance;
    if (seg == 0) continue;
    var d = spacing - carry;
    while (d <= seg) {
      out.add(Offset.lerp(a, b, d / seg)!);
      d += spacing;
    }
    carry = seg - (d - spacing);
  }
  return out;
}

Offset _jitter(Offset p, double radius, Random rng) {
  final a = rng.nextDouble() * 2 * pi;
  final r = sqrt(rng.nextDouble()) * radius;
  return p + Offset(cos(a) * r, sin(a) * r);
}

/// Whole-pixel size of a drawing of [aspect] whose longer side is [longSide].
(int, int) drawingPixelSize(double aspect, int longSide) => aspect >= 1
    ? (longSide, max(1, (longSide / aspect).round()))
    : (max(1, (longSide * aspect).round()), longSide);

/// Renders a drawing to a PNG of its own aspect, [size] px on the longer
/// side, from its vector data with every texture speck (the parent's
/// export, FR-PAR-05; ADR-066). The autosaved gallery thumbnail comes from
/// `DrawingThumbnailer` instead (ADR-064).
Future<Uint8List> renderDrawingPng(
  DrawingDocument document, {
  int size = 256,
}) async {
  final (width, height) = drawingPixelSize(document.aspect, size);
  final recorder = PictureRecorder();
  paintDrawing(
    Canvas(recorder),
    Size(width.toDouble(), height.toDouble()),
    document.background,
    document.strokes,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final data = await image.toByteData(format: ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}
