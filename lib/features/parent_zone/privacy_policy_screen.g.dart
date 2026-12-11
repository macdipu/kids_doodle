// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_policy_screen.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(privacyPolicyText)
final privacyPolicyTextProvider = PrivacyPolicyTextProvider._();

final class PrivacyPolicyTextProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  PrivacyPolicyTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'privacyPolicyTextProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$privacyPolicyTextHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return privacyPolicyText(ref);
  }
}

String _$privacyPolicyTextHash() => r'17e9f23eea25d55c25182db781fb0526f2beec38';
