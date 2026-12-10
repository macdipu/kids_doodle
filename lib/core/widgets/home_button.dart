import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Same corner on every child screen (FR-HOME-05).
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: IconButton.filled(
        key: const Key('home_button'),
        iconSize: 40,
        onPressed: () => context.go('/home'),
        icon: const Icon(Icons.home_rounded),
      ),
    );
  }
}
