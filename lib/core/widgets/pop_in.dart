import 'package:material_ui/material_ui.dart';

/// Bouncy scale-in after [delay] ms, for things arriving on screen.
///
/// Starts at 30 % size (faded out) rather than zero, so a button can be
/// tapped from the very first frame.
class PopIn extends StatelessWidget {
  const PopIn({required this.child, this.delay = 0, super.key});

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + delay),
      curve: Interval(delay / (450 + delay), 1, curve: Curves.elasticOut),
      builder: (context, t, child) => Opacity(
        opacity: (t * 4).clamp(0, 1),
        child: Transform.scale(
          scale: (0.3 + 0.7 * t).clamp(0.3, 1.2),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
