import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// Same corner on every child screen (FR-HOME-05).
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return GameButton(
      key: const Key('home_button'),
      color: GameColors.blue,
      icon: Icons.home_rounded,
      semanticLabel: 'home',
      onPressed: () => context.go('/home'),
    );
  }
}
