import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const memoryBoardKey = Key('memory_board');

/// Memory cards: the table of cards. A card turns over on finger down;
/// after a second miss the card to find and its partner glow amber.
class MemoryBoardView extends StatelessWidget {
  const MemoryBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: controller.repaint,
    builder: (context, _, _) {
      final round = controller.memory;
      if (round == null) return const SizedBox.shrink(key: memoryBoardKey);
      final hintId = controller.session?.hintPieceId;
      final hint = hintId == null ? -1 : round.indexOf(hintId);
      final glowing = hint < 0 ? const <int>{} : {hint, round.partnerOf(hint)};
      return Stack(
        key: memoryBoardKey,
        children: [
          for (var i = 0; i < round.cards.length; i++)
            Positioned.fromRect(
              rect: round.cards[i].rect,
              child: GestureDetector(
                key: Key('memory_card_$i'),
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => controller.tapCard(i),
                child: _Card(
                  card: round.cards[i],
                  faceUp: round.isFaceUp(i),
                  matched: round.matched.contains(i),
                  glow: glowing.contains(i) && !round.isFaceUp(i),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _Card extends StatelessWidget {
  const _Card({
    required this.card,
    required this.faceUp,
    required this.matched,
    required this.glow,
  });

  final MemoryCard card;
  final bool faceUp;
  final bool matched;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(card.size * 0.14);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: faceUp ? const Color(0xFFFFFFFF) : const Color(0xFF1E88E5),
        borderRadius: radius,
        border: Border.all(
          color: glow
              ? const Color(0xFFFFB300)
              : matched
              ? const Color(0xFF43A047)
              : const Color(0xFF1565C0),
          width: glow || matched ? 6 : 3,
        ),
        boxShadow: glow
            ? const [BoxShadow(color: Color(0xAAFFB300), blurRadius: 16)]
            : null,
      ),
      child: faceUp
          ? Padding(
              padding: EdgeInsets.all(card.size * 0.16),
              child: card.isShape
                  ? CustomPaint(painter: _ShapePainter(card.face))
                  : FittedBox(
                      child: Text(
                        card.face,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                    ),
            )
          : Icon(
              Icons.star_rounded,
              size: card.size * 0.45,
              color: const Color(0x66FFFFFF),
            ),
    );
  }
}

class _ShapePainter extends CustomPainter {
  const _ShapePainter(this.shape);

  final String shape;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    shapePath(shape, Offset.zero & size),
    Paint()..color = shapeColors[shape] ?? const Color(0xFF9E9E9E),
  );

  @override
  bool shouldRepaint(_ShapePainter old) => old.shape != shape;
}
