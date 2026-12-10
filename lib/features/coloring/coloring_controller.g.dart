// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coloring_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
/// inside the region where the stroke started (FR-COL-02). Work is
/// autosaved (3 s after the last change, on leaving and on app pause) and
/// resumed the next time the page opens. Filling every region, or tapping
/// done once something is painted, saves the Color step and moves on to the
/// reward.

@ProviderFor(ColoringController)
final coloringControllerProvider = ColoringControllerFamily._();

/// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
/// inside the region where the stroke started (FR-COL-02). Work is
/// autosaved (3 s after the last change, on leaving and on app pause) and
/// resumed the next time the page opens. Filling every region, or tapping
/// done once something is painted, saves the Color step and moves on to the
/// reward.
final class ColoringControllerProvider
    extends $NotifierProvider<ColoringController, ColoringViewState> {
  /// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
  /// inside the region where the stroke started (FR-COL-02). Work is
  /// autosaved (3 s after the last change, on leaving and on app pause) and
  /// resumed the next time the page opens. Filling every region, or tapping
  /// done once something is painted, saves the Color step and moves on to the
  /// reward.
  ColoringControllerProvider._({
    required ColoringControllerFamily super.from,
    required (String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'coloringControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$coloringControllerHash();

  @override
  String toString() {
    return r'coloringControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  ColoringController create() => ColoringController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ColoringViewState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ColoringViewState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ColoringControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$coloringControllerHash() =>
    r'27f2ff8689cbb00465430e044812176fc41a3f01';

/// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
/// inside the region where the stroke started (FR-COL-02). Work is
/// autosaved (3 s after the last change, on leaving and on app pause) and
/// resumed the next time the page opens. Filling every region, or tapping
/// done once something is painted, saves the Color step and moves on to the
/// reward.

final class ColoringControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ColoringController,
          ColoringViewState,
          ColoringViewState,
          ColoringViewState,
          (String, String?)
        > {
  ColoringControllerFamily._()
    : super(
        retry: null,
        name: r'coloringControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
  /// inside the region where the stroke started (FR-COL-02). Work is
  /// autosaved (3 s after the last change, on leaving and on app pause) and
  /// resumed the next time the page opens. Filling every region, or tapping
  /// done once something is painted, saves the Color step and moves on to the
  /// reward.

  ColoringControllerProvider call(String pageId, String? cardId) =>
      ColoringControllerProvider._(argument: (pageId, cardId), from: this);

  @override
  String toString() => r'coloringControllerProvider';
}

/// Coloring for one page: tap fill (FR-COL-01/07/09) and a brush that stays
/// inside the region where the stroke started (FR-COL-02). Work is
/// autosaved (3 s after the last change, on leaving and on app pause) and
/// resumed the next time the page opens. Filling every region, or tapping
/// done once something is painted, saves the Color step and moves on to the
/// reward.

abstract class _$ColoringController extends $Notifier<ColoringViewState> {
  late final _$args = ref.$arg as (String, String?);
  String get pageId => _$args.$1;
  String? get cardId => _$args.$2;

  ColoringViewState build(String pageId, String? cardId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ColoringViewState, ColoringViewState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ColoringViewState, ColoringViewState>,
              ColoringViewState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
