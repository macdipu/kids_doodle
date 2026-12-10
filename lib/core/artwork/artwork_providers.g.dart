// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'artwork_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(artworkRepository)
final artworkRepositoryProvider = ArtworkRepositoryProvider._();

final class ArtworkRepositoryProvider
    extends
        $FunctionalProvider<
          ArtworkRepository,
          ArtworkRepository,
          ArtworkRepository
        >
    with $Provider<ArtworkRepository> {
  ArtworkRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artworkRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artworkRepositoryHash();

  @$internal
  @override
  $ProviderElement<ArtworkRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ArtworkRepository create(Ref ref) {
    return artworkRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ArtworkRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ArtworkRepository>(value),
    );
  }
}

String _$artworkRepositoryHash() => r'4a64f5351ca905c9b2253957e718f739f202ce8e';

/// The active child's saved art, newest first.

@ProviderFor(gallery)
final galleryProvider = GalleryProvider._();

/// The active child's saved art, newest first.

final class GalleryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ArtworkSummary>>,
          List<ArtworkSummary>,
          FutureOr<List<ArtworkSummary>>
        >
    with
        $FutureModifier<List<ArtworkSummary>>,
        $FutureProvider<List<ArtworkSummary>> {
  /// The active child's saved art, newest first.
  GalleryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'galleryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$galleryHash();

  @$internal
  @override
  $FutureProviderElement<List<ArtworkSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ArtworkSummary>> create(Ref ref) {
    return gallery(ref);
  }
}

String _$galleryHash() => r'aa7fad0cf6b12810ccb61384b1b379b86e4fcf95';

/// A child's saved art for the Parent Zone (any child, not just the active
/// one). Invalidate after a delete.

@ProviderFor(childArtwork)
final childArtworkProvider = ChildArtworkFamily._();

/// A child's saved art for the Parent Zone (any child, not just the active
/// one). Invalidate after a delete.

final class ChildArtworkProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ArtworkSummary>>,
          List<ArtworkSummary>,
          FutureOr<List<ArtworkSummary>>
        >
    with
        $FutureModifier<List<ArtworkSummary>>,
        $FutureProvider<List<ArtworkSummary>> {
  /// A child's saved art for the Parent Zone (any child, not just the active
  /// one). Invalidate after a delete.
  ChildArtworkProvider._({
    required ChildArtworkFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'childArtworkProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$childArtworkHash();

  @override
  String toString() {
    return r'childArtworkProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ArtworkSummary>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ArtworkSummary>> create(Ref ref) {
    final argument = this.argument as String;
    return childArtwork(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ChildArtworkProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$childArtworkHash() => r'559f9418f7c8fbd9b9865f5a54a15acc9a846eba';

/// A child's saved art for the Parent Zone (any child, not just the active
/// one). Invalidate after a delete.

final class ChildArtworkFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ArtworkSummary>>, String> {
  ChildArtworkFamily._()
    : super(
        retry: null,
        name: r'childArtworkProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A child's saved art for the Parent Zone (any child, not just the active
  /// one). Invalidate after a delete.

  ChildArtworkProvider call(String profileId) =>
      ChildArtworkProvider._(argument: profileId, from: this);

  @override
  String toString() => r'childArtworkProvider';
}
