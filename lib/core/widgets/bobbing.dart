import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/age_look.dart';
import 'package:smart_kids_doodle/core/widgets/game_motion.dart';

/// Gently floats [child] up and down, so menus feel alive. Still when
/// ambient motion is off (tests, reduce motion).
class Bobbing extends StatefulWidget {
  const Bobbing({
    required this.child,
    this.amplitude = 6,
    this.period = const Duration(milliseconds: 2600),
    this.phase = 0,
    this.scale = 0,
    super.key,
  });

  final Widget child;

  /// Distance moved up and down, in logical pixels.
  final double amplitude;
  final Duration period;

  /// Offset in the cycle (0–1), so neighbours do not move in step.
  final double phase;

  /// Extra breathing scale (e.g. 0.05 grows to 105 %); 0 for none.
  final double scale;

  @override
  State<Bobbing> createState() => _BobbingState();
}

class _BobbingState extends State<Bobbing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (useAmbientMotion(context)) {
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
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        if (!_c.isAnimating) return child!;
        // Livelier for the youngest, calmer for older children (ADR-029).
        final m = AgeLook.motionOf(context);
        final s = math.sin((_c.value + widget.phase) * 2 * math.pi);
        return Transform.translate(
          offset: Offset(0, s * widget.amplitude * m),
          child: widget.scale == 0
              ? child
              : Transform.scale(
                  scale: 1 + widget.scale * m * (s + 1) / 2,
                  child: child,
                ),
        );
      },
    );
  }
}
