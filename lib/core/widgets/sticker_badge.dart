import 'package:material_ui/material_ui.dart';

const _colors = [
  Color(0xFFE53935),
  Color(0xFF43A047),
  Color(0xFF1E88E5),
  Color(0xFFFDD835),
  Color(0xFF8E24AA),
  Color(0xFFFF8F00),
];

/// A collectable sticker: the card's glyph on a coloured star badge.
/// [locked] shows the greyed outline of one not yet earned.
class StickerBadge extends StatelessWidget {
  const StickerBadge({
    required this.glyph,
    required this.colorIndex,
    this.size = 96,
    this.locked = false,
    super.key,
  });

  final String glyph;
  final int colorIndex;
  final double size;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final color = locked
        ? const Color(0xFFE0E0E0)
        : _colors[colorIndex % _colors.length];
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
              child: Text(
                glyph,
                style: TextStyle(
                  fontSize: size * 0.38,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
