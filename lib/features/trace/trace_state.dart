import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

part 'trace_state.freezed.dart';

/// Coarse UI state. Per-move ink changes are NOT stored here; the painter
/// repaints from the controller's `repaint` listenable so a drag does not
/// rebuild the widget tree.
@freezed
abstract class TraceViewState with _$TraceViewState {
  const factory TraceViewState({
    @Default(false) bool ready,
    @Default(TraceStatus.idle) TraceStatus status,
    @Default(0) int activeStroke,
    @Default(TraceCue.none) TraceCue cue,
    // Bumped on every cue so listeners can react to repeats.
    @Default(0) int cueSeq,
    // True while the idle hint hand is showing.
    @Default(false) bool hintActive,
    // 0 until the letter is finished.
    @Default(0) int stars,
    @Default(0) int accuracy,
    // Word cards: which letter is being traced, and how many there are.
    @Default(0) int letterIndex,
    @Default(1) int letterCount,
    // The child's trace ink (FR-TRC-09) and whether its picker is open.
    @Default(BrushType.crayon) BrushType ink,
    @Default(false) bool inkPickerOpen,
    // Memory trace (FR-TRC-06): the letter is being shown and the child
    // waits, or a hint is flashing the guide.
    @Default(false) bool memoryIntro,
    @Default(false) bool memoryHint,
  }) = _TraceViewState;
}
