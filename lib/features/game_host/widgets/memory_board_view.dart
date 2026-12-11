import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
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

class _Card extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    // A picture or colour card id as the face (picture memory, colour
    // memory) shows its picture.
    final picture = card.isShape
        ? null
        : ref.watch(contentRepositoryProvider).value?.card(card.face);
    final radius = BorderRadius.circular(card.size * 0.14);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: faceUp ? GameColors.white : null,
        // Card backs are glossy purple candy.
        gradient: faceUp
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFC08BF5), GameColors.purple],
              ),
        borderRadius: radius,
        border: Border.all(
          color: glow
              ? GameColors.gold
              : matched
              ? GameColors.green
              : GameColors.white,
          width: glow || matched ? 7 : 4,
        ),
        boxShadow: [
          if (glow) const BoxShadow(color: Color(0xAAFFB300), blurRadius: 16),
          BoxShadow(
            color: faceUp
                ? const Color(0x33000000)
                : GameColors.darken(GameColors.purple),
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: faceUp
          ? Padding(
              padding: EdgeInsets.all(card.size * 0.16),
              child: card.isShape
                  ? CustomPaint(painter: _ShapePainter(card.face))
                  : picture != null && picture.facesOnWhite
                  ? FittedBox(child: CardFace(picture))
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
              color: const Color(0x99FFFFFF),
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
