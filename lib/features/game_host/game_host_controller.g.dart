// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_host_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs one play session of a card's game: builds rounds, feeds pointer
/// events to the [DragBoard], adapts difficulty and saves the result
/// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.

@ProviderFor(GameHostController)
final gameHostControllerProvider = GameHostControllerFamily._();

/// Runs one play session of a card's game: builds rounds, feeds pointer
/// events to the [DragBoard], adapts difficulty and saves the result
/// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.
final class GameHostControllerProvider
    extends $NotifierProvider<GameHostController, GameViewState> {
  /// Runs one play session of a card's game: builds rounds, feeds pointer
  /// events to the [DragBoard], adapts difficulty and saves the result
  /// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.
  GameHostControllerProvider._({
    required GameHostControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'gameHostControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$gameHostControllerHash();

  @override
  String toString() {
    return r'gameHostControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  GameHostController create() => GameHostController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GameViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GameViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is GameHostControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$gameHostControllerHash() =>
    r'208cdae965a55b1f07370b11f01be36d06e7c39e';

/// Runs one play session of a card's game: builds rounds, feeds pointer
/// events to the [DragBoard], adapts difficulty and saves the result
/// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.

final class GameHostControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          GameHostController,
          GameViewState,
          GameViewState,
          GameViewState,
          String
        > {
  GameHostControllerFamily._()
    : super(
        retry: null,
        name: r'gameHostControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Runs one play session of a card's game: builds rounds, feeds pointer
  /// events to the [DragBoard], adapts difficulty and saves the result
  /// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.

  GameHostControllerProvider call(String cardId) =>
      GameHostControllerProvider._(argument: cardId, from: this);

  @override
  String toString() => r'gameHostControllerProvider';
}

/// Runs one play session of a card's game: builds rounds, feeds pointer
/// events to the [DragBoard], adapts difficulty and saves the result
/// (FR-DRG-01..04, FR-GAM-02..04). Failures are silent for the child.

abstract class _$GameHostController extends $Notifier<GameViewState> {
  late final _$args = ref.$arg as String;
  String get cardId => _$args;

  GameViewState build(String cardId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GameViewState, GameViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GameViewState, GameViewState>,
              GameViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
