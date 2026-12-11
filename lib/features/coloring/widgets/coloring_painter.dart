import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';
import 'package:smart_kids_doodle/core/coloring/page_geometry.dart';
import 'package:smart_kids_doodle/core/coloring/page_painter.dart';
import 'package:smart_kids_doodle/core/coloring/reveal_mask.dart';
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
    required this.liveStickers,
    required this.numbers,
    required this.wiggleRegion,
    required this.wiggle,
    required this.ripple,
    required this.rippleProgress,
    required this.revealPicture,
    required this.reveal,
    required this.revealed,
    required this.revealFade,
    required Listenable repaint,
  }) : super(
         repaint: Listenable.merge([
           repaint,
           wiggle,
           rippleProgress,
           revealFade,
         ]),
       );

  final PageGeometry geometry;
  final ColoringSession session;
  final PaintStroke? Function() liveStroke;

  /// The stickers while one is held (FR-COL-06); null otherwise.
  final List<StickerPlacement>? Function() liveStickers;

  /// Region id → number to show; empty outside colour by number.
  final Map<String, RegionNumber> Function() numbers;

  /// The region whose number wiggles after a wrong colour.
  final String? Function() wiggleRegion;

  /// 0 → 1 over one wiggle.
  final Animation<double> wiggle;

  /// The last fill, spreading from the finger while [rippleProgress] runs.
  final Ripple? Function() ripple;
  final Animation<double> rippleProgress;

  /// Magic reveal: the picture under the cover, the cover being rubbed and
  /// the cover fading once rubbed away (over [revealFade], 0 → 1).
  final ColoringDocument revealPicture;
  final RevealMask? Function() reveal;
  final RevealMask? Function() revealed;
  final Animation<double> revealFade;

  @override
  void paint(Canvas canvas, Size size) {
    if (reveal() case final mask?) {
      paintColoringPage(canvas, size, geometry, revealPicture);
      paintRevealCover(canvas, size, geometry, mask);
      return;
    }
    paintColoringPage(
      canvas,
      size,
      geometry,
      session.document,
      live: liveStroke(),
      stickers: liveStickers(),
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
    if (revealed() case final mask?) {
      paintRevealCover(
        canvas,
        size,
        geometry,
        mask,
        opacity: 1 - revealFade.value,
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
