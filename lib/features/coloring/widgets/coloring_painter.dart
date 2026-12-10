import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';

/// Paints the page from the live session, plus the brush stroke being
/// drawn. Repaints from its repaint listenable on every change.
class ColoringPainter extends CustomPainter {
  ColoringPainter({
    required this.geometry,
    required this.session,
    required this.liveStroke,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final PageGeometry geometry;
  final ColoringSession session;
  final PaintStroke? Function() liveStroke;

  @override
  void paint(Canvas canvas, Size size) => paintColoringPage(
    canvas,
    size,
    geometry,
    session.document,
    live: liveStroke(),
  );

  @override
  bool shouldRepaint(ColoringPainter old) =>
      old.geometry != geometry || old.session != session;
}
