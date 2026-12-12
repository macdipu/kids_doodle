import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';

/// A hand that taps the air, placed next to the thing a child should press
/// next. It ignores touches, so the button under it still gets them. Still
/// when ambient motion is off.
class PointingHand extends StatefulWidget {
  const PointingHand({this.size = 64, this.tapping = true, super.key});

  /// Where the fingertip is, as a fraction of [size] from the top left: a
  /// widget that moves the hand puts this point on its target.
  static const tip = Offset(0.4, 0.1);

  final double size;

  /// Taps the air on its own. Off when something else moves the hand (a
  /// game's demo hand, ADR-070).
  final bool tapping;

  @override
  State<PointingHand> createState() => _PointingHandState();
}

class _PointingHandState extends State<PointingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.tapping && useAmbientMotion(context)) {
      if (!_c.isAnimating) _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          // Moves in, presses (shrinks a little), moves back out.
          final s = math.sin(_c.value * 2 * math.pi);
          return Transform.translate(
            offset: Offset(s * widget.size * 0.12, s * widget.size * 0.12),
            child: Transform.scale(scale: 1 - 0.08 * (1 - s) / 2, child: child),
          );
        },
        child: Icon(
          Icons.touch_app_rounded,
          size: widget.size,
          color: Colors.white,
          shadows: const [
            Shadow(
              color: Color(0x88000000),
              offset: Offset(0, 3),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    );
  }
}
