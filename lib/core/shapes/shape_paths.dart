import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

/// Fill colour for each shape the shape sorter uses.
const shapeColors = <String, Color>{
  'circle': Color(0xFFE53935),
  'square': Color(0xFF1E88E5),
  'triangle': Color(0xFF43A047),
  'star': Color(0xFFFDD835),
  'heart': Color(0xFFEC407A),
  'diamond': Color(0xFF8E24AA),
};

/// Outline of a named shape that fits inside [r], rotated by [rotation]
/// radians about its centre. Unknown names draw as a circle.
Path shapePath(String name, Rect r, {double rotation = 0}) {
  final c = r.center;
  final h = r.shortestSide / 2;
  final path = switch (name) {
    'square' =>
      Path()..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: h * 1.7, height: h * 1.7),
          Radius.circular(h * 0.12),
        ),
      ),
    'triangle' =>
      Path()
        ..moveTo(c.dx, c.dy - h)
        ..lineTo(c.dx + h * 0.95, c.dy + h * 0.8)
        ..lineTo(c.dx - h * 0.95, c.dy + h * 0.8)
        ..close(),
    'diamond' =>
      Path()
        ..moveTo(c.dx, c.dy - h)
        ..lineTo(c.dx + h * 0.75, c.dy)
        ..lineTo(c.dx, c.dy + h)
        ..lineTo(c.dx - h * 0.75, c.dy)
        ..close(),
    'star' => _star(c, h),
    'heart' => _heart(c, h),
    _ => Path()..addOval(Rect.fromCircle(center: c, radius: h * 0.92)),
  };
  if (rotation == 0) return path;
  // Rotation about c as a column-major 4x4: p' = R(p - c) + c.
  final cs = cos(rotation);
  final sn = sin(rotation);
  final m = Float64List(16)
    ..[0] = cs
    ..[1] = sn
    ..[4] = -sn
    ..[5] = cs
    ..[10] = 1
    ..[12] = c.dx - cs * c.dx + sn * c.dy
    ..[13] = c.dy - sn * c.dx - cs * c.dy
    ..[15] = 1;
  return path.transform(m);
}

Path _star(Offset c, double r) {
  final p = Path();
  for (var i = 0; i < 10; i++) {
    final radius = i.isEven ? r : r * 0.45;
    final a = -pi / 2 + i * pi / 5;
    final pt = Offset(c.dx + radius * cos(a), c.dy + radius * sin(a));
    i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
  }
  return p..close();
}

Path _heart(Offset c, double r) {
  final top = c.dy - r * 0.55;
  return Path()
    ..moveTo(c.dx, c.dy + r * 0.9)
    ..cubicTo(
      c.dx - r * 1.3,
      c.dy + r * 0.1,
      c.dx - r * 1.0,
      top - r * 0.5,
      c.dx,
      top + r * 0.1,
    )
    ..cubicTo(
      c.dx + r * 1.0,
      top - r * 0.5,
      c.dx + r * 1.3,
      c.dy + r * 0.1,
      c.dx,
      c.dy + r * 0.9,
    )
    ..close();
}
