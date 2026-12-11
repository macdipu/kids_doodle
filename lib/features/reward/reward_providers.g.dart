// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reward_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Set by an activity when it has saved its result; the screen then moves to
/// `/reward`. Null until something has been completed.

@ProviderFor(LastCompletion)
final lastCompletionProvider = LastCompletionProvider._();

/// Set by an activity when it has saved its result; the screen then moves to
/// `/reward`. Null until something has been completed.
final class LastCompletionProvider
    extends $NotifierProvider<LastCompletion, Completion?> {
  /// Set by an activity when it has saved its result; the screen then moves to
  /// `/reward`. Null until something has been completed.
  LastCompletionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lastCompletionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lastCompletionHash();

  @$internal
  @override
  LastCompletion create() => LastCompletion();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Completion? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Completion?>(value),
    );
  }
}

String _$lastCompletionHash() => r'c6f2be0bd2dca8254c5d7e060fdf40f57feb0524';

/// Set by an activity when it has saved its result; the screen then moves to
/// `/reward`. Null until something has been completed.

abstract class _$LastCompletion extends $Notifier<Completion?> {
  Completion? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Completion?, Completion?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Completion?, Completion?>,
              Completion?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Card ids the active child has stickers for.

@ProviderFor(ownedStickers)
final ownedStickersProvider = OwnedStickersProvider._();

/// Card ids the active child has stickers for.

final class OwnedStickersProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Card ids the active child has stickers for.
  OwnedStickersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownedStickersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownedStickersHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return ownedStickers(ref);
  }
}

String _$ownedStickersHash() => r'9da40ee6c0f6a46cb4ebe585d89d30976567082a';

@ProviderFor(totalStars)
final totalStarsProvider = TotalStarsProvider._();

final class TotalStarsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  TotalStarsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'totalStarsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$totalStarsHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return totalStars(ref);
  }
}

String _$totalStarsHash() => r'fe54dd52ce4d3ee262f4bd2f52fcc191ec135917';

/// Stars the active child can spend: the count on the home map, sticker
/// book and wardrobe (FR-RWD-03). Buying in the wardrobe lowers it.

@ProviderFor(spendableStars)
final spendableStarsProvider = SpendableStarsProvider._();

/// Stars the active child can spend: the count on the home map, sticker
/// book and wardrobe (FR-RWD-03). Buying in the wardrobe lowers it.

final class SpendableStarsProvider
    extends $FunctionalProvider<AsyncValue<int>, int, FutureOr<int>>
    with $FutureModifier<int>, $FutureProvider<int> {
  /// Stars the active child can spend: the count on the home map, sticker
  /// book and wardrobe (FR-RWD-03). Buying in the wardrobe lowers it.
  SpendableStarsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'spendableStarsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$spendableStarsHash();

  @$internal
  @override
  $FutureProviderElement<int> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int> create(Ref ref) {
    return spendableStars(ref);
  }
}

String _$spendableStarsHash() => r'7573fc36d6b02c30cafcc0fa29e0bf4fac63b61b';

/// True when the active child can open today's gift on the home map
/// (FR-RWD-04). False with no child, or if it cannot be read: a child never
/// sees an error, the gift just waits.

@ProviderFor(dailyGiftReady)
final dailyGiftReadyProvider = DailyGiftReadyProvider._();

/// True when the active child can open today's gift on the home map
/// (FR-RWD-04). False with no child, or if it cannot be read: a child never
/// sees an error, the gift just waits.

final class DailyGiftReadyProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// True when the active child can open today's gift on the home map
  /// (FR-RWD-04). False with no child, or if it cannot be read: a child never
  /// sees an error, the gift just waits.
  DailyGiftReadyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyGiftReadyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyGiftReadyHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return dailyGiftReady(ref);
  }
}

String _$dailyGiftReadyHash() => r'710e2f9129e560a136c5a9fa0d45024426f1bccc';
