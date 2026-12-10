import 'package:freezed_annotation/freezed_annotation.dart';

part 'game_state.freezed.dart';

/// Coarse UI state for the game host. Per-move changes repaint through the
/// controller's `repaint` listenable instead.
@freezed
abstract class GameViewState with _$GameViewState {
  const factory GameViewState({
    @Default(false) bool ready,
    @Default(0) int round,
    @Default(3) int rounds,
    @Default(false) bool done,
    @Default(0) int stars,
  }) = _GameViewState;
}
