// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parent_gate_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// One service for the whole app so the lockout and fresh window survive
/// navigation; the lockout also survives a restart (ADR-014).

@ProviderFor(parentGateService)
final parentGateServiceProvider = ParentGateServiceProvider._();

/// One service for the whole app so the lockout and fresh window survive
/// navigation; the lockout also survives a restart (ADR-014).

final class ParentGateServiceProvider
    extends
        $FunctionalProvider<
          ParentGateService,
          ParentGateService,
          ParentGateService
        >
    with $Provider<ParentGateService> {
  /// One service for the whole app so the lockout and fresh window survive
  /// navigation; the lockout also survives a restart (ADR-014).
  ParentGateServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'parentGateServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$parentGateServiceHash();

  @$internal
  @override
  $ProviderElement<ParentGateService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ParentGateService create(Ref ref) {
    return parentGateService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ParentGateService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ParentGateService>(value),
    );
  }
}

String _$parentGateServiceHash() => r'0b73fead3a433fefd11a3a30930ec7d1351479b8';
