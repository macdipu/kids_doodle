import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';

const _colors = [
  Color(0xFFE53935),
  Color(0xFF43A047),
  Color(0xFF1E88E5),
  Color(0xFFFDD835),
  Color(0xFF8E24AA),
  Color(0xFFFF8F00),
];

/// A collectable sticker: the card's face (its glyph, or its picture) on a
/// coloured star badge. [locked] shows the greyed outline of one not yet
/// earned.
class StickerBadge extends StatelessWidget {
  const StickerBadge({
    required this.card,
    this.size = 96,
    this.locked = false,
    super.key,
  });

  final ContentCard card;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = locked
        ? const Color(0xFFE0E0E0)
        : _colors[card.order % _colors.length];
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.star_rounded, size: size, color: color),
          if (!locked)
            Padding(
              padding: EdgeInsets.only(top: size * 0.04),
              child: card.isPicture || card.isShape
                  ? CardFace(card, size: size * 0.46)
                  : CardFace(card, size: size * 0.38, plain: true),
            ),
        ],
      ),
    );
  }
}
