import 'dart:ui';

import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';

/// Simulated finger samples along [g] every [spacing] px, ending exactly on
/// the stroke's last point (a copy of the helper in
/// test/core/tracing/trace_helpers.dart: web builds cannot import files
/// outside the package's lib and test entry folder).
List<Offset> walk(StrokeGeometry g, {double spacing = 8}) => [
  for (var s = 0.0; s < g.length; s += spacing) g.pointAt(s),
  g.pointAt(g.length),
];
