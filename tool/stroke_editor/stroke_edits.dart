// Pure edits on a stroke set for the stroke editor (FR-TRC-11, ADR-068).
// Every edit returns a new StrokeSet (the app's freezed model), so the
// editor keeps old ones for undo. Points stay inside the 0–1 square and
// stroke orders are always 1, 2, 3 … in list order.
import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// Fewest and most points a traced stroke may have (validator, generators).
const minPoints = 12;
const maxPoints = 40;

/// An empty stroke set with the shipped frame (1000 × 1000, baseline 0.85).
StrokeSet emptyStrokeSet(String id) => StrokeSet(
  id: id,
  width: 1000,
  height: 1000,
  baseline: 0.85,
  strokes: const [],
);

Offset _clamp(Offset p) => Offset(p.dx.clamp(0.0, 1.0), p.dy.clamp(0.0, 1.0));

/// [strokes] numbered 1, 2, 3 … in list order.
StrokeSet _with(StrokeSet set, List<Stroke> strokes) => set.copyWith(
  strokes: [for (final (i, s) in strokes.indexed) s.copyWith(order: i + 1)],
);

StrokeSet _withPoints(StrokeSet set, int stroke, List<Offset> points) =>
    _with(set, [
      for (final (i, s) in set.strokes.indexed)
        if (i == stroke) s.copyWith(points: points) else s,
    ]);

/// Point [index] of [stroke] moved to [to] (clamped to 0–1).
StrokeSet movePoint(StrokeSet set, int stroke, int index, Offset to) {
  final pts = [...set.strokes[stroke].points];
  pts[index] = _clamp(to);
  return _withPoints(set, stroke, pts);
}

/// [p] inserted into [stroke] so it becomes point [index]. A dot stays a
/// single point, so it is left as it is.
StrokeSet insertPoint(StrokeSet set, int stroke, int index, Offset p) {
  final s = set.strokes[stroke];
  if (s.isDot) return set;
  final pts = [...s.points]..insert(index.clamp(0, s.points.length), _clamp(p));
  return _withPoints(set, stroke, pts);
}

/// A point half way between points [index] and [index] + 1 of [stroke]
/// (after the last point: the last segment is extended by half its length).
StrokeSet splitAfter(StrokeSet set, int stroke, int index) {
  final pts = set.strokes[stroke].points;
  if (pts.length < 2) return set;
  final Offset p;
  if (index < pts.length - 1) {
    p = (pts[index] + pts[index + 1]) / 2;
  } else {
    final a = pts[pts.length - 2];
    final b = pts.last;
    p = b + (b - a) / 2;
  }
  return insertPoint(set, stroke, index + 1, p);
}

/// Point [index] of [stroke] removed. A traced stroke keeps at least two
/// points and a dot its one (delete the stroke instead).
StrokeSet deletePoint(StrokeSet set, int stroke, int index) {
  final s = set.strokes[stroke];
  if (s.points.length <= (s.isDot ? 1 : 2)) return set;
  return _withPoints(set, stroke, [...s.points]..removeAt(index));
}

/// A new stroke through [points] added last (a dot if [isDot]).
StrokeSet addStroke(StrokeSet set, List<Offset> points, {bool isDot = false}) =>
    _with(set, [
      ...set.strokes,
      Stroke(
        order: 0,
        points: [for (final p in isDot ? points.take(1) : points) _clamp(p)],
        isDot: isDot,
      ),
    ]);

/// Stroke [stroke] removed; the rest renumbered.
StrokeSet deleteStroke(StrokeSet set, int stroke) =>
    _with(set, [...set.strokes]..removeAt(stroke));

/// Stroke [from] moved so it is drawn [to]th (both 0-based list indices).
StrokeSet moveStroke(StrokeSet set, int from, int to) {
  final list = [...set.strokes];
  final s = list.removeAt(from);
  list.insert(to.clamp(0, list.length), s);
  return _with(set, list);
}

/// Stroke [stroke] drawn the other way.
StrokeSet reverseStroke(StrokeSet set, int stroke) =>
    _withPoints(set, stroke, set.strokes[stroke].points.reversed.toList());

/// Stroke [stroke] made a dot (its first point) or a traced stroke again.
/// A dot turned back into a stroke gets a short second point below it.
StrokeSet setDot(StrokeSet set, int stroke, {required bool isDot}) {
  final s = set.strokes[stroke];
  if (s.isDot == isDot) return set;
  final pts = isDot
      ? [s.points.first]
      : [s.points.first, _clamp(s.points.first + const Offset(0, 0.05))];
  return _with(set, [
    for (final (i, t) in set.strokes.indexed)
      if (i == stroke) t.copyWith(points: pts, isDot: isDot) else t,
  ]);
}

/// Stroke [stroke] resampled with [resamplePoints].
StrokeSet resampleStroke(StrokeSet set, int stroke, {double cornerDeg = 50}) {
  final s = set.strokes[stroke];
  if (s.isDot) return set;
  return _withPoints(
    set,
    stroke,
    resamplePoints(s.points, cornerDeg: cornerDeg),
  );
}

