import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';
import 'package:smart_kids_doodle/core/widgets/wearable_painter.dart';

/// How the mascot looks.
enum MascotMood {
  /// Smiling, waving, blinking.
  happy,

  /// Mouth open, both arms up (rewards).
  cheer,

  /// Eyes shut, arms down (time to rest).
  sleepy,
}

/// Doodle, the app's guide: a round purple friend with a crayon antenna,
/// drawn in code. It bounces, blinks and waves while idle and hops when
/// tapped; screens use [onTap] to have it speak a hint, since children
/// cannot read (rule 2).
class Mascot extends StatefulWidget {
  const Mascot({
    this.size = 140,
    this.mood = MascotMood.happy,
    this.onTap,
    this.wearing = const [],
    super.key,
  });

  /// Width; the height is a little more.
  final double size;
  final MascotMood mood;
  final VoidCallback? onTap;

  /// Wardrobe items Doodle has on (FR-RWD-03), at most one per slot.
  final List<WardrobeItem> wearing;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _hop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (useAmbientMotion(context)) {
      if (!_idle.isAnimating) _idle.repeat();
    } else {
      _idle.stop();
    }
  }

  @override
  void dispose() {
    _idle.dispose();
    _hop.dispose();
    super.dispose();
  }

  void _tap() {
    if (!MediaQuery.disableAnimationsOf(context)) _hop.forward(from: 0);
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onTap != null,
      label: 'Doodle',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null ? null : _tap,
        child: SizedBox(
          width: widget.size,
          height: widget.size * 1.2,
          child: CustomPaint(
            painter: _MascotPainter(
              mood: widget.mood,
              wearing: widget.wearing,
              idle: _idle,
              hop: _hop,
            ),
          ),
        ),
      ),
    );
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.mood,
    required this.wearing,
    required this.idle,
    required this.hop,
  }) : super(repaint: Listenable.merge([idle, hop]));

  final MascotMood mood;
  final List<WardrobeItem> wearing;
  final Animation<double> idle;
  final Animation<double> hop;

  static const Color _body = GameColors.purple;
  static const _belly = Color(0xFFD9B8FF);
  static const _ink = Color(0xFF3B2A4D);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final r = w * 0.34;
    final t = idle.value;
    final sleepy = mood == MascotMood.sleepy;
    final bounce = math.sin(t * 2 * math.pi) * r * (sleepy ? 0.02 : 0.05);
    final jump = -math.sin(hop.value * math.pi) * r * 0.45;
    final c = Offset(w / 2, size.height - r * 1.25 + bounce + jump);

    // Shadow on the ground shrinks while hopping.
    final shadowScale = 1 - hop.value * 0.3 * math.sin(hop.value * math.pi);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, size.height - r * 0.12),
        width: r * 1.6 * shadowScale,
        height: r * 0.28 * shadowScale,
      ),
      Paint()..color = const Color(0x33000000),
    );

    final dark = GameColors.darken(_body, 0.2);
    // Feet.
    final foot = Paint()..color = dark;
    for (final dx in [-0.42, 0.42]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(r * dx, r * 0.92),
          width: r * 0.62,
          height: r * 0.34,
        ),
        foot,
      );
    }

    // Arms (drawn first so the body overlaps their roots).
    final wave = math.sin(t * 4 * math.pi);
    // Canvas angles: an arm hangs straight down at 0; negative swings the
    // right arm out and up, positive swings the left arm out and up.
    double armAngle(bool right) => switch (mood) {
      MascotMood.cheer => right ? -2.5 + wave * 0.2 : 2.5 - wave * 0.2,
      MascotMood.sleepy => right ? -0.15 : 0.15,
      MascotMood.happy => right ? -2.2 + wave * 0.4 : 0.35,
    };
    for (final right in [false, true]) {
      final root = c + Offset(r * (right ? 0.82 : -0.82), r * 0.05);
      canvas
        ..save()
        ..translate(root.dx, root.dy)
        ..rotate(armAngle(right));
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-r * 0.14, 0, r * 0.28, r * 0.62),
            Radius.circular(r * 0.14),
          ),
          Paint()..color = _body,
        )
        ..restore();
    }

    // Antenna with a crayon tip; a hat or flower takes its place.
    final hatOn = wearing.any((i) => i.slot == WardrobeSlot.head);
    final tipBase = c + Offset(r * 0.18, -r * 1.35);
    if (!hatOn) {
      canvas
        ..drawLine(
          c + Offset(0, -r * 0.9),
          tipBase,
          Paint()
            ..color = dark
            ..strokeWidth = r * 0.09
            ..strokeCap = StrokeCap.round,
        )
        ..drawPath(
          Path()
            ..moveTo(tipBase.dx - r * 0.13, tipBase.dy)
            ..lineTo(tipBase.dx + r * 0.13, tipBase.dy)
            ..lineTo(tipBase.dx + r * 0.13, tipBase.dy - r * 0.18)
            ..lineTo(tipBase.dx, tipBase.dy - r * 0.38)
            ..lineTo(tipBase.dx - r * 0.13, tipBase.dy - r * 0.18)
            ..close(),
          Paint()..color = GameColors.pink,
        );
    }

    // Body with a soft highlight and belly.
    final bodyRect = Rect.fromCircle(center: c, radius: r);
    canvas
      ..drawOval(bodyRect.inflate(r * 0.04), Paint()..color = dark)
      ..drawOval(
        bodyRect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.45),
            radius: 1.1,
            colors: [GameColors.lighten(_body, 0.12), _body],
          ).createShader(bodyRect),
      )
      ..drawOval(
        Rect.fromCenter(
          center: c + Offset(0, r * 0.42),
          width: r * 1.1,
          height: r * 0.8,
        ),
        Paint()..color = _belly,
      );

    // Eyes: open with a glint, shut in a blink or when sleepy.
    final blink = !sleepy && t > 0.9 && t < 0.95;
    final eyeY = c.dy - r * 0.2;
    for (final dx in [-0.36, 0.36]) {
      final e = Offset(c.dx + r * dx, eyeY);
      if (sleepy || blink) {
        canvas.drawArc(
          Rect.fromCenter(center: e, width: r * 0.36, height: r * 0.26),
          0.2,
          math.pi - 0.4,
          false,
          Paint()
            ..color = _ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.07
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas
        ..drawOval(
          Rect.fromCenter(center: e, width: r * 0.42, height: r * 0.5),
          Paint()..color = Colors.white,
        )
        ..drawCircle(e + Offset(0, r * 0.05), r * 0.14, Paint()..color = _ink)
        ..drawCircle(
          e + Offset(r * 0.05, -r * 0.02),
          r * 0.05,
          Paint()..color = Colors.white,
        );
    }

    // Cheeks.
    final cheek = Paint()..color = const Color(0x66FF6FAE);
    canvas
      ..drawCircle(c + Offset(-r * 0.62, r * 0.12), r * 0.13, cheek)
      ..drawCircle(c + Offset(r * 0.62, r * 0.12), r * 0.13, cheek);

    // Mouth.
    final mouthC = c + Offset(0, r * 0.12);
    if (mood == MascotMood.cheer) {
      final mouth = Path()
        ..moveTo(mouthC.dx - r * 0.24, mouthC.dy - r * 0.02)
        ..quadraticBezierTo(
          mouthC.dx,
          mouthC.dy + r * 0.5,
          mouthC.dx + r * 0.24,
          mouthC.dy - r * 0.02,
        )
        ..close();
      canvas
        ..drawPath(mouth, Paint()..color = _ink)
        ..drawCircle(
          mouthC + Offset(0, r * 0.2),
          r * 0.08,
          Paint()..color = GameColors.pink,
        );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: mouthC,
          width: r * (sleepy ? 0.22 : 0.42),
          height: r * (sleepy ? 0.14 : 0.3),
        ),
        0.25,
        math.pi - 0.5,
        false,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.07
          ..strokeCap = StrokeCap.round,
      );
    }

    // Wardrobe items last, over the face and belly (FR-RWD-03).
    for (final item in wearing) {
      paintWearable(canvas, item.style, wearableColor(item.rgb), c, r);
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.mood != mood || !listEquals(old.wearing, wearing);
}
