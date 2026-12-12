import 'package:smart_kids_doodle/core/coloring/palette.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';

/// The brushes and colours the drawing pad offers a child of an age band
/// (ADR-071). Children of 2–3 get fewer, so each tray is one easy choice;
/// sizes, stamp shapes, mirror and backgrounds are the same for every band.
class DrawingToolSet {
  const DrawingToolSet({required this.brushes, required this.colors});

  /// The set for [band] (the band `AgeRules` gives: the parent's difficulty
  /// override, else the child's age band).
  factory DrawingToolSet.forBand(AgeBand band) =>
      band == AgeBand.toddler ? toddler : full;

  /// 2–3: four brushes (the stamp included) and the six rainbow colours.
  static const toddler = DrawingToolSet(
    brushes: [
      BrushType.crayon,
      BrushType.paint,
      BrushType.rainbow,
      BrushType.stamp,
    ],
    colors: [0, 1, 2, 3, 4, 5],
  );

  /// 3–4 and 4–6: every brush and every colour.
  static final full = DrawingToolSet(
    brushes: drawingBrushes,
    colors: [for (var i = 0; i < kidPalette.length; i++) i],
  );

  /// In the order they are shown.
  final List<BrushType> brushes;

  /// Indices into [kidPalette], in the order they are shown.
  final List<int> colors;
}
