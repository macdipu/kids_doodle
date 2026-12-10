import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';

/// Paper, fills, region edges, then the outline on top. Repaints from
/// its repaint listenable on every fill change.
class ColoringPainter extends CustomPainter {
  ColoringPainter({
    required this.geometry,
    required this.session,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final PageGeometry geometry;
  final ColoringSession session;

  @override
  void paint(Canvas canvas, Size size) {
    final fit = geometry.fit(size);
    canvas
      ..save()
      ..translate(fit.offset.dx, fit.offset.dy)
      ..scale(fit.scale);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3
      ..color = const Color(0xFF9E9E9E);
    for (final r in geometry.regions) {
      final fill = session.document.fills[r.id];
      final color = switch (fill) {
        SolidFill(:final color) => color,
        null => const Color(0xFFFFFFFF),
      };
      canvas
        ..drawPath(r.path, Paint()..color = color)
        ..drawPath(r.path, edge);
    }
    canvas
      ..drawPath(
        geometry.outline,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 6
          ..color = const Color(0xFF212121),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(ColoringPainter old) =>
      old.geometry != geometry || old.session != session;
}
