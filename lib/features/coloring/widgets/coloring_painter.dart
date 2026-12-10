import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/features/coloring/coloring_controller.dart';

/// A region's number in colour by number.
class RegionNumber {
  const RegionNumber(this.spot, this.number);

  final LabelSpot spot;

  /// As shown: 1-based.
  final int number;
}

/// Paints the page from the live session, plus the brush stroke being
/// drawn and, in colour by number, each unfinished region's number (on
/// screen only: thumbnails never show numbers). Repaints from its repaint
/// listenable on every change.
class ColoringPainter extends CustomPainter {
  ColoringPainter({
    required this.geometry,
    required this.session,
    required this.liveStroke,
    required this.numbers,
    required this.wiggleRegion,
    required this.wiggle,
    required this.ripple,
    required this.rippleProgress,
    required Listenable repaint,
  }) : super(repaint: Listenable.merge([repaint, wiggle, rippleProgress]));

  final PageGeometry geometry;
  final ColoringSession session;
  final PaintStroke? Function() liveStroke;

  /// Region id → number to show; empty outside colour by number.
  final Map<String, RegionNumber> Function() numbers;

  /// The region whose number wiggles after a wrong colour.
  final String? Function() wiggleRegion;

  /// 0 → 1 over one wiggle.
  final Animation<double> wiggle;

  /// The last fill, spreading from the finger while [rippleProgress] runs.
  final Ripple? Function() ripple;
  final Animation<double> rippleProgress;

  @override
  void paint(Canvas canvas, Size size) {
    paintColoringPage(
      canvas,
      size,
      geometry,
      session.document,
      live: liveStroke(),
    );
    final r = ripple();
    if (r != null) {
      paintRipple(
        canvas,
        size,
        geometry,
        regionId: r.regionId,
        center: r.center,
        previous: r.previous,
        t: rippleProgress.value,
      );
    }
    final shown = numbers();
    if (shown.isEmpty) return;
    final fit = geometry.fit(size);
    final wiggling = wiggleRegion();
    for (final e in shown.entries) {
      final spot = e.value.spot;
      var at = fit.toCanvas(spot.center);
      if (e.key == wiggling && wiggle.value > 0 && wiggle.value < 1) {
        final t = wiggle.value;
        at += Offset(math.sin(t * math.pi * 6) * 10 * (1 - t), 0);
      }
      final fontSize = (spot.radius * fit.scale * 1.3).clamp(14.0, 56.0);
      final text = TextPainter(
        text: TextSpan(
          text: '${e.value.number}',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF616161),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, at - Offset(text.width / 2, text.height / 2));
      text.dispose();
    }
  }

  // A rebuild means coarse state changed (tool, numbers shown): repaint.
  @override
  bool shouldRepaint(ColoringPainter old) => true;
}
