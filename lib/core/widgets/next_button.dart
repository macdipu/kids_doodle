import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// Big "next" arrow (icon only). Gently pulses while it can be pressed, so
/// the child sees where to go.
class NextButton extends StatelessWidget {
  const NextButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final button = GameButton(
      key: const Key('next_button'),
      color: GameColors.green,
      width: 104,
      height: 80,
      icon: Icons.arrow_forward_rounded,
      semanticLabel: 'next',
      onPressed: onPressed,
    );
    if (onPressed == null) return button;
    return Bobbing(
      amplitude: 0,
      scale: 0.06,
      period: const Duration(milliseconds: 1400),
      child: button,
    );
  }
}
