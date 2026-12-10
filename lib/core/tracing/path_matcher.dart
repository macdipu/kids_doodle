import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

class PathHit {
  const PathHit(this.point, this.arcLen, this.distance);

  /// Closest point on the stroke.
  final Offset point;

  /// Arc length of [point] from the stroke start.
  final double arcLen;

  /// Distance from the query point to [point].
  final double distance;
}

/// Finds the nearest point on a stroke, only at or ahead of the child's
/// progress and within a window, so the finger cannot jump backwards or skip
/// across a crossing stroke.
class PathMatcher {
  const PathMatcher();

  PathHit nearest(
    StrokeGeometry g,
    Offset p, {
    required double from,
    required double window,
  }) {
    if (g.points.length == 1) {
      return PathHit(g.start, 0, (p - g.start).distance);
    }
    final lo = from;
    final hi = from + window;
    PathHit? best;
    for (var i = 1; i < g.points.length; i++) {
      if (g.cumulative[i] < lo) continue;
      if (g.cumulative[i - 1] > hi) break;
      final a = g.points[i - 1];
      final b = g.points[i];
      final ab = b - a;
      final len2 = ab.distanceSquared;
      var t = len2 == 0
          ? 0.0
          : ((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2;
      t = t.clamp(0, 1).toDouble();
      var arc =
          g.cumulative[i - 1] + (g.cumulative[i] - g.cumulative[i - 1]) * t;
      if (arc < lo) {
        arc = lo;
        t =
            (lo - g.cumulative[i - 1]) /
            (g.cumulative[i] - g.cumulative[i - 1]);
      }
      final q = a + ab * t;
      final d = (p - q).distance;
      if (best == null || d < best.distance) best = PathHit(q, arc, d);
    }
    return best ?? PathHit(g.end, g.length, (p - g.end).distance);
  }
}
