import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';

part 'drawing_state.freezed.dart';

/// Coarse UI state for the drawing pad. Strokes repaint through the
/// controller's `repaint` listenable, not through this state.
@freezed
abstract class DrawingViewState with _$DrawingViewState {
  const factory DrawingViewState({
    @Default(false) bool ready,
    @Default(BrushType.crayon) BrushType brush,
    @Default(0xFFE53935) int color,
    @Default(1) int sizeIndex,
    @Default('star') String shape,
    @Default(false) bool mirror,
    @Default('white') String background,
    @Default(false) bool canUndo,
    @Default(false) bool canRedo,
    @Default(false) bool isEmpty,
    @Default(false) bool replaying,
  }) = _DrawingViewState;
}
