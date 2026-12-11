import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/tracing/cue_sound_gate.dart';
import 'package:smart_kids_doodle/core/tracing/memory_trace.dart';
import 'package:smart_kids_doodle/core/tracing/stroke_geometry.dart';
import 'package:smart_kids_doodle/core/tracing/trace_config.dart';
import 'package:smart_kids_doodle/core/tracing/trace_hint.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';
import 'package:smart_kids_doodle/core/tracing/trace_scorer.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';
import 'package:smart_kids_doodle/features/reward/save_completion.dart';
import 'package:smart_kids_doodle/features/trace/trace_state.dart';

part 'trace_controller.g.dart';

/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
///
/// On completion the result is saved through ProgressService. The
/// wrong-stroke and off-path cues play soft sound effects (ADR-060).
@riverpod
class TraceController extends _$TraceController {
  TraceSession? _session;
  Size? _size;
  int? _pointer;
  final _clock = Stopwatch();
  bool _saved = false;

  // A word card is traced letter by letter on the same board (FR-CNT-01):
  // [_sets] holds one stroke set per letter (one for a plain letter card).
  List<StrokeSet> _sets = const [];
  int _letter = 0;
  final _letterScores = <TraceScore>[];
  Timer? _advance;

  /// Pause between a finished letter of a word and the next one.
  static const letterPause = Duration(milliseconds: 700);

  // Idle hint (FR-TRC-04) and the wrong-stroke pulse (FR-TRC-07).
  Timer? _idle;
  Timer? _anim;
  bool _hintOn = false;
  final _hintClock = Stopwatch();
  final _cueClock = Stopwatch();

  // Cue sounds (FR-TRC-07, ADR-060), rate-limited against [_cueTime].
  final _cueSounds = CueSoundGate();
  final _cueTime = Stopwatch()..start();

  /// How long the wrong-stroke pulse lasts.
  static const cuePulse = Duration(milliseconds: 700);

  /// Painter repaint trigger; ticks on every accepted pointer event.
  final repaint = ValueNotifier<int>(0);

  /// Paints the child's ink; kept here so its cache outlives the painter.
  final inkRenderer = TraceInkRenderer();

  TraceSession? get session => _session;

  // Memory trace (FR-TRC-06, ADR-050): the show-then-hide timeline.
  MemoryTrace? _memory;
  Timer? _memoryTick;
  Timer? _memoryHintEnd;

  /// Frame step of the memory show; the timeline advances by this much per
  /// tick, so it runs the same under a test's fake clock.
  static const memoryFrame = Duration(milliseconds: 33);

  /// The memory-trace timeline, or null in the other modes.
  MemoryTrace? get memory => _memory;

  @override
  TraceViewState build(String cardId, TraceMode mode) {
    ref.onDispose(() {
      _idle?.cancel();
      _anim?.cancel();
      _advance?.cancel();
      _memoryTick?.cancel();
      _memoryHintEnd?.cancel();
      repaint.dispose();
    });
    // Start with the ink this child picked last time (FR-TRC-09).
    final ink = traceInkOf(
      ref.read(activeProfileProvider).value?.settings.traceBrush ??
          BrushType.crayon,
    );
    inkRenderer.style = ink;
    return TraceViewState(ink: ink);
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
    if (_sets.isEmpty) _sets = repo?.traceSets(cardId) ?? const [];
    if (_sets.isEmpty || size.isEmpty) return; // card hidden: fail silently
    final set = _sets[_letter];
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
    // The clock runs over the whole word.
    if (_letter == 0) _clock.reset();
    _stopHint();
    _startMemory();
    state = TraceViewState(
      ready: true,
      letterIndex: _letter,
      letterCount: _sets.length,
      ink: state.ink,
      inkPickerOpen: state.inkPickerOpen,
      memoryIntro: _memory?.inIntro ?? false,
    );
    repaint.value++;
    _armIdle();
    _sayWhatToDo();
  }

  /// Whether the screen has said what to do yet (once per screen).
  bool _toldWhatToDo = false;

  /// On entry, says what to do with the card's name ("Trace the A! Start
  /// at the orange dot."), so a child who cannot read knows the task before
  /// the idle hand shows it (UX audit 2026-12, FR-TRC-01). A word is
  /// named once, not letter by letter.
  void _sayWhatToDo() {
    if (_toldWhatToDo) return;
    _toldWhatToDo = true;
    final voice = ref.read(voiceProvider);
    final key = switch (mode) {
      TraceMode.free => 'prompt.trace_free',
      TraceMode.memory => 'prompt.trace_memory',
      _ => 'prompt.trace',
    };
    unawaited(voice.line(key, args: {'name': voice.book.cardName(cardId)}));
  }

  // ---- Memory trace (FR-TRC-06) -----------------------------------------

