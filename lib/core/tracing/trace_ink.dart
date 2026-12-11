import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/enums.dart';

/// The five inks a child can trace with (FR-TRC-09), in picker order. They
/// borrow the look of the drawing pad's brushes (ADR-019) but are drawn by
/// [TraceInkRenderer], which is built for a line that grows on every
/// pointer event.
const traceInks = <BrushType>[
  BrushType.crayon,
  BrushType.marker,
  BrushType.rainbow,
  BrushType.glitter,
  BrushType.neon,
];

/// [brush] if it is a trace ink, otherwise the default (crayon).
BrushType traceInkOf(BrushType brush) =>
    traceInks.contains(brush) ? brush : BrushType.crayon;

/// Paints the child's trace ink in one of the [traceInks].
///
/// Ink only ever grows, so the renderer keeps, per stroke, a [Path] and the
/// texture specks built so far and only adds the points that arrived since
/// the last frame. A frame then costs a few `drawPath` calls plus one
/// `drawRawPoints` call per speck colour, whatever the length of the line.
/// Changing the ink, the width or the ink lists (a new session) starts the
/// cache again.
///
/// Rendering only: the ink never changes how a trace is scored.
class TraceInkRenderer {
  TraceInkRenderer({BrushType style = BrushType.crayon})
    : _style = traceInkOf(style);

  BrushType _style;
  double _width = 0;
  List<List<Offset>>? _source;
  final _tracks = <_Track>[];
  _Look? _look;

  BrushType get style => _style;
  set style(BrushType value) {
    final v = traceInkOf(value);
    if (v == _style) return;
    _style = v;
    _source = null; // rebuild on the next paint
    _look = null;
  }

  /// The ink's main colour (used for finished dot strokes and swatches).
  Color get color => _colors[_style]!;

  /// Paints every stroke in [ink] with lines [width] px wide.
  void paint(Canvas canvas, List<List<Offset>> ink, double width) {
    if (!identical(ink, _source) ||
        width != _width ||
        _look == null ||
        !_fits(ink)) {
      _source = ink;
      _width = width;
      _look = _Look(_style, width);
      _tracks
        ..clear()
        ..addAll([for (var i = 0; i < ink.length; i++) _Track(i, _look!)]);
    }
    final look = _look!;
    for (var i = 0; i < ink.length; i++) {
      _tracks[i].consume(ink[i], look);
    }
    // Layer by layer across all strokes, so a halo never covers a core.
    for (var l = 0; l < look.layers.length; l++) {
      final paint = look.layers[l];
      for (final t in _tracks) {
        if (t.count == 1) {
          canvas.drawCircle(t.last, paint.strokeWidth / 2, look.dots[l]);
        } else if (t.count > 1) {
          canvas.drawPath(t.path, paint);
        }
      }
    }
    if (look.rainbow) {
      for (final t in _tracks) {
        if (t.count == 0) continue;
        // Bands have flat ends so they meet without bulges; the two ends
        // of the line get round caps in their band's colour.
        for (var b = 0; b < _bandCount; b++) {
          final band = t.bands[b];
          if (band != null) canvas.drawPath(band, look.bands[b]);
        }
        canvas
          ..drawCircle(t.first, width / 2, look.bandDots[t.firstBand])
          ..drawCircle(t.last, width / 2, look.bandDots[t.lastBand]);
      }
    }
    for (final t in _tracks) {
      for (var k = 0; k < t.specks.length; k++) {
        final points = t.specks[k].points;
        if (points != null) {
          canvas.drawRawPoints(PointMode.points, points, look.speckPaints[k]);
        }
      }
    }
  }

  /// A finished dot stroke (e.g. the dot on an i) in this ink.
  void paintDot(Canvas canvas, Offset center, double radius) {
    final look = _look ??= _Look(_style, radius * 2);
    canvas.drawCircle(center, radius, look.dotPaint);
  }

  /// Whether the cache still matches [ink]: same stroke count, and no
  /// stroke shorter than what was already drawn (ink only grows).
  bool _fits(List<List<Offset>> ink) {
    if (_tracks.length != ink.length) return false;
    for (var i = 0; i < ink.length; i++) {
      if (ink[i].length < _tracks[i].count) return false;
    }
    return true;
  }
}

const _bandCount = 12;

/// Each ink's main colour.
const _colors = <BrushType, Color>{
  BrushType.crayon: Color(0xFF43A047),
  BrushType.marker: Color(0xFF1E88E5),
  BrushType.rainbow: Color(0xFFF44336),
  BrushType.glitter: Color(0xFF8E24AA),
  BrushType.neon: Color(0xFFFF2E93),
};

/// Glitter speck colours and their sizes (diameter as a part of the width).
const _sparkle = <(Color, double)>[
  (Color(0xFFFFFFFF), 0.22),
  (Color(0xFFFFD54F), 0.28),
  (Color(0xFFF48FB1), 0.18),
  (Color(0xFF80DEEA), 0.24),
];

