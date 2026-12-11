// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trace_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
///
/// On completion the result is saved through ProgressService. Audio cues
/// are not wired yet.

@ProviderFor(TraceController)
final traceControllerProvider = TraceControllerFamily._();

/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
///
/// On completion the result is saved through ProgressService. Audio cues
/// are not wired yet.
final class TraceControllerProvider
    extends $NotifierProvider<TraceController, TraceViewState> {
  /// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
  ///
  /// On completion the result is saved through ProgressService. Audio cues
  /// are not wired yet.
  TraceControllerProvider._({
    required TraceControllerFamily super.from,
    required (String, TraceMode) super.argument,
  }) : super(
         retry: null,
         name: r'traceControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$traceControllerHash();

  @override
  String toString() {
    return r'traceControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TraceController create() => TraceController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TraceViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TraceViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TraceControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$traceControllerHash() => r'616cc6e68f84f85b8783c111c174a377f0f39603';

/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
///
/// On completion the result is saved through ProgressService. Audio cues
/// are not wired yet.

final class TraceControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          TraceController,
          TraceViewState,
          TraceViewState,
          TraceViewState,
          (String, TraceMode)
        > {
  TraceControllerFamily._()
    : super(
        retry: null,
        name: r'traceControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
  ///
  /// On completion the result is saved through ProgressService. Audio cues
  /// are not wired yet.

  TraceControllerProvider call(String cardId, TraceMode mode) =>
      TraceControllerProvider._(argument: (cardId, mode), from: this);

  @override
  String toString() => r'traceControllerProvider';
}

/// Owns the [TraceSession] for one card and mode (FR-TRC-03/05/06/07).
///
/// On completion the result is saved through ProgressService. Audio cues
/// are not wired yet.

abstract class _$TraceController extends $Notifier<TraceViewState> {
  late final _$args = ref.$arg as (String, TraceMode);
  String get cardId => _$args.$1;
  TraceMode get mode => _$args.$2;

  TraceViewState build(String cardId, TraceMode mode);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TraceViewState, TraceViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TraceViewState, TraceViewState>,
              TraceViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
