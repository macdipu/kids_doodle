// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'drawing_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Owns one drawing: pointer handling, tools, undo/redo, replay and
/// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
/// only changes on coarse events.

@ProviderFor(DrawingController)
final drawingControllerProvider = DrawingControllerFamily._();

/// Owns one drawing: pointer handling, tools, undo/redo, replay and
/// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
/// only changes on coarse events.
final class DrawingControllerProvider
    extends $NotifierProvider<DrawingController, DrawingViewState> {
  /// Owns one drawing: pointer handling, tools, undo/redo, replay and
  /// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
  /// only changes on coarse events.
  DrawingControllerProvider._({
    required DrawingControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'drawingControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$drawingControllerHash();

  @override
  String toString() {
    return r'drawingControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DrawingController create() => DrawingController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DrawingViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DrawingViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DrawingControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$drawingControllerHash() => r'bf84eecc077fb7270c1c8cb93dd8e8a537bc6067';

/// Owns one drawing: pointer handling, tools, undo/redo, replay and
/// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
/// only changes on coarse events.

final class DrawingControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          DrawingController,
          DrawingViewState,
          DrawingViewState,
          DrawingViewState,
          String
        > {
  DrawingControllerFamily._()
    : super(
        retry: null,
        name: r'drawingControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Owns one drawing: pointer handling, tools, undo/redo, replay and
  /// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
  /// only changes on coarse events.

  DrawingControllerProvider call(String artworkId) =>
      DrawingControllerProvider._(argument: artworkId, from: this);

  @override
  String toString() => r'drawingControllerProvider';
}

/// Owns one drawing: pointer handling, tools, undo/redo, replay and
/// autosave (FR-DRW-01..06). Strokes repaint through [repaint]; [state]
/// only changes on coarse events.

abstract class _$DrawingController extends $Notifier<DrawingViewState> {
  late final _$args = ref.$arg as String;
  String get artworkId => _$args;

  DrawingViewState build(String artworkId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DrawingViewState, DrawingViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DrawingViewState, DrawingViewState>,
              DrawingViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
