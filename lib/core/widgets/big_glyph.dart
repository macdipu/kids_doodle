import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// A card's glyph, big and chunky: white with a coloured outline and a drop
/// shadow, like a game title. [glyphKey] goes on the filled text.
class BigGlyph extends StatelessWidget {
  const BigGlyph(
    this.text, {
    this.size = 168,
    this.outline = GameColors.orange,
    this.glyphKey,
    super.key,
  });

  final String text;
  final double size;
  final Color outline;
  final Key? glyphKey;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: FontWeight.w900,
      height: 1.1,
    );
    return Stack(
      children: [
        Text(
          text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = size * 0.11
              ..strokeJoin = StrokeJoin.round
              ..color = outline,
            shadows: const [
              Shadow(
                color: Color(0x44000000),
                offset: Offset(0, 8),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        Text(
          text,
          key: glyphKey,
          style: style.copyWith(color: Colors.white),
        ),
      ],
    );
  }
}
