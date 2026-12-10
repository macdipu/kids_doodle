import 'package:material_ui/material_ui.dart';

/// Big "next" arrow (icon only).
class NextButton extends StatelessWidget {
  const NextButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 72,
      child: FilledButton(
        key: const Key('next_button'),
        onPressed: onPressed,
        child: const Icon(Icons.arrow_forward_rounded, size: 40),
      ),
    );
  }
}
