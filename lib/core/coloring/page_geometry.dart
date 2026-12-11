import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/svg_path_parser.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

class RegionShape {
  RegionShape(this.id, this.path) : bounds = path.getBounds();

  final String id;
  final Path path;
  final Rect bounds;
}

/// Where the page sits inside a canvas: uniform scale, centred.
class PageFit {
  const PageFit(this.scale, this.offset);

  final double scale;
  final Offset offset;

  Offset toPage(Offset canvasPoint) => (canvasPoint - offset) / scale;

  Offset toCanvas(Offset pagePoint) => pagePoint * scale + offset;
}

/// A coloring page with its SVG paths parsed once (docs/COLORING_DRAWING.md).
class PageGeometry {
  PageGeometry._(this.pageSize, this.outline, this.regions);

  /// Throws [FormatException] if any path is invalid.
  factory PageGeometry.fromPage(ColoringPage page) => PageGeometry._(
    Size(page.width, page.height),
    parseSvgPath(page.outlinePath),
    [for (final r in page.regions) RegionShape(r.id, parseSvgPath(r.path))],
  );

  final Size pageSize;
  final Path outline;

  /// In page order; later regions are drawn (and hit) on top.
  final List<RegionShape> regions;

  PageFit fit(Size canvas) {
    final s = math.min(
      canvas.width / pageSize.width,
      canvas.height / pageSize.height,
    );
    return PageFit(
      s,
      Offset(
        (canvas.width - pageSize.width * s) / 2,
        (canvas.height - pageSize.height * s) / 2,
      ),
    );
  }

  /// Region at [pagePoint]: bounds prefilter, then an exact path test; the
  /// topmost (last) region wins.
  String? hit(Offset pagePoint) {
    for (final r in regions.reversed) {
      if (r.bounds.contains(pagePoint) && r.path.contains(pagePoint)) {
        return r.id;
      }
    }
    return null;
  }
}

/// Where a region's number sits in color by number: a point inside the
/// visible part of the region, as far from its edges as a coarse search
/// finds, with the clear [radius] around it.
class LabelSpot {
  const LabelSpot(this.center, this.radius);

  final Offset center;
  final double radius;
}

extension LabelSpots on PageGeometry {
  /// A [LabelSpot] for every region, keyed by id. Searches a 14 × 14 grid
  /// over each region's bounds and keeps the point with the widest clear
  /// circle (8 directions, on the region's visible part, not under a region
  /// on top). Run once per page; cheap enough for the shipped pages.
  Map<String, LabelSpot> labelSpots() => {
    for (final r in regions) r.id: _spot(r),
  };

  LabelSpot _spot(RegionShape r) {
    const n = 14;
    final b = r.bounds;
    final step = math.max(2, b.shortestSide / 40).toDouble();
    LabelSpot? best;
    bool inside(Offset p) => hit(p) == r.id;
    for (var i = 0; i < n; i++) {
      for (var j = 0; j < n; j++) {
        final p =
            b.topLeft +
            Offset((i + 0.5) / n * b.width, (j + 0.5) / n * b.height);
        if (!inside(p)) continue;
        // Only grow past the best so far; most points stop at once.
        final start = best?.radius ?? -1;
        var radius = math.max(0, start).toDouble();
        while (_clear(p, radius + step, inside)) {
          radius += step;
        }
        if (radius > start) {
          best = LabelSpot(p, radius);
        } else if (_closerTie(p, best!, b.center, inside)) {
          // Equal room (a long bar): prefer the middle.
          best = LabelSpot(p, radius);
        }
      }
    }
    // A region hidden under others: its bounds centre, no clear room.
    return best ?? LabelSpot(b.center, 0);
  }

  static bool _closerTie(
    Offset p,
    LabelSpot best,
    Offset middle,
    bool Function(Offset) inside,
  ) =>
      (p - middle).distance < (best.center - middle).distance &&
      _clear(p, best.radius, inside);

  static bool _clear(Offset p, double radius, bool Function(Offset) inside) {
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4;
      if (!inside(p + Offset(math.cos(a), math.sin(a)) * radius)) return false;
    }
    return true;
  }
}
