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