/// Every traced stroke resampled.
StrokeSet resampleAll(StrokeSet set, {double cornerDeg = 50}) {
  var out = set;
  for (var i = 0; i < set.strokes.length; i++) {
    out = resampleStroke(out, i, cornerDeg: cornerDeg);
  }
  return out;
}

/// What the content validator (and the generators' 12–40 rule) would say
/// about [set], as short lines; empty when it is fine.
List<String> strokeIssues(StrokeSet set) => [
  if (set.strokes.isEmpty) 'no strokes (error)',
  for (final (i, s) in set.strokes.indexed) ...[
    if (s.order != i + 1)
      'stroke ${i + 1}: order ${s.order}, not ${i + 1} (error)',
    if (s.points.length < (s.isDot ? 1 : 2))
      'stroke ${i + 1}: too few points (error)',
    if (s.isDot && s.points.length > 1)
      'stroke ${i + 1}: a dot uses only its first point (advice)',
    if (!s.isDot && s.points.length > maxPoints)
      'stroke ${i + 1}: ${s.points.length} points, more than $maxPoints (validator warning)',
    if (!s.isDot && s.points.length >= 2 && s.points.length < minPoints)
      'stroke ${i + 1}: ${s.points.length} points, fewer than $minPoints (advice: resample)',
    if (s.points.any((p) => p.dx < 0 || p.dx > 1 || p.dy < 0 || p.dy > 1))
      'stroke ${i + 1}: a point is outside 0–1 (error)',
  ],
];

// ---------------------------------------------------------------------------
// Even spacing, corners kept: the rule of tool/gen_lowercase.dart and
// tool/gen_uppercase_fit.dart (ADR-041, ADR-058).

double _len(List<Offset> pts) {
  var l = 0.0;
  for (var i = 1; i < pts.length; i++) {
    l += (pts[i] - pts[i - 1]).distance;
  }
  return l;
}

/// [pts] resampled to [n] + 1 points evenly spaced along it.
List<Offset> _even(List<Offset> pts, int n) {
  final total = _len(pts);
  final out = <Offset>[pts.first];
  var seg = 1;
  var acc = 0.0;
  for (var k = 1; k < n; k++) {
    final target = total * k / n;
    while (true) {
      final a = pts[seg - 1];
      final b = pts[seg];
      final l = (b - a).distance;
      if (acc + l >= target || seg == pts.length - 1) {
        final t = l == 0 ? 0.0 : ((target - acc) / l).clamp(0.0, 1.0);
        out.add(Offset.lerp(a, b, t)!);
        break;
      }
      acc += l;
      seg++;
    }
  }
  return out..add(pts.last);
}

/// Indices of [pts] where the line turns by more than [cornerDeg] degrees.
List<int> corners(List<Offset> pts, {double cornerDeg = 50}) => [
  for (var i = 1; i < pts.length - 1; i++)
    if (_turn(pts[i - 1], pts[i], pts[i + 1]) > cornerDeg) i,
];

double _turn(Offset a, Offset b, Offset c) {
  final u = b - a;
  final v = c - b;
  if (u.distance == 0 || v.distance == 0) return 0;
  final cos = ((u.dx * v.dx + u.dy * v.dy) / (u.distance * v.distance)).clamp(
    -1.0,
    1.0,
  );
  return math.acos(cos) * 180 / math.pi;
}

/// [pts] split at its corners, each piece resampled evenly, so the points
/// are about evenly spaced, every corner is kept and there are 12–40 in all
/// (the spacing starts at 0.03 and shrinks or grows by 10 % until the count
/// fits, as in the generators). Repeated points are dropped first. Returns
/// [pts] unchanged when the stroke has no length or too many corners.
List<Offset> resamplePoints(List<Offset> pts, {double cornerDeg = 50}) {
  final clean = [
    for (final (i, p) in pts.indexed)
      if (i == 0 || p != pts[i - 1]) p,
  ];
  if (clean.length < 2 || _len(clean) == 0) return pts;
  final cuts = [0, ...corners(clean, cornerDeg: cornerDeg), clean.length - 1];
  final pieces = [
    for (var i = 1; i < cuts.length; i++)
      clean.sublist(cuts[i - 1], cuts[i] + 1),
  ];
  final lengths = [for (final p in pieces) _len(p)];
  var spacing = 0.03;
  for (var tries = 0; tries < 100; tries++) {
    final ns = [for (final l in lengths) math.max(1, (l / spacing).round())];
    final count = ns.fold(1, (a, b) => a + b);
    if (count < minPoints) {
      spacing *= 0.9;
    } else if (count > maxPoints) {
      spacing *= 1.1;
    } else {
      return [
        for (final (i, p) in pieces.indexed)
          ...(i == 0 ? _even(p, ns[i]) : _even(p, ns[i]).skip(1)),
      ];
    }
  }
  return pts;
}
