import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';
import 'package:smart_kids_doodle/features/trace/trace_state.dart';

part 'trace_controller.g.dart';

/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/07).
///
/// On completion the result is saved through ProgressService. Audio cues
/// are not wired yet.
@riverpod
class TraceController extends _$TraceController {
  TraceSession? _session;
  Size? _size;
  int? _pointer;
  final _clock = Stopwatch();
  bool _saved = false;

  /// Painter repaint trigger; ticks on every accepted pointer event.
  final repaint = ValueNotifier<int>(0);

  TraceSession? get session => _session;

  @override
  TraceViewState build(String cardId, TraceMode mode) {
    ref.onDispose(repaint.dispose);
    return const TraceViewState();
  }

  /// Builds (or rebuilds) the session for a canvas [size]. Ignored mid-trace.
  void layout(Size size) {
    if (_size == size && _session != null) return;
    final profile = ref.read(activeProfileProvider).value;
    final ageBand =
        profile?.settings.difficultyOverride ??
        profile?.ageBand ??
        AgeBand.preK;
    final repo = ref.read(contentRepositoryProvider).value;
    final set = repo?.strokes(cardId);
    if (set == null || size.isEmpty) return; // card hidden: fail silently
    _size = size;
    _session = TraceSession(
      strokes: [
        for (final s in set.strokes) StrokeGeometry.fromStroke(s, size),
      ],
      config: TraceConfig.forAge(
        mode: mode,
        ageBand: ageBand,
        glyphHeightPx: size.height * 0.75,
      ),
    );
    _pointer = null;
    _saved = false;
    _clock.reset();
    state = const TraceViewState(ready: true);
    repaint.value++;
  }

  void pointerDown(int pointer, Offset p) {
    final s = _session;
    if (s == null || _pointer != null) return; // single pointer only
    _pointer = pointer;
    if (!_clock.isRunning && !s.isComplete) _clock.start();
    s.onPointerDown(p);
    _sync();
  }

  void pointerMove(int pointer, Offset p) {
    if (pointer != _pointer) return;
    _session?.onPointerMove(p);
    _sync();
  }

  void pointerUp(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _session?.onPointerUp();
    _sync();
  }

  /// Start over (e.g. "watch again" / retry).
  void reset() {
    final s = _size;
    _size = null;
    _session = null;
    state = const TraceViewState();
    if (s != null) layout(s);
  }

  void _sync() {
    final s = _session!;
    repaint.value++;
    final score = s.isComplete ? s.score() : null;
    final cueChanged = s.cue != TraceCue.none;
    final next = state.copyWith(
      status: s.status,
      activeStroke: s.activeStroke,
      cue: s.cue,
      cueSeq: cueChanged ? state.cueSeq + 1 : state.cueSeq,
      stars: score?.stars ?? 0,
      accuracy: score?.accuracy ?? 0,
    );
    if (next != state) state = next;
    if (score != null && !_saved) {
      _saved = true;
      _clock.stop();
      unawaited(_save(score.stars, score.accuracy));
    }
  }

  /// Saves once; retries once on failure (docs/TESTING.md). A child never
  /// sees a save error.
  Future<void> _save(int stars, int accuracy) async {
    final profile = ref.read(activeProfileProvider).value;
    if (profile == null) return;
    final now = DateTime.now().toUtc();
    final result = ActivityResult(
      id: 'r${now.microsecondsSinceEpoch}',
      profileId: profile.id,
      cardId: cardId,
      step: mode == TraceMode.free || mode == TraceMode.memory
          ? StepType.freeTrace
          : StepType.dotTrace,
      activity: ActivityType.trace,
      stars: stars,
      accuracy: accuracy.toDouble(),
      durationSec: _clock.elapsed.inSeconds,
      playedAt: now,
    );
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await ref.read(progressServiceProvider).recordResult(result);
        return;
      } on Object catch (e) {
        debugPrint('Saving trace result failed (attempt ${attempt + 1}): $e');
      }
    }
  }
}
