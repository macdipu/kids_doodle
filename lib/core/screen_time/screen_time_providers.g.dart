// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_time_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// True while the active child has used up today's limit; the router sends
/// child screens to the time's-up screen.

@ProviderFor(TimesUp)
final timesUpProvider = TimesUpProvider._();

/// True while the active child has used up today's limit; the router sends
/// child screens to the time's-up screen.
final class TimesUpProvider extends $NotifierProvider<TimesUp, bool> {
  /// True while the active child has used up today's limit; the router sends
  /// child screens to the time's-up screen.
  TimesUpProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timesUpProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timesUpHash();

  @$internal
  @override
  TimesUp create() => TimesUp();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$timesUpHash() => r'5d830a94a44f0f07f730d2f14c33245108bb400a';

/// True while the active child has used up today's limit; the router sends
/// child screens to the time's-up screen.

abstract class _$TimesUp extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Starts counting for the active child. Watched once by the app.

@ProviderFor(screenTimeTracker)
final screenTimeTrackerProvider = ScreenTimeTrackerProvider._();

/// Starts counting for the active child. Watched once by the app.

final class ScreenTimeTrackerProvider
    extends
        $FunctionalProvider<
          ScreenTimeTracker,
          ScreenTimeTracker,
          ScreenTimeTracker
        >
    with $Provider<ScreenTimeTracker> {
  /// Starts counting for the active child. Watched once by the app.
  ScreenTimeTrackerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenTimeTrackerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenTimeTrackerHash();

  @$internal
  @override
  $ProviderElement<ScreenTimeTracker> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ScreenTimeTracker create(Ref ref) {
    return screenTimeTracker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenTimeTracker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenTimeTracker>(value),
    );
  }
}

String _$screenTimeTrackerHash() => r'fe1f7b57d3c207929e6203245edb6bdd796bb0a2';
