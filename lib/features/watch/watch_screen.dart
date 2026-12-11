import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_animator.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/widgets/game_board.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_hub/step_recorder.dart';
import 'package:smart_kids_doodle/features/watch/watch_painter.dart';

const watchCanvasKey = Key('watch_canvas');

/// Step 2 (FR-TRC-02): a hand writes the letter in stroke order. Replay works.
class WatchScreen extends ConsumerStatefulWidget {
  const WatchScreen({required this.cardId, super.key});

  final String cardId;

  @override
  ConsumerState<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends ConsumerState<WatchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  final _clock = Stopwatch()..start();
  StrokeAnimator? _animator;
  Size? _size;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _build(Size size) {
    if (_size == size && _animator != null) return;
    final set = ref
        .read(contentRepositoryProvider)
        .value
        ?.strokes(widget.cardId);
    if (set == null) return;
    _size = size;
    _animator = StrokeAnimator([
      for (final s in set.strokes) StrokeGeometry.fromStroke(s, size),
    ]);
    _controller.duration = Duration(
      milliseconds: (_animator!.totalSeconds * 1000).round().clamp(1, 600000),
    );
    _replay();
  }

  void _replay() => _controller.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    ref.watch(contentRepositoryProvider); // rebuild when content is ready
    return Scaffold(
      body: GameScene(
        animated: false,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 96, 16, 96),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: GameBoard(
                      rim: GameColors.blue,
                      child: LayoutBuilder(
                        builder: (context, box) {
                          _build(box.biggest);
                          final animator = _animator;
                          return SizedBox.expand(
                            key: watchCanvasKey,
                            child: animator == null
                                ? null
                                : RepaintBoundary(
                                    child: CustomPaint(
                                      painter: WatchPainter(
                                        strokes: animator.strokes,
                                        animator: animator,
                                        progress: _controller,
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
              const Positioned(top: 16, left: 16, child: HomeButton()),
              Positioned(
                left: 16,
                bottom: 16,
                child: GameButton(
                  key: const Key('replay_button'),
                  color: GameColors.orange,
                  icon: Icons.replay_rounded,
                  onPressed: _replay,
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: NextButton(
                  onPressed: () async {
                    await recordStepDone(
                      ref,
                      cardId: widget.cardId,
                      step: StepType.watch,
                      activity: ActivityType.watch,
                      durationSec: _clock.elapsed.inSeconds,
                    );
                    if (context.mounted) {
                      context.go(
                        afterStepRoute(ref, widget.cardId, StepType.watch),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
