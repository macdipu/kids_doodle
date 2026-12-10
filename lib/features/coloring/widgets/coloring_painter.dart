import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';

/// Paints the page from the live session. Repaints from its repaint
/// listenable on every fill change.
class ColoringPainter extends CustomPainter {
  ColoringPainter({
    required this.geometry,
    required this.session,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final PageGeometry geometry;
  final ColoringSession session;

  @override
  void paint(Canvas canvas, Size size) =>
      paintColoringPage(canvas, size, geometry, session.document);

  @override
  bool shouldRepaint(ColoringPainter old) =>
      old.geometry != geometry || old.session != session;
}
