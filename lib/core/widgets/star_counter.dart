import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// Game-style score pill: a big star and the child's star count.
class StarCounter extends StatelessWidget {
  const StarCounter({required this.stars, this.countKey, super.key});

  final int stars;

  /// Key for the number, so tests can read it.
  final Key? countKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.only(left: 6, right: 20),
      decoration: BoxDecoration(
        color: const Color(0xCC000000).withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 52,
            color: GameColors.yellow,
            shadows: [Shadow(color: Color(0xFFE08E00), offset: Offset(0, 3))],
          ),
          const SizedBox(width: 4),
          Text(
            '$stars',
            key: countKey,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              shadows: [Shadow(color: Color(0x66000000), offset: Offset(0, 2))],
            ),
          ),
        ],
      ),
    );
  }
}
