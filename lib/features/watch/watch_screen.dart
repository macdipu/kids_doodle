import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/word_animator.dart';
import 'package:smart_kids_doodle/core/widgets/game_board.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_hub/step_recorder.dart';
import 'package:smart_kids_doodle/features/trace/widgets/word_strip.dart';
import 'package:smart_kids_doodle/features/watch/watch_painter.dart';

const watchCanvasKey = Key('watch_canvas');

/// Step 2 (FR-TRC-02): a hand writes the letter in stroke order. Replay works.
/// A word (FR-CNT-01) is written letter by letter on the same board, as it
/// is traced: a strip shows the letters with the one being written raised,
/// and each letter's name is spoken as the hand starts it.
class WatchScreen extends ConsumerStatefulWidget {
  const WatchScreen({required this.cardId, super.key});

  final String cardId;

  @override
  ConsumerState<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends ConsumerState<WatchScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..addListener(_onTick);
  final _clock = Stopwatch()..start();
  WordAnimator? _animator;
  Size? _size;

  /// A word's letters as shown; empty for a single letter.
  List<String> _letters = const [];

  /// The letter cards of [_letters], whose names are spoken.
  List<String> _letterIds = const [];

  /// Letter on the board; the letter count once the word is finished.
  int _letter = -1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _build(Size size) {
    if (_size == size && _animator != null) return;
    final repo = ref.read(contentRepositoryProvider).value;
    final card = repo?.card(widget.cardId);
    final sets = repo?.traceSets(widget.cardId) ?? const [];
    if (card == null || sets.isEmpty) return; // card hidden: fail silently
    _size = size;
    _letterIds = card.letters;
    _letters = card.letters.isEmpty
        ? const []
        : [for (final id in card.letters) repo!.card(id)?.display ?? ''];
    _animator = WordAnimator([
      for (final set in sets)
        [for (final s in set.strokes) StrokeGeometry.fromStroke(s, size)],
    ]);
    _controller.duration = Duration(
      milliseconds: (_animator!.totalSeconds * 1000).round().clamp(1, 600000),
    );
    _replay();
  }

  void _replay() {
    _letter = -1;
    _controller.forward(from: 0);
    _onTick();
  }

  /// Moves the strip on and says each letter of a word as it starts.
  void _onTick() {
    final animator = _animator;
    if (animator == null || _letters.isEmpty) return;
    final f = animator.frameAt(_controller.value * animator.totalSeconds);
    final next = f.finished ? _letters.length : f.letter;
    if (next == _letter) return;
    _letter = next;
    if (next < _letters.length) {
      unawaited(ref.read(voiceProvider).card(_letterIds[next]));
    }
    // Called from the layout pass on the first build; mark after it.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild when content is ready. A word needs room for its strip; decide
    // that here so the board keeps one size and the hand starts only once.
    final isWord =
        ref
            .watch(contentRepositoryProvider)
            .value
            ?.card(widget.cardId)
            ?.letters
            .isNotEmpty ??
        false;
    return Scaffold(
      body: GameScene(
        animated: false,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, isWord ? 168 : 96, 16, 96),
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
              if (_letters.isNotEmpty)
                Positioned(
                  top: 92,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: WordStrip(
                      letters: _letters,
                      current: _letter.clamp(0, _letters.length),
                    ),
                  ),
                ),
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
