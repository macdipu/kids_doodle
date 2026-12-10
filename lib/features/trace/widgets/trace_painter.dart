import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

/// Paints paper, the guide for the current mode, and the child's ink.
/// Repaints from its repaint listenable (per pointer event), not from widget rebuilds.
class TracePainter extends CustomPainter {
  TracePainter({required this.session, required Listenable repaint})
    : super(repaint: repaint);

  final TraceSession? session;

  static const _guide = Color(0xFFE3E0D5);
  static const _ink = Color(0xFF43A047);
  static const _marker = Color(0xFFFF8F00);

  @override
  void paint(Canvas canvas, Size size) {
    final s = session;
    if (s == null) return;
    final tol = s.config.tolerancePx;
    final dotted = s.config.mode == TraceMode.dotGuide;

    // Guide band under the glyph, wide enough to show where ink is accepted.
    final band = Paint()
      ..color = _guide
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = tol * 0.7;
    for (final g in s.strokes) {
      if (g.isDot) {
        canvas.drawCircle(g.start, tol * 0.35, Paint()..color = _guide);
      } else {
        canvas.drawPath(_path(g.points), band);
      }
    }

    if (dotted) {
      final dot = Paint()..color = const Color(0xFF9E9A8C);
      for (final g in s.strokes) {
        if (g.isDot) continue;
        for (var d = 0.0; d <= g.length; d += 22) {
          canvas.drawCircle(g.pointAt(d), 3.5, dot);
        }
        _arrow(canvas, g.pointAt(g.length - 14), g.end, dot);
      }
    }

    // Child's ink (snapped to the path in dot-guide mode).
    final ink = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = tol * 0.5;
    for (var i = 0; i < s.ink.length; i++) {
      final pts = s.ink[i];
      if (pts.length == 1) {
        canvas.drawCircle(pts.first, tol * 0.25, Paint()..color = _ink);
      } else if (pts.length > 1) {
        canvas.drawPath(_path(pts), ink);
      }
    }
    for (var i = 0; i < s.strokes.length; i++) {
      if (s.progressOf(i) >= 1 && s.strokes[i].isDot) {
        canvas.drawCircle(s.strokes[i].start, tol * 0.3, Paint()..color = _ink);
      }
    }

    // Numbered start markers for strokes still to do (FR-TRC-03).
    if (!s.isComplete) {
      for (var i = 0; i < s.strokes.length; i++) {
        if (s.progressOf(i) >= 1) continue;
        final at = s.strokes[i].pointAt(s.progressOf(i) * s.strokes[i].length);
        final active = i == s.activeStroke;
        canvas.drawCircle(
          at,
          active ? 22 : 16,
          Paint()..color = active ? _marker : _marker.withValues(alpha: .45),
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: TextStyle(
              color: const Color(0xFFFFFFFF),
              fontSize: active ? 24 : 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  Path _path(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }

  void _arrow(Canvas canvas, Offset from, Offset to, Paint paint) {
    final a = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const len = 14.0;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(to.dx - len * math.cos(a - .5), to.dy - len * math.sin(a - .5))
      ..lineTo(to.dx - len * math.cos(a + .5), to.dy - len * math.sin(a + .5))
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TracePainter old) => old.session != session;
}
