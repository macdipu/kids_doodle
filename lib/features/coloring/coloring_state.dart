import 'package:freezed_annotation/freezed_annotation.dart';

part 'coloring_state.freezed.dart';

/// Coarse UI state; fills themselves live in the session and the painter
/// repaints from the controller's listenable.
@freezed
abstract class ColoringViewState with _$ColoringViewState {
  const factory ColoringViewState({
    @Default(false) bool ready,
    @Default(0) int selectedColor,
    @Default(false) bool canUndo,
    @Default(false) bool complete,
  }) = _ColoringViewState;
}
