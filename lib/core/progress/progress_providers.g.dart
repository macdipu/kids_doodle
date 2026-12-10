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

/// Id of the child who played last, or null (nobody yet, or unreadable).

@ProviderFor(lastUsedProfileId)
final lastUsedProfileIdProvider = LastUsedProfileIdProvider._();

/// Id of the child who played last, or null (nobody yet, or unreadable).

final class LastUsedProfileIdProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// Id of the child who played last, or null (nobody yet, or unreadable).
  LastUsedProfileIdProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastUsedProfileIdProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastUsedProfileIdHash();

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    return lastUsedProfileId(ref);
  }
}

String _$lastUsedProfileIdHash() => r'04d4119d7e8b8731f328806eab471efd0e08e0c5';

/// The parent's progress report for one child; reloads when reopened.

@ProviderFor(progressReport)
final progressReportProvider = ProgressReportFamily._();

/// The parent's progress report for one child; reloads when reopened.

final class ProgressReportProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProgressReport>,
          ProgressReport,
          FutureOr<ProgressReport>
        >
    with $FutureModifier<ProgressReport>, $FutureProvider<ProgressReport> {
  /// The parent's progress report for one child; reloads when reopened.
  ProgressReportProvider._({
    required ProgressReportFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'progressReportProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$progressReportHash();

  @override
  String toString() {
    return r'progressReportProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProgressReport> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProgressReport> create(Ref ref) {
    final argument = this.argument as String;
    return progressReport(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProgressReportProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$progressReportHash() => r'990f283291edd7fb1486d695a6928861f9ab488c';

/// The parent's progress report for one child; reloads when reopened.

final class ProgressReportFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProgressReport>, String> {
  ProgressReportFamily._()
    : super(
        retry: null,
        name: r'progressReportProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The parent's progress report for one child; reloads when reopened.

  ProgressReportProvider call(String profileId) =>
      ProgressReportProvider._(argument: profileId, from: this);

  @override
  String toString() => r'progressReportProvider';
}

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

String _$activeProfileHash() => r'19b5491c9ccdbbe149c2c20d3947ea4ade6b920f';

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
