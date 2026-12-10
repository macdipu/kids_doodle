// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(profileRepository)
final profileRepositoryProvider = ProfileRepositoryProvider._();

final class ProfileRepositoryProvider
    extends
        $FunctionalProvider<
          ProfileRepository,
          ProfileRepository,
          ProfileRepository
        >
    with $Provider<ProfileRepository> {
  ProfileRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profileRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profileRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProfileRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProfileRepository create(Ref ref) {
    return profileRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProfileRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProfileRepository>(value),
    );
  }
}

String _$profileRepositoryHash() => r'c7ae7519cc0ea82dea7647596b6fc8c57b38f59a';

@ProviderFor(progressService)
final progressServiceProvider = ProgressServiceProvider._();

final class ProgressServiceProvider
    extends
        $FunctionalProvider<ProgressService, ProgressService, ProgressService>
    with $Provider<ProgressService> {
  ProgressServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'progressServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$progressServiceHash();

  @$internal
  @override
  $ProviderElement<ProgressService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProgressService create(Ref ref) {
    return progressService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProgressService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProgressService>(value),
    );
  }
}

String _$progressServiceHash() => r'c4c072f678a58cee82e2b8b949ce20e4b1cbe312';

@ProviderFor(profiles)
final profilesProvider = ProfilesProvider._();

final class ProfilesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ChildProfile>>,
          List<ChildProfile>,
          Stream<List<ChildProfile>>
        >
    with
        $FutureModifier<List<ChildProfile>>,
        $StreamProvider<List<ChildProfile>> {
  ProfilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'profilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$profilesHash();

  @$internal
  @override
  $StreamProviderElement<List<ChildProfile>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<ChildProfile>> create(Ref ref) {
    return profiles(ref);
  }
}

String _$profilesHash() => r'1638472076c785474dd95edd3d13c87e3e3b52a7';

/// The child currently playing; null until one is picked on profile select.

@ProviderFor(ActiveProfile)
final activeProfileProvider = ActiveProfileProvider._();

/// The child currently playing; null until one is picked on profile select.
final class ActiveProfileProvider
    extends $AsyncNotifierProvider<ActiveProfile, ChildProfile?> {
  /// The child currently playing; null until one is picked on profile select.
  ActiveProfileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeProfileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeProfileHash();

  @$internal
  @override
  ActiveProfile create() => ActiveProfile();
}

String _$activeProfileHash() => r'1725a2007d51dabdfe568628fc5f4487f8a2e477';

/// The child currently playing; null until one is picked on profile select.

abstract class _$ActiveProfile extends $AsyncNotifier<ChildProfile?> {
  FutureOr<ChildProfile?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ChildProfile?>, ChildProfile?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ChildProfile?>, ChildProfile?>,
              AsyncValue<ChildProfile?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
