import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

/// The idle hint (FR-TRC-04): after the child has paused, a hand shows the
/// stroke to do next, walking from where they stopped to the end of the
/// stroke, pausing, and repeating until they touch the canvas again.
class TraceHint {
  const TraceHint._();

  /// Seconds the hand takes to walk the rest of a stroke.
  static const travelSeconds = 1.6;

  /// Seconds it rests at the end before starting over.
  static const pauseSeconds = 0.6;

  static const double cycleSeconds = travelSeconds + pauseSeconds;

  /// Where the hand is [seconds] after the hint appeared, for stroke [g] of
  /// which [fromArc] px are already done.
  static Offset handAt(StrokeGeometry g, double fromArc, double seconds) {
    if (g.isDot) return g.start;
    final into = seconds % cycleSeconds;
    final t = (into / travelSeconds).clamp(0.0, 1.0);
    // Ease in and out so the hand looks like it is being guided, not slid.
    final eased = t * t * (3 - 2 * t);
    final from = fromArc.clamp(0, g.length).toDouble();
    return g.pointAt(from + (g.length - from) * eased);
  }
}
