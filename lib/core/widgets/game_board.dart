import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// The white play board that canvases sit on (tracing, coloring, drawing):
/// a thick coloured rim and a solid drop edge, like a board in a game.
/// [child] is clipped to the rounded corners.
class GameBoard extends StatelessWidget {
  const GameBoard({
    required this.child,
    this.rim = GameColors.orange,
    this.color = Colors.white,
    super.key,
  });

  final Widget? child;
  final Color rim;
  final Color color;

  static const _radius = 28.0;
  static const _rimWidth = 6.0;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(_radius + _rimWidth),
        color: rim,
        boxShadow: [
          BoxShadow(color: GameColors.darken(rim), offset: const Offset(0, 7)),
          const BoxShadow(
            color: Color(0x33000000),
            offset: Offset(0, 10),
            blurRadius: 12,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(_rimWidth),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: ColoredBox(color: color, child: child ?? const SizedBox()),
        ),
      ),
    );
  }
}
