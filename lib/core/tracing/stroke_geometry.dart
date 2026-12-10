import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// One stroke in canvas space, resampled to even spacing, with cumulative
/// arc length so progress can be tracked as a single number.
class StrokeGeometry {
  StrokeGeometry._(this.points, this.cumulative, {required this.isDot});

  /// Scales a normalised (0..1) [Stroke] to [canvas] and resamples it every
  /// [step] px (docs/TRACING_ENGINE.md: 4 px; 3 px for dense scripts).
  factory StrokeGeometry.fromStroke(
    Stroke stroke,
    Size canvas, {
    double step = 4,
  }) {
    final scaled = [
      for (final p in stroke.points)
        Offset(p.dx * canvas.width, p.dy * canvas.height),
    ];
    if (stroke.isDot || scaled.length < 2) {
      return StrokeGeometry._([scaled.first], [0], isDot: true);
    }
    final pts = <Offset>[scaled.first];
    final cum = <double>[0];
    var carried = 0.0; // distance since the last emitted sample
    var total = 0.0;
    for (var i = 1; i < scaled.length; i++) {
      final a = scaled[i - 1];
      final b = scaled[i];
      final seg = (b - a).distance;
      var at = step - carried;
      while (at <= seg) {
        pts.add(Offset.lerp(a, b, at / seg)!);
        cum.add(total + at);
        at += step;
      }
      carried = seg - (at - step);
      total += seg;
    }
    if (total - cum.last > 1e-6) {
      pts.add(scaled.last);
      cum.add(total);
    }
    return StrokeGeometry._(pts, cum, isDot: false);
  }

  final List<Offset> points;

  /// Arc length from the start to each point; `cumulative.first == 0`.
  final List<double> cumulative;
  final bool isDot;

  double get length => cumulative.last;
  Offset get start => points.first;
  Offset get end => points.last;

  /// Point at arc length [s] (clamped to the stroke).
  Offset pointAt(double s) {
    if (points.length == 1) return points.first;
    final t = s.clamp(0, length).toDouble();
    var lo = 0;
    var hi = points.length - 1;
    while (hi - lo > 1) {
      final mid = (lo + hi) >> 1;
      if (cumulative[mid] <= t) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final span = cumulative[hi] - cumulative[lo];
    if (span <= 0) return points[lo];
    return Offset.lerp(points[lo], points[hi], (t - cumulative[lo]) / span)!;
  }

  /// The path from the start up to arc length [s] (for partial drawing).
  List<Offset> pointsUpTo(double s) {
    if (points.length == 1) return [points.first];
    final t = s.clamp(0, length).toDouble();
    final out = <Offset>[];
    for (var i = 0; i < points.length && cumulative[i] <= t; i++) {
      out.add(points[i]);
    }
    if (out.isEmpty || cumulative[out.length - 1] < t) out.add(pointAt(t));
    return out;
  }

  /// Total path length, for tests and animation timing.
  static double polylineLength(List<Offset> pts) {
    var sum = 0.0;
    for (var i = 1; i < pts.length; i++) {
      sum += math.sqrt((pts[i] - pts[i - 1]).distanceSquared);
    }
    return sum;
  }
}
