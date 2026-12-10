import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_hint.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';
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

  // Idle hint (FR-TRC-04) and the wrong-stroke pulse (FR-TRC-07).
  Timer? _idle;
  Timer? _anim;
  bool _hintOn = false;
  final _hintClock = Stopwatch();
  final _cueClock = Stopwatch();

  /// How long the wrong-stroke pulse lasts.
  static const cuePulse = Duration(milliseconds: 700);

  /// Painter repaint trigger; ticks on every accepted pointer event.
  final repaint = ValueNotifier<int>(0);

  TraceSession? get session => _session;

  @override
  TraceViewState build(String cardId, TraceMode mode) {
    ref.onDispose(() {
      _idle?.cancel();
      _anim?.cancel();
      repaint.dispose();
    });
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
    // Older children get arrows instead of dots to follow (FR-TRC-04).
    final effective = mode == TraceMode.dotGuide && ageBand == AgeBand.kinder
        ? TraceMode.arrowGuide
        : mode;
    _session = TraceSession(
      strokes: [
        for (final s in set.strokes) StrokeGeometry.fromStroke(s, size),
      ],
      config: TraceConfig.forAge(
        mode: effective,
        ageBand: ageBand,
        glyphHeightPx: size.height * 0.75,
      ),
    );
    _pointer = null;
    _saved = false;
    _clock.reset();
    _stopHint();
    state = const TraceViewState(ready: true);
    repaint.value++;
    _armIdle();
  }

  // ---- Idle hint and cue pulse ------------------------------------------

  /// Where the hint hand is right now, or null when no hint is showing.
  Offset? get hintHand {
    final s = _session;
    if (!_hintOn || s == null) return null;
    return TraceHint.handAt(
      s.strokes[s.activeStroke],
      s.activeArc,
      _hintClock.elapsedMilliseconds / 1000,
    );
  }

  /// 0..1 through the wrong-stroke pulse, or null when none is running.
  double? get cueProgress {
    if (!_cueClock.isRunning) return null;
    final t = _cueClock.elapsed.inMilliseconds / cuePulse.inMilliseconds;
    return t >= 1 ? null : t;
  }

  void _armIdle() {
    _idle?.cancel();
    final s = _session;
    if (s == null || !s.config.guided || s.isComplete) return;
    _idle = Timer(Duration(seconds: s.config.idleHintSeconds), () {
      final cur = _session;
      if (cur == null || cur.status == TraceStatus.tracing || cur.isComplete) {
        return;
      }
      _hintOn = true;
      _hintClock
        ..reset()
        ..start();
      state = state.copyWith(hintActive: true);
      _ensureAnim();
    });
  }

  void _stopHint() {
    _idle?.cancel();
    if (!_hintOn) return;
    _hintOn = false;
    _hintClock.stop();
    if (state.hintActive) state = state.copyWith(hintActive: false);
    repaint.value++;
  }

  /// Ticks the painter while the hint or the pulse is animating.
  void _ensureAnim() {
    _anim ??= Timer.periodic(const Duration(milliseconds: 33), (_) {
      repaint.value++;
      if (!_hintOn && cueProgress == null) {
        _anim?.cancel();
        _anim = null;
      }
    });
  }

  void pointerDown(int pointer, Offset p) {
    final s = _session;
    if (s == null || _pointer != null) return; // single pointer only
    _pointer = pointer;
    _stopHint();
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
    _armIdle();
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
    if (s.cue == TraceCue.wrongStroke) {
      // A gentle pulse on the right starting point, plus a light tap.
      _cueClock
        ..reset()
        ..start();
      _ensureAnim();
      unawaited(HapticFeedback.lightImpact());
    }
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

  Future<void> _save(int stars, int accuracy) => saveCompletion(
    ref,
    cardId: cardId,
    step: mode == TraceMode.free || mode == TraceMode.memory
        ? StepType.freeTrace
        : StepType.dotTrace,
    activity: ActivityType.trace,
    stars: stars,
    accuracy: accuracy.toDouble(),
    durationSec: _clock.elapsed.inSeconds,
  );
}
