import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';

part 'coloring_state.freezed.dart';

/// Tap a region to fill it, or paint with a brush that stays inside the
/// region the stroke started in (FR-COL-01, FR-COL-02), or paint freely
/// with the outline staying on top (FR-COL-03), or color by number with the
/// page's own palette (FR-COL-04), or rub a cover off the finished
/// picture (FR-COL-05), or place stickers (FR-COL-06).
enum ColoringTool { fill, brush, paint, numbers, reveal, stickers }

/// Coarse UI state; fills and strokes live in the session and the painter
/// repaints from the controller's listenable.
@freezed
abstract class ColoringViewState with _$ColoringViewState {
  const factory ColoringViewState({
    @Default(false) bool ready,
    @Default(0) int selectedColor,

    /// Colour by number: the chosen index into the page palette.
    @Default(0) int selectedNumber,

    /// The right number to glow after a wrong tap; cleared by the next pick
    /// or correct fill.
    int? hintNumber,

    /// The region that was tapped with the wrong colour; [wrongCount] ticks
    /// so the screen replays the wiggle each time.
    String? wrongRegion,
    @Default(0) int wrongCount,

    /// Ticks on every fill so the screen plays the ripple (FR-COL-01).
    @Default(0) int rippleCount,

    /// Ticks when magic reveal finishes so the screen fades the cover.
    @Default(0) int revealCount,

    /// The mixing pot is open: the next two plain colours go into it.
    @Default(false) bool mixing,

    /// Colours in the open pot so far (0 or 1).
    @Default(<Color>[]) List<Color> pot,

    /// The last mix; selectable as `ColoringController.mixedIndex`.
    Color? mixed,

    /// The pattern swatch's pattern (FR-COL-06); tapping it again when
    /// chosen moves to the next one.
    @Default(PatternKind.stripes) PatternKind pattern,

    /// The sticker the sticker tool places: an index into `stickerShapes`.
    @Default(0) int selectedSticker,
    @Default(ColoringTool.fill) ColoringTool tool,
    @Default(false) bool canUndo,
    @Default(false) bool complete,

    /// Something is painted and the step is not saved yet: the done button
    /// shows, so a brushed page can finish without every region filled.
    @Default(false) bool canFinish,
  }) = _ColoringViewState;
}
