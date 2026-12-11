import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';

/// The letters of a word being traced (FR-CNT-01): finished letters green,
/// the one being traced raised in orange, the rest pale. Letters are the
/// content being learnt, like the big glyph, not instructions.
class WordStrip extends StatelessWidget {
  const WordStrip({required this.letters, required this.current, super.key});

  final List<String> letters;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < letters.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedScale(
              scale: i == current ? 1.15 : 1,
              duration: const Duration(milliseconds: 200),
              child: Container(
                key: Key('word_letter_$i'),
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i < current
                      ? GameColors.green
                      : i == current
                      ? GameColors.orange
                      : const Color(0x66FFFFFF),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Text(
                  letters[i],
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    height: 1,
                    color: i <= current ? Colors.white : GameColors.ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
