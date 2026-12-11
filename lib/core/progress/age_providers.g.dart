// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'age_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The active child's age rules (ADR-029); preK while no child is active.

@ProviderFor(ageRules)
final ageRulesProvider = AgeRulesProvider._();

/// The active child's age rules (ADR-029); preK while no child is active.

final class AgeRulesProvider
    extends $FunctionalProvider<AgeRules, AgeRules, AgeRules>
    with $Provider<AgeRules> {
  /// The active child's age rules (ADR-029); preK while no child is active.
  AgeRulesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ageRulesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ageRulesHash();

  @$internal
  @override
  $ProviderElement<AgeRules> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AgeRules create(Ref ref) {
    return ageRules(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgeRules value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgeRules>(value),
    );
  }
}

String _$ageRulesHash() => r'f9eb035212d9cf90787f29005b2a2840008be224';
