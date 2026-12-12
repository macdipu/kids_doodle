import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/game_host/game_host_controller.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/balloon_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/bubble_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/dot_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/drag_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/game_demo_overlay.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/memory_board_view.dart';
import 'package:smart_kids_doodle/features/game_host/widgets/word_picture_board_view.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Play step: hosts a card's game (a drag game or memory cards). Icons only (no text for children):
/// home top-left, round dots top-centre, the board below.
class GameHostScreen extends ConsumerWidget {
  const GameHostScreen({required this.cardId, super.key});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = gameHostControllerProvider(cardId);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    ref.listen(lastCompletionProvider, (_, next) {
      if (next != null && next.cardId == cardId) context.go('/reward');
    });

    // Any touch stops the demo hand at once and restarts the idle wait
    // (ADR-070); the touch still reaches the board and buttons.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => controller.touched(),
      onPointerUp: (_) => controller.touched(),
      child: Scaffold(
        body: GameScene(
          animated: false,
          child: SafeArea(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 96, 16, 16),
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final size = box.biggest;
                        scheduleMicrotask(() => controller.layout(size));
                        // A soft play mat so pieces read against the sky; the
                        // demo hand plays over the board (ADR-070).
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0x8CFFFFFF),
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: Colors.white, width: 4),
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(child: _board(controller)),
                              Positioned.fill(
                                child: GameDemoOverlay(controller: controller),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const Positioned(top: 16, left: 16, child: HomeButton()),
                Positioned(
                  top: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x33000000),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        child: state.done
                            ? StarMeter(stars: state.stars)
                            : _RoundDots(
                                done: state.round,
                                total: state.rounds,
                              ),
                      ),
                    ),
                  ),
                ),
                if (state.done)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: NextButton(
                      onPressed: () => context.go(
                        afterStepRoute(ref, cardId, StepType.play),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The board widget for the round's kind of game.
  static Widget _board(GameHostController controller) => controller.dots != null
      ? DotBoardView(controller: controller)
      : controller.bubbles != null
      ? BubbleBoardView(controller: controller)
      : controller.balloons != null
      ? BalloonBoardView(controller: controller)
      : controller.memory != null
      ? MemoryBoardView(controller: controller)
      : controller.wordPicture != null
      ? WordPictureBoardView(controller: controller)
      : DragBoardView(controller: controller);
}

class _RoundDots extends StatelessWidget {
  const _RoundDots({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('round_dots'),
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              i < done ? Icons.circle : Icons.circle_outlined,
              size: 30,
              color: i < done ? GameColors.yellow : Colors.white,
              shadows: const [
                Shadow(color: Color(0x55000000), offset: Offset(0, 2)),
              ],
            ),
          ),
      ],
    );
  }
}
