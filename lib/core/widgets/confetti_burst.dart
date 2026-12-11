import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// One burst of confetti that falls once and stops (no loop), for rewards.
/// Paints nothing when animations are off.
class ConfettiBurst extends StatelessWidget {
  const ConfettiBurst({this.pieces = 70, this.seed = 1, super.key});

  final int pieces;
  final int seed;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2600),
        builder: (context, t, _) => CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(t, pieces, seed),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.pieces, this.seed);

  final double t;
  final int pieces;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final rng = math.Random(seed);
    final unit = math.min(size.width, size.height);
    final fade = t < 0.75 ? 1.0 : (1 - t) / 0.25;
    for (var i = 0; i < pieces; i++) {
      // Each piece shoots up from the centre, then falls with gravity.
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * math.pi * 1.1;
      final speed = unit * (0.7 + rng.nextDouble() * 0.7);
      final x = size.width / 2 + math.cos(angle) * speed * t;
      final y =
          size.height * 0.45 + math.sin(angle) * speed * t + unit * 1.4 * t * t;
      final color = GameColors.cycle[i % GameColors.cycle.length];
      final spin = t * 12 * (rng.nextBool() ? 1 : -1) + rng.nextDouble() * 6;
      final w = unit * (0.012 + rng.nextDouble() * 0.012);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(spin);
      final paint = Paint()..color = color.withValues(alpha: fade);
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: w, height: w * 1.8),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, w * 0.6, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
