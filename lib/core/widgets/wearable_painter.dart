import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// `#RRGGBB` to a colour; grey if malformed.
Color wearableColor(String rgb) {
  final v = int.tryParse(rgb.replaceFirst('#', ''), radix: 16);
  return v == null ? GameColors.grey : Color(0xFF000000 | v);
}

/// Paints [style] on Doodle, whose round body has centre [c] and radius [r]
/// (the mascot's own geometry), so the same code dresses the mascot and
/// draws the wardrobe tiles (FR-RWD-03).
void paintWearable(
  Canvas canvas,
  WardrobeStyle style,
  Color color,
  Offset c,
  double r,
) {
  final fill = Paint()..color = color;
  final edge = Paint()
    ..color = GameColors.darken(color, 0.25)
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * 0.05
    ..strokeJoin = StrokeJoin.round;
  void both(Path p) => canvas
    ..drawPath(p, fill)
    ..drawPath(p, edge);

  switch (style) {
    case WardrobeStyle.partyHat:
      final cone = Path()
        ..moveTo(c.dx - r * 0.48, c.dy - r * 0.8)
        ..lineTo(c.dx + r * 0.06, c.dy - r * 1.72)
        ..lineTo(c.dx + r * 0.48, c.dy - r * 0.8)
        ..quadraticBezierTo(
          c.dx,
          c.dy - r * 0.68,
          c.dx - r * 0.48,
          c.dy - r * 0.8,
        )
        ..close();
      both(cone);
      final dot = Paint()..color = Colors.white;
      for (final (dx, dy) in const [
        (-0.18, -0.95),
        (0.16, -1.05),
        (0, -1.35),
      ]) {
        canvas.drawCircle(c + Offset(r * dx, r * dy), r * 0.07, dot);
      }
      canvas.drawCircle(
        c + Offset(r * 0.06, -r * 1.75),
        r * 0.13,
        Paint()..color = GameColors.yellow,
      );
    case WardrobeStyle.flower:
      final f = c + Offset(r * 0.48, -r * 0.86);
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5 - math.pi / 2;
        final p = f + Offset(math.cos(a), math.sin(a)) * r * 0.2;
        canvas
          ..drawCircle(p, r * 0.16, fill)
          ..drawCircle(p, r * 0.16, edge);
      }
      canvas.drawCircle(f, r * 0.13, Paint()..color = GameColors.yellow);
    case WardrobeStyle.cap:
      final dome = Rect.fromCenter(
        center: c + Offset(0, -r * 0.78),
        width: r * 1.34,
        height: r * 0.96,
      );
      final brim = RRect.fromRectAndRadius(
        Rect.fromLTRB(
          c.dx - r * 0.1,
          c.dy - r * 0.84,
          c.dx + r * 1.02,
          c.dy - r * 0.68,
        ),
        Radius.circular(r * 0.08),
      );
      canvas
        ..drawRRect(brim, Paint()..color = GameColors.darken(color, 0.12))
        ..drawRRect(brim, edge);
      both(
        Path()
          ..addArc(dome, math.pi, math.pi)
          ..close(),
      );
      canvas.drawCircle(
        c + Offset(0, -r * 1.27),
        r * 0.08,
        Paint()..color = GameColors.darken(color, 0.25),
      );
    case WardrobeStyle.crown:
      final y0 = c.dy - r * 0.8;
      both(
        Path()
          ..moveTo(c.dx - r * 0.5, y0)
          ..lineTo(c.dx - r * 0.52, y0 - r * 0.55)
          ..lineTo(c.dx - r * 0.26, y0 - r * 0.28)
          ..lineTo(c.dx, y0 - r * 0.65)
          ..lineTo(c.dx + r * 0.26, y0 - r * 0.28)
          ..lineTo(c.dx + r * 0.52, y0 - r * 0.55)
          ..lineTo(c.dx + r * 0.5, y0)
          ..close(),
      );
      for (final (dx, gem) in const [
        (-0.28, GameColors.red),
        (0.0, GameColors.blue),
        (0.28, GameColors.green),
      ]) {
        canvas.drawCircle(
          Offset(c.dx + r * dx, y0 - r * 0.13),
          r * 0.08,
          Paint()..color = gem,
        );
      }
    case WardrobeStyle.roundGlasses:
      final frame = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.08
        ..strokeCap = StrokeCap.round;
      final eyeY = c.dy - r * 0.2;
      for (final dx in const [-0.36, 0.36]) {
        canvas
          ..drawCircle(
            Offset(c.dx + r * dx, eyeY),
            r * 0.29,
            Paint()..color = const Color(0x33FFFFFF),
          )
          ..drawCircle(Offset(c.dx + r * dx, eyeY), r * 0.29, frame);
      }
      canvas
        ..drawLine(
          Offset(c.dx - r * 0.08, eyeY),
          Offset(c.dx + r * 0.08, eyeY),
          frame,
        )
        ..drawLine(
          Offset(c.dx - r * 0.65, eyeY),
          Offset(c.dx - r * 0.9, eyeY - r * 0.06),
          frame,
        )
        ..drawLine(
          Offset(c.dx + r * 0.65, eyeY),
          Offset(c.dx + r * 0.9, eyeY - r * 0.06),
          frame,
        );
    case WardrobeStyle.sunglasses:
      final eyeY = c.dy - r * 0.2;
      final frame = Paint()
        ..color = GameColors.lighten(color, 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.06
        ..strokeCap = StrokeCap.round;
      for (final dx in const [-0.36, 0.36]) {
        final lens = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx + r * dx, eyeY),
            width: r * 0.6,
            height: r * 0.44,
          ),
          Radius.circular(r * 0.16),
        );
        canvas
          ..drawRRect(lens, fill)
          ..drawRRect(lens, frame)
          ..drawLine(
            Offset(c.dx + r * (dx - 0.14), eyeY - r * 0.08),
            Offset(c.dx + r * (dx - 0.04), eyeY - r * 0.14),
            Paint()
              ..color = const Color(0xAAFFFFFF)
              ..strokeWidth = r * 0.05
              ..strokeCap = StrokeCap.round,
          );
      }
      canvas
        ..drawLine(
          Offset(c.dx - r * 0.06, eyeY - r * 0.04),
          Offset(c.dx + r * 0.06, eyeY - r * 0.04),
          frame,
        )
        ..drawLine(
          Offset(c.dx - r * 0.66, eyeY - r * 0.06),
          Offset(c.dx - r * 0.9, eyeY - r * 0.1),
          frame,
        )
        ..drawLine(
          Offset(c.dx + r * 0.66, eyeY - r * 0.06),
          Offset(c.dx + r * 0.9, eyeY - r * 0.1),
          frame,
        );
    case WardrobeStyle.bowTie:
      final k = c + Offset(0, r * 0.6);
      for (final s in const [-1.0, 1.0]) {
        both(
          Path()
            ..moveTo(k.dx, k.dy)
            ..lineTo(k.dx + s * r * 0.34, k.dy - r * 0.18)
            ..lineTo(k.dx + s * r * 0.34, k.dy + r * 0.18)
            ..close(),
        );
      }
      canvas
        ..drawCircle(
          k,
          r * 0.09,
          Paint()..color = GameColors.darken(color, 0.1),
        )
        ..drawCircle(k, r * 0.09, edge);
    case WardrobeStyle.scarf:
      final dark = GameColors.darken(color, 0.15);
      final tail = RRect.fromRectAndRadius(
        Rect.fromLTWH(c.dx + r * 0.22, c.dy + r * 0.5, r * 0.26, r * 0.5),
        Radius.circular(r * 0.08),
      );
      canvas
        ..drawRRect(tail, fill)
        ..drawRRect(tail, edge);
      for (final dy in const [0.68, 0.84]) {
        canvas.drawLine(
          Offset(tail.left + r * 0.03, c.dy + r * dy),
          Offset(tail.right - r * 0.03, c.dy + r * dy),
          Paint()
            ..color = dark
            ..strokeWidth = r * 0.05,
        );
      }
      final band = Path()
        ..moveTo(c.dx - r * 0.86, c.dy + r * 0.34)
        ..quadraticBezierTo(
          c.dx,
          c.dy + r * 0.72,
          c.dx + r * 0.86,
          c.dy + r * 0.34,
        );
      canvas
        ..drawPath(
          band,
          Paint()
            ..color = dark
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.3
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          band,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.22
            ..strokeCap = StrokeCap.round,
        );
  }
}

