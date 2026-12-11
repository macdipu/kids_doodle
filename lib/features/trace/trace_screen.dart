import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/handedness.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';
import 'package:smart_kids_doodle/core/widgets/game_board.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';
import 'package:smart_kids_doodle/features/trace/trace_controller.dart';
import 'package:smart_kids_doodle/features/trace/widgets/ink_picker.dart';
import 'package:smart_kids_doodle/features/trace/widgets/ink_swatch.dart';
import 'package:smart_kids_doodle/features/trace/widgets/trace_painter.dart';
import 'package:smart_kids_doodle/features/trace/widgets/word_strip.dart';

const traceCanvasKey = Key('trace_canvas');
const inkButtonKey = Key('ink_button');
const memoryHintKey = Key('memory_hint_button');

/// Trace step. Icons only (no text for children): home button top-left,
/// three stars top-centre, glyph canvas in the middle.
class TraceScreen extends ConsumerWidget {
  const TraceScreen({required this.cardId, required this.mode, super.key});

  final String cardId;
  final TraceMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = traceControllerProvider(cardId, mode);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    // Left-handed children get the bottom corner buttons mirrored; Home
    // and the ink button keep their places (ADR-053).
    final leftHanded = watchLeftHanded(ref);
    // A word (CAT) is traced letter by letter; a strip shows the letters
    // with the one being traced raised (FR-CNT-01).
    // Watched always, not only for words: if this screen opens before the
    // packs have loaded, the rebuild lays the strokes out once they arrive
    // (otherwise the board stays empty).
    final repo = ref.watch(contentRepositoryProvider).value;
    final word = state.letterCount > 1 ? repo?.card(cardId)?.display : null;

    // Once the result is saved, celebrate (FR-TRC-10). If saving failed the
    // next arrow still returns to the hub.
    ref.listen(lastCompletionProvider, (_, next) {
      if (next != null && next.cardId == cardId) context.go('/reward');
    });

    return Scaffold(
      body: GameScene(
        animated: false,
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    word == null ? 96 : 168,
                    16,
                    16,
                  ),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GameBoard(
                        rim: GameColors.green,
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final size = box.biggest;
                            scheduleMicrotask(() => controller.layout(size));
                            return Listener(
                              key: traceCanvasKey,
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (e) => controller.pointerDown(
                                e.pointer,
                                e.localPosition,
                              ),
                              onPointerMove: (e) => controller.pointerMove(
                                e.pointer,
                                e.localPosition,
                              ),
                              onPointerUp: (e) =>
                                  controller.pointerUp(e.pointer),
                              onPointerCancel: (e) =>
                                  controller.pointerUp(e.pointer),
                              child: RepaintBoundary(
                                child: CustomPaint(
                                  size: Size.infinite,
                                  painter: TracePainter(
                                    session: controller.session,
                                    ink: controller.inkRenderer,
                                    repaint: controller.repaint,
                                    hintHand: () => controller.hintHand,
                                    cueProgress: () => controller.cueProgress,
                                    memory: controller.memory,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              // The ink button shows the current ink (FR-TRC-09).
              Positioned(
                top: 16,
                right: 16,
                child: GameButton(
                  key: inkButtonKey,
                  circle: true,
                  color: GameColors.white,
                  semanticLabel: 'ink',
                  onPressed: controller.openInkPicker,
                  child: InkSwatch(ink: state.ink, size: 46),
                ),
              ),
              if (word != null)
                Positioned(
                  top: 92,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: WordStrip(
                      letters: word.characters.toList(),
                      current: state.letterIndex,
                    ),
                  ),
                ),
              Positioned(
                top: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x33000000),
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: StarMeter(stars: state.stars),
                    ),
                  ),
                ),
              ),
              if (state.status == TraceStatus.letterDone &&
                  state.letterIndex == state.letterCount - 1)
                Positioned(
                  left: leftHanded ? 16 : null,
                  right: leftHanded ? null : 16,
                  bottom: 16,
                  child: NextButton(
                    onPressed: () => context.go(
                      afterStepRoute(
                        ref,
                        cardId,
                        // Memory trace counts as free trace (ADR-050).
                        mode == TraceMode.free || mode == TraceMode.memory
                            ? StepType.freeTrace
                            : StepType.dotTrace,
                      ),
                    ),
                  ),
                ),
              // Memory trace (FR-TRC-06): a hint flashes the letter for 1 s.
              // Greyed while the letter is being shown.
              if (mode == TraceMode.memory &&
                  state.status != TraceStatus.letterDone)
                Positioned(
                  left: leftHanded ? null : 16,
                  right: leftHanded ? 16 : null,
                  bottom: 16,
                  child: GameButton(
                    key: memoryHintKey,
                    circle: true,
                    width: 80,
                    height: 80,
                    color: GameColors.yellow,
                    icon: Icons.lightbulb_rounded,
                    semanticLabel: 'hint',
                    onPressed: state.ready && !state.memoryIntro
                        ? controller.showMemoryHint
                        : null,
                  ),
                ),
              if (state.inkPickerOpen)
                Positioned.fill(
                  child: InkPicker(
                    current: state.ink,
                    onPick: (ink) => unawaited(controller.pickInk(ink)),
                    onClose: controller.closeInkPicker,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