  /// In memory mode, shows the letter being written, then hides it. Each
  /// letter of a word gets its own show.
  void _startMemory() {
    _memoryTick?.cancel();
    _memoryTick = null;
    _memoryHintEnd?.cancel();
    final s = _session;
    if (mode != TraceMode.memory || s == null) {
      _memory = null;
      return;
    }
    final m = _memory = MemoryTrace(s.strokes);
    final step = memoryFrame.inMicroseconds / Duration.microsecondsPerSecond;
    _memoryTick = Timer.periodic(memoryFrame, (t) {
      m.advance(step);
      repaint.value++;
      if (!m.inIntro) {
        t.cancel();
        if (identical(_memoryTick, t)) _memoryTick = null;
        if (identical(_memory, m) && state.memoryIntro) {
          state = state.copyWith(memoryIntro: false);
        }
      }
    });
  }

  /// The hint button: flashes the letter's guide for one second
  /// ([MemoryTrace.hintSeconds]). Nothing happens during the show or once
  /// the letter is written.
  void showMemoryHint() {
    final m = _memory;
    final s = _session;
    if (m == null || s == null || s.isComplete || !m.showHint()) return;
    _memoryHintEnd?.cancel();
    _memoryHintEnd = Timer(
      Duration(milliseconds: (MemoryTrace.hintSeconds * 1000).round()),
      () {
        m.hideHint();
        repaint.value++;
        if (identical(_memory, m)) state = state.copyWith(memoryHint: false);
      },
    );
    state = state.copyWith(memoryHint: true);
    repaint.value++;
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
      if (cur == null ||
          cur.status == TraceStatus.tracing ||
          cur.isComplete ||
          state.inkPickerOpen) {
        return;
      }
      _hintOn = true;
      _hintClock
        ..reset()
        ..start();
      state = state.copyWith(hintActive: true);
      _ensureAnim();
      // The hand is said too, so a child looking away hears it.
      unawaited(ref.read(voiceProvider).line('prompt.trace_hint'));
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
    // While the letter is being shown from memory, the child watches.
    if (_memory?.inIntro ?? false) return;
    _pointer = pointer;
    _stopHint();
    if (!_clock.isRunning && !s.isComplete) _clock.start();
    s.onPointerDown(p);
    _sync();
  }

  void pointerMove(int pointer, Offset p) {
    if (pointer != _pointer) return;
    final s = _session;
    if (s == null) return;
    final wasOffPath = s.offPath;
    s.onPointerMove(p);
    _sync(wasOffPath: wasOffPath);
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
    _advance?.cancel();
    _letter = 0;
    _letterScores.clear();
    state = TraceViewState(ink: state.ink);
    if (s != null) layout(s);
  }

  // ---- Ink picker (FR-TRC-09) -------------------------------------------

  /// Opens the picker. No idle hint while the child is choosing.
  void openInkPicker() {
    _stopHint();
    state = state.copyWith(inkPickerOpen: true);
  }

  void closeInkPicker() {
    state = state.copyWith(inkPickerOpen: false);
    _armIdle();
  }

  /// Switches to [ink], says its name and saves it in the child's settings
  /// so the next trace starts with it. Only the look changes, never the
  /// score. A failed save is retried once, then kept in memory only.
  Future<void> pickInk(BrushType ink) async {
    final pick = traceInkOf(ink);
    inkRenderer.style = pick;
    state = state.copyWith(ink: pick, inkPickerOpen: false);
    repaint.value++;
    _armIdle();
    unawaited(ref.read(voiceProvider).word(pick.name));

    final profile = ref.read(activeProfileProvider).value;
    if (profile == null || profile.settings.traceBrush == pick) return;
    final updated = profile.copyWith(
      settings: profile.settings.copyWith(traceBrush: pick),
    );
    ref.read(activeProfileProvider.notifier).refresh(updated);
    final repo = ref.read(profileRepositoryProvider);
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await repo.updateSettings(updated.id, updated.settings);
        return;
      } on Object catch (e) {
        debugPrint('Saving trace ink failed (attempt ${attempt + 1}): $e');
      }
    }
  }

  void _sync({bool wasOffPath = false}) {
    final s = _session!;
    repaint.value++;
    final score = s.isComplete ? s.score() : null;
    final cueChanged = s.cue != TraceCue.none;
    if (_cueSounds.shouldSound(
      s.cue,
      now: _cueTime.elapsed,
      wasOffPath: wasOffPath,
    )) {
      ref
          .read(sfxProvider)
          .play(s.cue == TraceCue.wrongStroke ? Sfx.nudge : Sfx.drift);
    }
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
      _letterScores.add(score);
      if (_letter < _sets.length - 1) {
        // A word: on to its next letter, same board, after a short pause.
        _advance = Timer(letterPause, () {
          final size = _size;
          if (size == null) return;
          _letter++;
          _size = null;
          layout(size);
        });
        return;
      }
      _clock.stop();
      final total = wordScore(_letterScores);
      unawaited(_save(total.stars, total.accuracy));
    }
  }

  /// One score for a whole word: the mean accuracy and the mean stars
  /// (rounded) of its letters. A single letter keeps its own score.
  static TraceScore wordScore(List<TraceScore> letters) {
    if (letters.length == 1) return letters.single;
    final n = letters.length;
    final accuracy = letters.map((s) => s.accuracy).reduce((a, b) => a + b);
    final stars = letters.map((s) => s.stars).reduce((a, b) => a + b);
    return TraceScore(
      accuracy: (accuracy / n).round(),
      stars: (stars / n).round().clamp(1, 3),
    );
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
