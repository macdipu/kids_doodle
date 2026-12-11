import 'package:material_ui/material_ui.dart';

/// How child screens are drawn for the active child's age (ADR-029): set
/// once above the router and read by `GameScene` (size) and `Bobbing`
/// (motion). Defaults to today's look when absent (tests, Parent Zone).
class AgeLook extends InheritedWidget {
  const AgeLook({
    required super.child,
    this.scale = 1,
    this.motion = 1,
    super.key,
  });

  /// Child screens are laid out this much bigger.
  final double scale;

  /// Multiplies looping motion.
  final double motion;

  static AgeLook? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AgeLook>();

  static double scaleOf(BuildContext context) => maybeOf(context)?.scale ?? 1;

  static double motionOf(BuildContext context) => maybeOf(context)?.motion ?? 1;

  @override
  bool updateShouldNotify(AgeLook old) =>
      old.scale != scale || old.motion != motion;
}

/// Lays [child] out on a smaller logical canvas and scales it up to fill
/// the space, so every button, card and gap grows by [scale] and hit
/// testing follows. Safe-area padding shrinks to match, so it stays the
/// same on screen.
class AgeScaled extends StatelessWidget {
  const AgeScaled({required this.scale, required this.child, super.key});

  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (scale == 1) return child;
    return LayoutBuilder(
      builder: (context, box) {
        final mq = MediaQuery.of(context);
        final size = box.biggest / scale;
        return FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: MediaQuery(
              data: mq.copyWith(
                size: mq.size / scale,
                padding: mq.padding / scale,
                viewPadding: mq.viewPadding / scale,
                viewInsets: mq.viewInsets / scale,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
