import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';

const bubbleBoardKey = Key('bubble_board');

/// Bubble count: bubbles to pop (each says the count so far), then the
/// numbers along the bottom, which wake up once every bubble has popped.
/// A wrong number fades; after a second miss the right one glows amber.
class BubbleBoardView extends StatelessWidget {
  const BubbleBoardView({required this.controller, super.key});

  final GameHostController controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: controller.repaint,
    builder: (context, _, _) {
      final round = controller.bubbles;
      if (round == null) return const SizedBox.shrink(key: bubbleBoardKey);
      final hint = controller.session?.hintPieceId;
      return Stack(
        key: bubbleBoardKey,
        children: [
          for (var i = 0; i < round.bubbles.length; i++)
            Positioned.fromRect(
              rect: round.bubbleRect(i),
              child: IgnorePointer(
                ignoring: round.popped.contains(i),
                child: GestureDetector(
                  key: Key('bubble_$i'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => controller.tapBubble(i),
                  child: _Bubble(index: i, popped: round.popped.contains(i)),
                ),
              ),
            ),
          for (var i = 0; i < round.choices.length; i++)
            Positioned.fromRect(
              rect: round.choices[i].rect,
              child: IgnorePointer(
                ignoring: !round.counted,
                child: GestureDetector(
                  key: Key('count_choice_$i'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (_) => controller.tapCount(i),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 250),
                    opacity: !round.counted
                        ? 0.3
                        : round.tried.contains(i)
                        ? 0.35
                        : 1,
                    child: _Number(
                      choice: round.choices[i],
                      right: round.isComplete && i == round.answerIndex,
                      glow: !round.isComplete && round.choices[i].id == hint,
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// A soap bubble that grows and fades away when popped.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.index, required this.popped});

  final int index;
  final bool popped;

  static const _tints = [
    Color(0xFF81D4FA),
    Color(0xFFCE93D8),
    Color(0xFFA5D6A7),
    Color(0xFFFFCC80),
    Color(0xFFF48FB1),
  ];

  @override
  Widget build(BuildContext context) {
    final tint = _tints[index % _tints.length];
    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      scale: popped ? 1.4 : 1,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: popped ? 0 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              center: const Alignment(-0.35, -0.4),
              radius: 0.9,
              colors: [Colors.white, tint.withValues(alpha: 0.75)],
            ),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(color: tint.withValues(alpha: 0.5), blurRadius: 12),
            ],
          ),
          child: Align(
            alignment: const Alignment(-0.4, -0.45),
            child: FractionallySizedBox(
              widthFactor: 0.22,
              heightFactor: 0.22,
              child: Transform.rotate(
                angle: -pi / 4,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.all(Radius.elliptical(20, 10)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Number extends ConsumerWidget {
  const _Number({
    required this.choice,
    required this.right,
    required this.glow,
  });

  final WordChoice choice;
  final bool right;
  final bool glow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref
        .watch(contentRepositoryProvider)
        .value
        ?.card(choice.cardId);
    return AnimatedScale(
      duration: const Duration(milliseconds: 200),
      scale: right ? 1.08 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.all(choice.size * 0.16),
        decoration: BoxDecoration(
          color: GameColors.orange,
          borderRadius: BorderRadius.circular(choice.size * 0.22),
          border: Border.all(
            color: right
                ? GameColors.green
                : glow
                ? GameColors.gold
                : Colors.white,
            width: right || glow ? 7 : 5,
          ),
          boxShadow: [
            if (glow) const BoxShadow(color: Color(0xAAFFB300), blurRadius: 16),
            BoxShadow(
              color: GameColors.darken(GameColors.orange),
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: card == null
            ? const SizedBox.shrink()
            : FittedBox(child: CardFace(card, plain: true, size: 72)),
      ),
    );
  }
}
