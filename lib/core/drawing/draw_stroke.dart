import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/enums.dart';

/// The 8 brushes of the drawing pad (FR-DRW-01). The `sticker` value of
/// [BrushType] is for coloring pages, not here.
const drawingBrushes = <BrushType>[
  BrushType.crayon,
  BrushType.marker,
  BrushType.paint,
  BrushType.chalk,
  BrushType.rainbow,
  BrushType.glitter,
  BrushType.neon,
  BrushType.stamp,
];

/// Backgrounds a child can switch between without losing strokes (FR-DRW-04).
const drawingBackgrounds = <String>[
  'white',
  'cream',
  'sky',
  'grass',
  'night',
  'sand',
];

/// Narrowest and widest canvas a drawing may have, as width / height
/// (ADR-066). On a wider or taller space the canvas is fitted with a margin.
const minDrawingAspect = 0.5;
const maxDrawingAspect = 2.0;

/// [aspect] limited to the allowed range; 1 (square) if it is not a usable
/// number.
double clampDrawingAspect(double aspect) => aspect.isFinite && aspect > 0
    ? aspect.clamp(minDrawingAspect, maxDrawingAspect)
    : 1;

/// The size of a canvas of [aspect] (width / height) fitted inside [area],
/// as large as possible without distortion ("contain").
Size fitDrawingCanvas(double aspect, Size area) {
  if (area.width <= 0 || area.height <= 0) return Size.zero;
  return area.width / area.height > aspect
      ? Size(area.height * aspect, area.height)
      : Size(area.width, area.width / aspect);
}

/// One finger-down to finger-up line. Coordinates are fractions of the
/// canvas WIDTH: x runs 0..1 and y 0..1/aspect (ADR-066), and [width] is a
/// fraction of the canvas width, so a drawing looks the same at any size and
/// on any screen. On a square canvas (aspect 1, every drawing made before
/// ADR-066) both axes run 0..1.
class DrawStroke {
  const DrawStroke({
    required this.brush,
    required this.color,
    required this.width,
    required this.points,
    required this.times,
    required this.seed,
    this.shape,
    this.mirror = false,
    this.pressures,
  }) : assert(points.length == times.length, 'one time per point');

  final BrushType brush;

  /// ARGB.
  final int color;
  final double width;
  final List<Offset> points;

  /// Milliseconds since the drawing began, one per point (for replay).
  final List<int> times;

  /// Fixes the random texture (glitter, chalk) so a redraw matches.
  final int seed;

  /// Stamp brush only: the shape name (circle, star, ...).
  final String? shape;

  /// Also draw the reflection across the vertical centre (FR-DRW-02).
  final bool mirror;

  /// Per point, 0..1, when a stylus reported pressure (FR-DRW-06).
  final List<double>? pressures;

  int get startMs => times.first;
  int get endMs => times.last;

  DrawStroke copyWith({
    List<Offset>? points,
    List<int>? times,
    List<double>? pressures,
  }) => DrawStroke(
    brush: brush,
    color: color,
    width: width,
    points: points ?? this.points,
    times: times ?? this.times,
    seed: seed,
    shape: shape,
    mirror: mirror,
    pressures: pressures ?? this.pressures,
  );

  Map<String, dynamic> toJson() => {
    'brush': brush.name,
    'color': color,
    'width': _r(width),
    'seed': seed,
    if (shape != null) 'shape': shape,
    if (mirror) 'mirror': true,
    // Flattened x,y pairs, 4 decimals: small enough to store many strokes.
    'p': [
      for (final p in points) ...[_r(p.dx), _r(p.dy)],
    ],
    't': times,
    if (pressures != null) 'f': [for (final f in pressures!) _r(f)],
  };

  /// Null if the stroke cannot be read (it is then skipped on load).
  static DrawStroke? tryFromJson(Object? json) {
    try {
      final m = json! as Map<String, dynamic>;
      final brush = BrushType.values.asNameMap()[m['brush']];
      final flat = (m['p'] as List).cast<num>();
      final times = (m['t'] as List).cast<int>();
      if (brush == null ||
          flat.length.isOdd ||
          flat.length ~/ 2 != times.length) {
        return null;
      }
      if (times.isEmpty) return null;
      final f = (m['f'] as List?)?.cast<num>();
      return DrawStroke(
        brush: brush,
        color: m['color'] as int,
        width: (m['width'] as num).toDouble(),
        seed: (m['seed'] as int?) ?? 0,
        shape: m['shape'] as String?,
        mirror: m['mirror'] == true,
        points: [
          for (var i = 0; i < flat.length; i += 2)
            Offset(flat[i].toDouble(), flat[i + 1].toDouble()),
        ],
        times: times,
        pressures: f == null || f.length != times.length
            ? null
            : [for (final v in f) v.toDouble()],
      );
    } on Object {
      return null;
    }
  }

  static double _r(double v) => (v * 10000).roundToDouble() / 10000;
}

/// What the child made: a background and the strokes drawn over it, on a
/// canvas of [aspect] (width / height).
class DrawingDocument {
  const DrawingDocument({
    this.background = 'white',
    this.strokes = const [],
    this.aspect = 1,
  });

  /// Reads a saved drawing. Strokes it cannot read are dropped, an unknown
  /// background becomes white and a drawing saved before ADR-066 (version
  /// 1, no `aspect`) is square, so an old or damaged file still opens.
  factory DrawingDocument.fromJson(Map<String, dynamic> json) {
    final bg = json['background'];
    final aspect = json['aspect'];
    return DrawingDocument(
      background: drawingBackgrounds.contains(bg) ? bg! as String : 'white',
      aspect: aspect is num ? clampDrawingAspect(aspect.toDouble()) : 1,
      strokes: [
        for (final s in (json['strokes'] as List?) ?? const [])
          ?DrawStroke.tryFromJson(s),
      ],
    );
  }

  /// Version 2 added [aspect] (ADR-066); version 1 drawings are square.
  static const version = 2;

  final String background;
  final List<DrawStroke> strokes;

  /// Canvas width / height, fixed once the first stroke is drawn.
  final double aspect;

  Map<String, dynamic> toJson() => {
    'version': version,
    'background': background,
    'aspect': DrawStroke._r(aspect),
    'strokes': [for (final s in strokes) s.toJson()],
  };
}