/// Where a style's middle sits from Doodle's centre, and how wide it is,
/// in body radii; used to centre an item alone on a wardrobe tile.
(Offset, double) _frame(WardrobeStyle style) => switch (style) {
  WardrobeStyle.partyHat => (const Offset(0.03, -1.25), 1.15),
  WardrobeStyle.flower => (const Offset(0.48, -0.86), 0.75),
  WardrobeStyle.cap => (const Offset(0.3, -1), 1.5),
  WardrobeStyle.crown => (const Offset(0, -1.12), 1.15),
  WardrobeStyle.roundGlasses ||
  WardrobeStyle.sunglasses => (const Offset(0, -0.2), 1.85),
  WardrobeStyle.bowTie => (const Offset(0, 0.6), 0.8),
  WardrobeStyle.scarf => (const Offset(0, 0.62), 1.95),
};

/// One wardrobe item drawn alone, centred and scaled to fill its box.
class WearablePainter extends CustomPainter {
  const WearablePainter(this.item);

  final WardrobeItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final (mid, extent) = _frame(item.style);
    final r = size.shortestSide * 0.9 / extent;
    final c = size.center(Offset.zero) - mid * r;
    paintWearable(canvas, item.style, wearableColor(item.rgb), c, r);
  }

  @override
  bool shouldRepaint(WearablePainter old) => old.item != item;
}
