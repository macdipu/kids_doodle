import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const wordPictureBoardKey = Key('word_picture_board');

/// Word to picture: the word in big letters at the top (a tap says it
/// again) and the pictures below. A wrong picture fades; after a second
/// miss the right one glows amber; the right one turns green.
class WordPictureBoardView extends StatelessWidget {
  const WordPictureBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: controller.repaint,
    builder: (context, _, _) {
      final round = controller.wordPicture;
      if (round == null) {
        return const SizedBox.shrink(key: wordPictureBoardKey);
      }
      final hint = controller.session?.hintPieceId;
      return Stack(
        key: wordPictureBoardKey,
        children: [
          Positioned.fromRect(
            rect: round.wordRect.deflate(16),
            child: GestureDetector(
              key: const Key('word_picture_word'),
              behavior: HitTestBehavior.opaque,
              onTap: controller.sayWord,
              child: round.sequence != null
                  ? _Sequence(
                      cards: [
                        for (final c in round.sequence!)
                          c ?? (round.isComplete ? round.answer : null),
                      ],
                    )
                  : _Word(
                      cardId: round.prompt == null && round.sound == null
                          ? round.word
                          : null,
                    ),
            ),
          ),
          for (var i = 0; i < round.choices.length; i++)
            Positioned.fromRect(
              rect: round.choices[i].rect,
              child: GestureDetector(
                key: Key('word_choice_$i'),
                behavior: HitTestBehavior.opaque,
                onTapDown: (_) => controller.tapChoice(i),
                child: _Choice(
                  choice: round.choices[i],
                  faded: round.tried.contains(i),
                  right: round.isComplete && i == round.answerIndex,
                  glow: !round.isComplete && round.choices[i].id == hint,
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Cards in a row on orange tiles; a gap (null) is an empty white slot.
class _Sequence extends ConsumerWidget {
  const _Sequence({required this.cards});

  final List<String?> cards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(contentRepositoryProvider).value;
    return Center(
      child: FittedBox(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, id) in cards.indexed)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Container(
                  key: Key('sequence_$i'),
                  width: 120,
                  height: 120,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: id == null ? GameColors.white : GameColors.orange,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: id == null ? GameColors.gold : Colors.white,
                      width: 6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: GameColors.darken(
                          id == null ? GameColors.white : GameColors.orange,
                        ),
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: switch (id == null ? null : repo?.card(id)) {
                    final card? => FittedBox(
                      child: CardFace(card, plain: true, size: 72),
                    ),
                    null => const SizedBox.shrink(),
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The word's letters on an orange pill.
class _Word extends ConsumerWidget {
  const _Word({required this.cardId});

  /// Null shows a speaker (the round asks a question instead).
  final String? cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = cardId;
    final card = id == null
        ? null
        : ref.watch(contentRepositoryProvider).value?.card(id);
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: GameColors.orange,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [
            BoxShadow(
              color: GameColors.darken(GameColors.orange),
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: card == null
              ? const Icon(
                  Icons.volume_up_rounded,
                  size: 64,
                  color: Colors.white,
                )
              : FittedBox(child: CardFace(card, plain: true, size: 72)),
        ),
      ),
    );
  }
}

class _Choice extends ConsumerWidget {
  const _Choice({
    required this.choice,
    required this.faded,
    required this.right,
    required this.glow,
  });

  final WordChoice choice;
  final bool faded;
  final bool right;
  final bool glow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref
        .watch(contentRepositoryProvider)
        .value
        ?.card(choice.cardId);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: faded ? 0.35 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: right ? 1.08 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.all(choice.size * 0.12),
          decoration: BoxDecoration(
            color: GameColors.white,
            borderRadius: BorderRadius.circular(choice.size * 0.18),
            border: Border.all(
              color: right
                  ? GameColors.green
                  : glow
                  ? GameColors.gold
                  : GameColors.white,
              width: right || glow ? 7 : 4,
            ),
            boxShadow: [
              if (glow)
                const BoxShadow(color: Color(0xAAFFB300), blurRadius: 16),
              const BoxShadow(color: Color(0x33000000), offset: Offset(0, 6)),
            ],
          ),
          child: card == null
              ? const SizedBox.shrink()
              : FittedBox(child: CardFace(card)),
        ),
      ),
    );
  }
}