/// Paints prepared once per ink and width.
class _Look {
  _Look(BrushType style, this.width)
    : color = _colors[style]!,
      rainbow = style == BrushType.rainbow {
    final c = color;
    const white = Color(0xFFFFFFFF);
    switch (style) {
      case BrushType.marker:
        layers = [
          _stroke(c, width * 1.15),
          // Felt-tip sheen down the middle.
          _stroke(Color.lerp(c, white, 0.45)!, width * 0.3),
        ];
      case BrushType.rainbow:
        layers = const [];
      case BrushType.glitter:
        layers = [_stroke(c, width)];
        speckPaints = [
          for (final (colour, size) in _sparkle) _speck(colour, width * size),
        ];
        speckSpacing = width * 0.3;
        speckJitter = width * 0.6;
      case BrushType.neon:
        layers = [
          _stroke(Color.lerp(c, white, 0.6)!, width * 1.7),
          _stroke(c, width),
          _stroke(Color.lerp(c, white, 0.8)!, width * 0.35),
        ];
      case _: // crayon
        layers = [_stroke(c, width)];
        // Waxy grain: pale specks across the line.
        speckPaints = [_speck(const Color(0x66FFFFFF), width * 0.18)];
        speckSpacing = width * 0.4;
        speckJitter = width * 0.45;
    }
    dots = [for (final p in layers) Paint()..color = p.color];
    if (rainbow) {
      bands = [
        for (var b = 0; b < _bandCount; b++)
          _stroke(_hue(b * 360 / _bandCount), width)
            ..strokeCap = StrokeCap.butt,
      ];
      bandDots = [for (final p in bands) Paint()..color = p.color];
    }
    dotPaint = Paint()..color = c;
  }

  final double width;
  final Color color;
  final bool rainbow;
  late final List<Paint> layers;
  late final List<Paint> dots;
  List<Paint> bands = const [];
  List<Paint> bandDots = const [];
  late final Paint dotPaint;

  /// Texture specks: one paint per colour; a speck is a round point.
  List<Paint> speckPaints = const [];
  double speckSpacing = 0;
  double speckJitter = 0;

  /// Rainbow: one colour cycle every this many px of line.
  double get hueCycle => width * 14;

  static Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w
    ..isAntiAlias = true
    ..color = c;

  static Paint _speck(Color c, double diameter) => Paint()
    ..strokeCap = StrokeCap.round
    ..strokeWidth = diameter
    ..isAntiAlias = true
    ..color = c;
}

/// What is already built for one stroke's ink.
class _Track {
  _Track(int index, _Look look)
    : _rng = Random(97 + index),
      specks = [for (final _ in look.speckPaints) _Points()];

  final Random _rng;
  final path = Path();
  int count = 0;
  Offset first = Offset.zero;
  Offset last = Offset.zero;

  // Rainbow: one sub-path per colour band.
  final bands = List<Path?>.filled(_bandCount, null);
  int _band = -1;
  Offset? _segStart;
  double _length = 0;

  /// Rainbow: the bands at the two ends of the line.
  int firstBand = 0;
  int get lastBand => _band < 0 ? 0 : _band;

  /// Texture specks, one buffer per speck paint.
  final List<_Points> specks;
  double _carry = 0;

  void consume(List<Offset> pts, _Look look) {
    for (; count < pts.length; count++) {
      final p = pts[count];
      if (count == 0) {
        path.moveTo(p.dx, p.dy);
        first = p;
        if (specks.isNotEmpty) _speckAt(p, look);
        last = p;
        continue;
      }
      final a = last;
      path.lineTo(p.dx, p.dy);
      if (look.rainbow) _rainbow(a, p, look);
      if (specks.isNotEmpty) _specksAlong(a, p, look);
      last = p;
    }
  }

  void _rainbow(Offset a, Offset b, _Look look) {
    final seg = (b - a).distance;
    final mid = _length + seg / 2;
    _length += seg;
    final band = (mid / look.hueCycle * _bandCount).floor() % _bandCount;
    final path = bands[band] ??= Path();
    if (_band < 0) firstBand = band;
    if (band != _band) {
      // Start one segment back, so the flat ends overlap at a bend.
      final from = _segStart ?? a;
      path
        ..moveTo(from.dx, from.dy)
        ..lineTo(a.dx, a.dy);
    }
    path.lineTo(b.dx, b.dy);
    _band = band;
    _segStart = a;
  }

  void _specksAlong(Offset a, Offset b, _Look look) {
    final seg = (b - a).distance;
    if (seg == 0) return;
    var d = look.speckSpacing - _carry;
    while (d <= seg) {
      _speckAt(Offset.lerp(a, b, d / seg)!, look);
      d += look.speckSpacing;
    }
    _carry = seg - (d - look.speckSpacing);
  }

  void _speckAt(Offset p, _Look look) {
    final angle = _rng.nextDouble() * 2 * pi;
    final r = sqrt(_rng.nextDouble()) * look.speckJitter;
    final k = specks.length == 1 ? 0 : _rng.nextInt(specks.length);
    specks[k].add(p.dx + cos(angle) * r, p.dy + sin(angle) * r);
  }
}

/// A growing list of points kept as the flat float list `drawRawPoints`
/// takes, so a frame does not copy them.
class _Points {
  Float32List _data = Float32List(64);
  int _length = 0;
  Float32List? _view;

  /// The points so far, or null when there are none.
  Float32List? get points => _length == 0
      ? null
      : _view ??= Float32List.sublistView(_data, 0, _length);

  void add(double x, double y) {
    if (_length + 2 > _data.length) {
      _data = Float32List(_data.length * 2)..setAll(0, _data);
    }
    _data[_length++] = x;
    _data[_length++] = y;
    _view = null;
  }
}

/// Fully bright colour at [hue] degrees (saturation 0.85), as the drawing
/// pad's rainbow brush.
Color _hue(double hue) {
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
