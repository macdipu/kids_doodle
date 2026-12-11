import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/memory_trace.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

/// Paints paper, the guide for the current mode, and the child's ink.
/// Repaints from its repaint listenable (per pointer event), not from widget rebuilds.
class TracePainter extends CustomPainter {
  TracePainter({
    required this.session,
    required this.ink,
    required Listenable repaint,
    this.hintHand,
    this.cueProgress,
    this.memory,
  }) : super(repaint: repaint);

  final TraceSession? session;

  /// Memory trace (FR-TRC-06): the guide shows only while the letter is
  /// being shown or a hint flashes; otherwise the board is blank but for the
  /// next stroke's start dot. Null in the other modes.
  final MemoryTrace? memory;

  /// Draws the child's ink in the chosen style (FR-TRC-09). It caches
  /// between frames, so the controller owns it, not this painter.
  final TraceInkRenderer ink;

  /// Where the idle-hint hand is, or null (read on every repaint).
  final Offset? Function()? hintHand;

  /// 0..1 through the wrong-stroke pulse, or null (read on every repaint).
  final double? Function()? cueProgress;

  static const _guide = Color(0xFFE3E0D5);
  static const _marker = Color(0xFFFF8F00);

  @override
  void paint(Canvas canvas, Size size) {
    final s = session;
    if (s == null) return;
    final tol = s.config.tolerancePx;
    final dotted = s.config.mode == TraceMode.dotGuide;
    final arrows = s.config.mode == TraceMode.arrowGuide;
    final m = memory;

    // Guide band under the glyph, wide enough to show where ink is accepted.
    // From memory it shows only during the show and a hint, at a width
    // independent of the wider memory tolerance.
    if (m == null || m.guideVisible) {
      final width = m == null ? tol * 0.7 : size.height * 0.04;
      final band = Paint()
        // The band warms while the finger is off the path: a soft "not
        // there". Not from memory, where it would give the letter away.
        ..color = s.offPath && m == null ? const Color(0xFFFFE0B2) : _guide
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width;
      for (final g in s.strokes) {
        if (g.isDot) {
          canvas.drawCircle(g.start, width / 2, Paint()..color = _guide);
        } else {
          canvas.drawPath(_path(g.points), band);
        }
      }
    }
    final intro = m?.introFrame;
    if (intro != null) _paintIntro(canvas, size, s, intro);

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

    if (arrows) {
      // Arrow mode: chevrons along the way instead of dots.
      final chevron = Paint()..color = const Color(0xFF9E9A8C);
      for (final g in s.strokes) {
        if (g.isDot) continue;
        for (var d = 36.0; d < g.length - 10; d += 64) {
          _arrow(canvas, g.pointAt(d - 10), g.pointAt(d), chevron);
        }
        _arrow(canvas, g.pointAt(g.length - 14), g.end, chevron);
      }
    }

    // Child's ink (snapped to the path in dot-guide mode).
    ink.paint(canvas, s.ink, tol * 0.5);
    for (var i = 0; i < s.strokes.length; i++) {
      if (s.progressOf(i) >= 1 && s.strokes[i].isDot) {
        ink.paintDot(canvas, s.strokes[i].start, tol * 0.3);
      }
    }

    if (m != null) {
      // From memory only the next stroke's start shows, unnumbered: the
      // child remembers the shape, not where a finger is accepted.
      if (!s.isComplete && !m.inIntro) {
        canvas.drawCircle(s.startTarget, 16, Paint()..color = _marker);
      }
    } else if (!s.isComplete) {
      // Numbered start markers for strokes still to do (FR-TRC-03). The
      // active one is drawn last: strokes that share a start (A's two legs
      // from the top) used to show "2" over "1", so the child began with
      // the wrong number.
      final order = [
        for (var i = 0; i < s.strokes.length; i++)
          if (i != s.activeStroke) i,
        if (s.activeStroke >= 0 && s.activeStroke < s.strokes.length)
          s.activeStroke,
      ];
      for (final i in order) {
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
    _paintHintAndCue(canvas, s);
  }

  void _paintHintAndCue(Canvas canvas, TraceSession s) {
    final pulse = cueProgress?.call();
    if (pulse != null && !s.isComplete) {
      // Wrong stroke: a ring grows from the right starting point and fades.
      canvas.drawCircle(
        s.startTarget,
        24 + 40 * pulse,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..color = _marker.withValues(alpha: 1 - pulse),
      );
    }
    final hand = hintHand?.call();
    if (hand != null && !s.isComplete) {
      canvas
        ..drawCircle(hand, 26, Paint()..color = _marker.withValues(alpha: .35))
        ..drawCircle(hand, 15, Paint()..color = _marker)
        ..drawCircle(
          hand,
          15,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xFFFFFFFF),
        );
    }
  }

  /// The memory show: a hand writes the letter over its guide, in the Watch
  /// step's green.
  void _paintIntro(Canvas canvas, Size size, TraceSession s, AnimFrame f) {
    final pen = Paint()
      ..color = const Color(0xFF43A047)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = size.height * 0.04;
    for (var i = 0; i < s.strokes.length; i++) {
      final g = s.strokes[i];
      if (g.isDot) {
        if (f.done[i]) {
          canvas.drawCircle(
            g.start,
            pen.strokeWidth / 2,
            Paint()..color = pen.color,
          );
        }
        continue;
      }
      final pts = g.pointsUpTo(f.drawn[i]);
      if (pts.length >= 2) canvas.drawPath(_path(pts), pen);
    }
    final hand = f.hand;
    if (hand != null) {
      canvas
        ..drawCircle(hand, 22, Paint()..color = _marker)
        ..drawCircle(
          hand,
          22,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = const Color(0xFFFFFFFF),
        );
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
  bool shouldRepaint(TracePainter old) =>
      old.session != session || old.ink != ink || old.memory != memory;
}
