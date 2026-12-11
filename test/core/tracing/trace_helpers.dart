import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

const canvas = Size(1000, 1000);

/// Simulated finger samples along [g] every [spacing] px, and at its far
/// end, as a finger goes all the way. [wobble] returns a perpendicular
/// offset in px for sample index i (0 = on the path).
List<Offset> walk(
  StrokeGeometry g, {
  double spacing = 8,
  double Function(int i)? wobble,
  bool reversed = false,
}) {
  final out = <Offset>[];
  final steps = [for (var s = 0.0; s <= g.length + 0.001; s += spacing) s];
  if (g.length - steps.last > 0.5) steps.add(g.length);
  for (final (i, s) in steps.indexed) {
    final at = reversed ? g.length - s : s;
    final p = g.pointAt(at);
    final ahead = g.pointAt((at + 2).clamp(0, g.length));
    final dir = ahead - p;
    final n = dir.distance == 0
        ? Offset.zero
        : Offset(-dir.dy, dir.dx) / dir.distance;
    out.add(p + n * (wobble?.call(i) ?? 0));
  }
  return out;
}
