import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

/// The page fully coloured: each region in its colour-by-number colour, or
/// a kid colour where the page gives none. Used by magic reveal (the hidden
/// picture) and to show a picture card (Meet, the hub, picker tiles).
ColoringDocument finishedPicture(ColoringPage page, PageGeometry geometry) {
  final colors = [
    for (final hex in page.palette)
      parseHexColor(hex) ?? const Color(0xFF9E9E9E),
  ];
  final targets = {
    for (final r in page.regions)
      if (r.targetColor case final t? when t >= 0 && t < colors.length) r.id: t,
  };
  final regions = geometry.regions;
  return ColoringDocument({
    for (var i = 0; i < regions.length; i++)
      regions[i].id: SolidFill(switch (targets[regions[i].id]) {
        final t? => colors[t],
        null => kidPalette[i % kidPalette.length].color,
      }),
  });
}
