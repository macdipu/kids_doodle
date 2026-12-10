// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(packAssets)
final packAssetsProvider = PackAssetsProvider._();

final class PackAssetsProvider
    extends $FunctionalProvider<PackAssets, PackAssets, PackAssets>
    with $Provider<PackAssets> {
  PackAssetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packAssetsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packAssetsHash();

  @$internal
  @override
  $ProviderElement<PackAssets> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PackAssets create(Ref ref) {
    return packAssets(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PackAssets value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PackAssets>(value),
    );
  }
}

String _$packAssetsHash() => r'56dd51edc107d37346e61c050e728957b147e72d';

@ProviderFor(contentRepository)
final contentRepositoryProvider = ContentRepositoryProvider._();

final class ContentRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<ContentRepository>,
          ContentRepository,
          FutureOr<ContentRepository>
        >
    with
        $FutureModifier<ContentRepository>,
        $FutureProvider<ContentRepository> {
  ContentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contentRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<ContentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ContentRepository> create(Ref ref) {
    return contentRepository(ref);
  }
}

String _$contentRepositoryHash() => r'abf8aa27f222b1acb349e141688335c7a1dec423';

@ProviderFor(packManager)
final packManagerProvider = PackManagerProvider._();

final class PackManagerProvider
    extends
        $FunctionalProvider<
          AsyncValue<PackManager>,
          PackManager,
          FutureOr<PackManager>
        >
    with $FutureModifier<PackManager>, $FutureProvider<PackManager> {
  PackManagerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'packManagerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$packManagerHash();

  @$internal
  @override
  $FutureProviderElement<PackManager> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PackManager> create(Ref ref) {
    return packManager(ref);
  }
}

String _$packManagerHash() => r'aa16c41846b203dfc75fdd187feab2ac6d0a28f9';
