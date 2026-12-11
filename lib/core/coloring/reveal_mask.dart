import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';

/// Magic reveal (FR-COL-05): a cover over the finished picture that the
/// child rubs away. Rubs are kept in page units for painting; how much is
/// revealed is counted on a [grid]×[grid] grid of the cells whose centre
/// lies inside a region (docs/COLORING_DRAWING.md → RevealController).
class RevealMask {
  RevealMask(PageGeometry geometry, {this.grid = 64, double? radius})
    : pageSize = geometry.pageSize,
      radius = radius ?? geometry.pageSize.shortestSide * radiusFraction {
    _cell = Size(pageSize.width / grid, pageSize.height / grid);
    for (var y = 0; y < grid; y++) {
      for (var x = 0; x < grid; x++) {
        if (geometry.hit(_centre(x, y)) != null) _inside.add(y * grid + x);
      }
    }
  }

  /// The rub's radius as a fraction of the page's shorter side: wide, so a
  /// small hand clears the page in a few passes.
  static const radiusFraction = 0.07;

  /// Revealed share at which the page counts as revealed.
  static const doneAt = 0.9;

  final int grid;
  final Size pageSize;
  final double radius;
  late final Size _cell;
  final Set<int> _inside = {};
  final Set<int> _cleared = {};

  /// Each rub as the points the finger passed, in page units.
  final List<List<Offset>> rubs = [];

  /// 0–1: cleared cells over cells inside the picture.
  double get revealed => _inside.isEmpty ? 1 : _cleared.length / _inside.length;

  bool get isDone => revealed >= doneAt;

  /// Starts a rub at [p].
  void start(Offset p) {
    rubs.add([p]);
    _clear(p, p);
  }

  /// Continues the current rub to [p].
  void extend(Offset p) {
    if (rubs.isEmpty) return start(p);
    final rub = rubs.last;
    final from = rub.last;
    rub.add(p);
    _clear(from, p);
  }

  Offset _centre(int x, int y) =>
      Offset((x + 0.5) * _cell.width, (y + 0.5) * _cell.height);

  /// Marks every inside cell whose centre is within [radius] of the segment.
  void _clear(Offset a, Offset b) {
    final box = Rect.fromPoints(a, b).inflate(radius);
    final x0 = math.max(0, (box.left / _cell.width).floor());
    final x1 = math.min(grid - 1, (box.right / _cell.width).floor());
    final y0 = math.max(0, (box.top / _cell.height).floor());
    final y1 = math.min(grid - 1, (box.bottom / _cell.height).floor());
    final r2 = radius * radius;
    for (var y = y0; y <= y1; y++) {
      for (var x = x0; x <= x1; x++) {
        final i = y * grid + x;
        if (!_inside.contains(i) || _cleared.contains(i)) continue;
        if (_distance2(_centre(x, y), a, b) <= r2) _cleared.add(i);
      }
    }
  }

  static double _distance2(Offset p, Offset a, Offset b) {
    final ab = b - a;
    final len2 = ab.dx * ab.dx + ab.dy * ab.dy;
    var t = len2 == 0 ? 0.0 : ((p - a).dx * ab.dx + (p - a).dy * ab.dy) / len2;
    t = t.clamp(0.0, 1.0);
    final d = p - (a + ab * t);
    return d.dx * d.dx + d.dy * d.dy;
  }
}
