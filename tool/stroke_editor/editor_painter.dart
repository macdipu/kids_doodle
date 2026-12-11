// Draws the stroke editor's board (FR-TRC-11, ADR-068): the coloring page
// as a backdrop, the top line and baseline, every stroke with its order
// number and direction arrows, its points (off-glyph ones red, ones near
// the edge orange), and the simulated trace's ink and finger.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';

import 'glyph_check.dart';
import 'trace_replay.dart';

/// Distinct colours for strokes 1, 2, 3 …
const strokeColors = [
  Color(0xFF1E88E5),
  Color(0xFF8E24AA),
  Color(0xFF00897B),
  Color(0xFFF4511E),
  Color(0xFF6D4C41),
  Color(0xFF3949AB),
  Color(0xFFC0CA33),
];

/// Maps the board: stroke units → page px (by [frame]) → screen px.
class BoardView {
  const BoardView(this.frame, this.pageSize, this.side);

  final GlyphFrame frame;
  final Size pageSize;

  /// The board's side on screen (it is square).
  final double side;

  double get k => side / math.max(pageSize.width, pageSize.height);

  Offset toScreen(Offset unit) => frame.toPage(unit) * k;

  Offset toUnit(Offset screen) => frame.toUnit(screen / k);
}

class EditorPainter extends CustomPainter {
  EditorPainter({
    required this.view,
    required this.set,
    required this.backdrop,
    required this.report,
    required this.selectedStroke,
    required this.selectedPoint,
    required this.replay,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final BoardView view;
  final StrokeSet set;

  /// The page's regions, parsed once: path and label.
  final List<(Path, String?)> backdrop;
  final GlyphReport? report;
  final int? selectedStroke;
  final int? selectedPoint;
  final TraceReplay? replay;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = Colors.white)
      ..save()
      ..scale(view.k);
    for (final (path, label) in backdrop) {
      final Color c;
      if (glyphLabels.contains(label)) {
        c = const Color(0xFFCFD8DC);
      } else if (label == counterLabel) {
        c = Colors.white;
      } else {
        c = const Color(0xFFF1F3F4);
      }
      canvas
        ..drawPath(path, Paint()..color = c)
        ..drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = const Color(0xFF90A4AE),
        );
    }
    canvas.restore();

    // Top line (0.1), x-height (0.4) and baseline (0.85).
    for (final (y, c) in [
      (0.1, const Color(0x5543A047)),
      (0.4, const Color(0x33000000)),
      (set.baseline ?? 0.85, const Color(0x55E53935)),
    ]) {
      final a = view.toScreen(Offset(0, y));
      final b = view.toScreen(Offset(1, y));
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = c
          ..strokeWidth = 1,
      );
    }
    // The 0–1 square.
    canvas.drawRect(
      Rect.fromPoints(
        view.toScreen(Offset.zero),
        view.toScreen(const Offset(1, 1)),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x22000000),
    );

    final checks = {
      for (final c in report?.points ?? const <PointCheck>[])
        (c.stroke, c.index): c,
    };
    for (final (si, s) in set.strokes.indexed) {
      final color = strokeColors[si % strokeColors.length];
      final pts = [for (final q in s.points) view.toScreen(q)];
      final selected = si == selectedStroke;
      if (pts.length > 1) {
        canvas.drawPoints(
          ui.PointMode.polygon,
          pts,
          Paint()
            ..color = color.withValues(alpha: selected ? 1 : 0.7)
            ..strokeWidth = selected ? 4 : 3
            ..strokeCap = StrokeCap.round,
        );
        _arrows(canvas, pts, color);
      }
      for (final (pi, q) in pts.indexed) {
        final check = checks[(si, pi)];
        final bad = check != null && !check.ok;
        final shallow = check != null && !check.deep;
        final isSel = selected && pi == selectedPoint;
        canvas.drawCircle(
          q,
          isSel ? 7 : (s.isDot ? 8 : 4),
          Paint()..color = bad ? Colors.red : (isSel ? Colors.black : color),
        );
        if (bad || shallow) {
          canvas.drawCircle(
            q,
            9,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = bad ? Colors.red : Colors.orange,
          );
        }
      }
      if (pts.isNotEmpty) _number(canvas, pts.first, '${s.order}', color);
    }

    final r = replay;
    if (r != null) {
      final ink = Paint()
        ..color = const Color(0xCC43A047)
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      Offset fromCanvas(Offset c) => view.toScreen(
        Offset(c.dx / replayCanvas.width, c.dy / replayCanvas.height),
      );
      for (final stroke in r.session.ink) {
        final pts = stroke.map(fromCanvas).toList();
        if (pts.length > 1) canvas.drawPoints(ui.PointMode.polygon, pts, ink);
      }
      if (r.finger case final f?) {
        canvas.drawCircle(
          fromCanvas(f),
          10,
          Paint()..color = const Color(0x88FB8C00),
        );
      }
    }
  }

  /// A small arrow head on every third segment, pointing the way to draw.
  void _arrows(Canvas canvas, List<Offset> pts, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var i = 1; i < pts.length; i += 3) {
      final a = pts[i - 1];
      final b = pts[i];
      final d = b - a;
      if (d.distance < 6) continue;
      final mid = (a + b) / 2;
      final dir = d / d.distance;
      final back = mid - dir * 7;
      final side = Offset(-dir.dy, dir.dx) * 5;
      canvas.drawPath(
        Path()
          ..moveTo(back.dx + side.dx, back.dy + side.dy)
          ..lineTo(mid.dx + dir.dx * 3, mid.dy + dir.dy * 3)
          ..lineTo(back.dx - side.dx, back.dy - side.dy),
        paint,
      );
    }
  }

  void _number(Canvas canvas, Offset at, String text, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final c = at + const Offset(-14, -14);
    canvas.drawCircle(c, 10, Paint()..color = color);
    tp
      ..paint(canvas, c - Offset(tp.width / 2, tp.height / 2))
      ..dispose();
  }

  @override
  bool shouldRepaint(EditorPainter old) => true;
}
