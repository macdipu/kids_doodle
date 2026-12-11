// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(wardrobeService)
final wardrobeServiceProvider = WardrobeServiceProvider._();

final class WardrobeServiceProvider
    extends
        $FunctionalProvider<WardrobeService, WardrobeService, WardrobeService>
    with $Provider<WardrobeService> {
  WardrobeServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wardrobeServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wardrobeServiceHash();

  @$internal
  @override
  $ProviderElement<WardrobeService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WardrobeService create(Ref ref) {
    return wardrobeService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WardrobeService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WardrobeService>(value),
    );
  }
}

String _$wardrobeServiceHash() => r'7320e1bb9dd83586db5dff0cc2ebc0564ff3e15a';

/// Every wardrobe item, in file order. Empty if the file cannot be read:
/// the wardrobe is then just empty, never an error.

@ProviderFor(wardrobeCatalog)
final wardrobeCatalogProvider = WardrobeCatalogProvider._();

/// Every wardrobe item, in file order. Empty if the file cannot be read:
/// the wardrobe is then just empty, never an error.

final class WardrobeCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WardrobeItem>>,
          List<WardrobeItem>,
          FutureOr<List<WardrobeItem>>
        >
    with
        $FutureModifier<List<WardrobeItem>>,
        $FutureProvider<List<WardrobeItem>> {
  /// Every wardrobe item, in file order. Empty if the file cannot be read:
  /// the wardrobe is then just empty, never an error.
  WardrobeCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wardrobeCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wardrobeCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<WardrobeItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WardrobeItem>> create(Ref ref) {
    return wardrobeCatalog(ref);
  }
}

String _$wardrobeCatalogHash() => r'15cd06d016553e59ac237a0d9a55b7a3686921b3';

/// The active child's stars, owned items and outfit.

@ProviderFor(wardrobeState)
final wardrobeStateProvider = WardrobeStateProvider._();

/// The active child's stars, owned items and outfit.

final class WardrobeStateProvider
    extends
        $FunctionalProvider<
          AsyncValue<WardrobeState>,
          WardrobeState,
          FutureOr<WardrobeState>
        >
    with $FutureModifier<WardrobeState>, $FutureProvider<WardrobeState> {
  /// The active child's stars, owned items and outfit.
  WardrobeStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wardrobeStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wardrobeStateHash();

  @$internal
  @override
  $FutureProviderElement<WardrobeState> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<WardrobeState> create(Ref ref) {
    return wardrobeState(ref);
  }
}

String _$wardrobeStateHash() => r'1f0bfe61222dd14f298a3c883155a4fe84d617a7';

/// What Doodle wears for the active child, head first.

@ProviderFor(wornItems)
final wornItemsProvider = WornItemsProvider._();

/// What Doodle wears for the active child, head first.

final class WornItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WardrobeItem>>,
          List<WardrobeItem>,
          FutureOr<List<WardrobeItem>>
        >
    with
        $FutureModifier<List<WardrobeItem>>,
        $FutureProvider<List<WardrobeItem>> {
  /// What Doodle wears for the active child, head first.
  WornItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wornItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wornItemsHash();

  @$internal
  @override
  $FutureProviderElement<List<WardrobeItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WardrobeItem>> create(Ref ref) {
    return wornItems(ref);
  }
}

String _$wornItemsHash() => r'e9b2e6de8d9983565417f5fe8b1d8f7f8964efe6';
