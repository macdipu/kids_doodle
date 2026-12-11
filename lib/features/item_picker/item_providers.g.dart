// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the active child sees a card: old enough for it (ADR-029) and
/// in one of the child's alphabets (FR-LOC-01, ADR-057).

@ProviderFor(showsCard)
final showsCardProvider = ShowsCardProvider._();

/// Whether the active child sees a card: old enough for it (ADR-029) and
/// in one of the child's alphabets (FR-LOC-01, ADR-057).

final class ShowsCardProvider
    extends
        $FunctionalProvider<
          AsyncValue<bool Function(ContentCard)>,
          bool Function(ContentCard),
          FutureOr<bool Function(ContentCard)>
        >
    with
        $FutureModifier<bool Function(ContentCard)>,
        $FutureProvider<bool Function(ContentCard)> {
  /// Whether the active child sees a card: old enough for it (ADR-029) and
  /// in one of the child's alphabets (FR-LOC-01, ADR-057).
  ShowsCardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showsCardProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showsCardHash();

  @$internal
  @override
  $FutureProviderElement<bool Function(ContentCard)> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<bool Function(ContentCard)> create(Ref ref) {
    return showsCard(ref);
  }
}

String _$showsCardHash() => r'a175a87a48abaa75cef2419483e35ac127e80f22';

/// Worlds that have at least one card the active child sees, in map order
/// (pictures first for 2–3; ADR-029).

@ProviderFor(availableWorlds)
final availableWorldsProvider = AvailableWorldsProvider._();

/// Worlds that have at least one card the active child sees, in map order
/// (pictures first for 2–3; ADR-029).

final class AvailableWorldsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WorldId>>,
          List<WorldId>,
          FutureOr<List<WorldId>>
        >
    with $FutureModifier<List<WorldId>>, $FutureProvider<List<WorldId>> {
  /// Worlds that have at least one card the active child sees, in map order
  /// (pictures first for 2–3; ADR-029).
  AvailableWorldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'availableWorldsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$availableWorldsHash();

  @$internal
  @override
  $FutureProviderElement<List<WorldId>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<WorldId>> create(Ref ref) {
    return availableWorlds(ref);
  }
}

String _$availableWorldsHash() => r'ea87e3c56dd446d82e7cf462dc2ef42d445f4748';

/// A world's cards the active child sees (no words below 4–6, only the
/// child's alphabets).

@ProviderFor(worldCards)
final worldCardsProvider = WorldCardsFamily._();

/// A world's cards the active child sees (no words below 4–6, only the
/// child's alphabets).

final class WorldCardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContentCard>>,
          List<ContentCard>,
          FutureOr<List<ContentCard>>
        >
    with
        $FutureModifier<List<ContentCard>>,
        $FutureProvider<List<ContentCard>> {
  /// A world's cards the active child sees (no words below 4–6, only the
  /// child's alphabets).
  WorldCardsProvider._({
    required WorldCardsFamily super.from,
    required WorldId super.argument,
  }) : super(
         retry: null,
         name: r'worldCardsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$worldCardsHash();

  @override
  String toString() {
    return r'worldCardsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ContentCard>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ContentCard>> create(Ref ref) {
    final argument = this.argument as WorldId;
    return worldCards(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is WorldCardsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$worldCardsHash() => r'9b15de1723a64cdcd4bb5016a2af7cc59e29d5c6';

/// A world's cards the active child sees (no words below 4–6, only the
/// child's alphabets).

final class WorldCardsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ContentCard>>, WorldId> {
  WorldCardsFamily._()
    : super(
        retry: null,
        name: r'worldCardsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A world's cards the active child sees (no words below 4–6, only the
  /// child's alphabets).

  WorldCardsProvider call(WorldId world) =>
      WorldCardsProvider._(argument: world, from: this);

  @override
  String toString() => r'worldCardsProvider';
}

/// Every card of every world, in map order, for the activity-first picker.
/// Numbers, shapes and colours show up here once their packs exist.

@ProviderFor(allCards)
final allCardsProvider = AllCardsProvider._();

/// Every card of every world, in map order, for the activity-first picker.
/// Numbers, shapes and colours show up here once their packs exist.

final class AllCardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ContentCard>>,
          List<ContentCard>,
          FutureOr<List<ContentCard>>
        >
    with
        $FutureModifier<List<ContentCard>>,
        $FutureProvider<List<ContentCard>> {
  /// Every card of every world, in map order, for the activity-first picker.
  /// Numbers, shapes and colours show up here once their packs exist.
  AllCardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allCardsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allCardsHash();

  @$internal
  @override
  $FutureProviderElement<List<ContentCard>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ContentCard>> create(Ref ref) {
    return allCards(ref);
  }
}

String _$allCardsHash() => r'f9a4db5a20f2402c6a4245bcd7bd49f8e4497ed3';

/// 0-3 stars per card for one step, for the active child.

@ProviderFor(stepCardStars)
final stepCardStarsProvider = StepCardStarsFamily._();

/// 0-3 stars per card for one step, for the active child.

final class StepCardStarsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  /// 0-3 stars per card for one step, for the active child.
  StepCardStarsProvider._({
    required StepCardStarsFamily super.from,
    required StepType super.argument,
  }) : super(
         retry: null,
         name: r'stepCardStarsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stepCardStarsHash();

  @override
  String toString() {
    return r'stepCardStarsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    final argument = this.argument as StepType;
    return stepCardStars(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StepCardStarsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stepCardStarsHash() => r'29abd3a75e9f6c187e3022478bd8020334e43fae';

/// 0-3 stars per card for one step, for the active child.

final class StepCardStarsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Map<String, int>>, StepType> {
  StepCardStarsFamily._()
    : super(
        retry: null,
        name: r'stepCardStarsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// 0-3 stars per card for one step, for the active child.

  StepCardStarsProvider call(StepType step) =>
      StepCardStarsProvider._(argument: step, from: this);

  @override
  String toString() => r'stepCardStarsProvider';
}

/// 0-3 stars per card for the active child.

@ProviderFor(cardStars)
final cardStarsProvider = CardStarsProvider._();

/// 0-3 stars per card for the active child.

final class CardStarsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, int>>,
          Map<String, int>,
          FutureOr<Map<String, int>>
        >
    with $FutureModifier<Map<String, int>>, $FutureProvider<Map<String, int>> {
  /// 0-3 stars per card for the active child.
  CardStarsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'cardStarsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$cardStarsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, int>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, int>> create(Ref ref) {
    return cardStars(ref);
  }
}

String _$cardStarsHash() => r'33730d128428d355290a1fed50f68f9ad4d271e3';

@ProviderFor(itemHub)
final itemHubProvider = ItemHubFamily._();

final class ItemHubProvider
    extends
        $FunctionalProvider<
          AsyncValue<ItemHubData?>,
          ItemHubData?,
          FutureOr<ItemHubData?>
        >
    with $FutureModifier<ItemHubData?>, $FutureProvider<ItemHubData?> {
  ItemHubProvider._({
    required ItemHubFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'itemHubProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemHubHash();

  @override
  String toString() {
    return r'itemHubProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ItemHubData?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ItemHubData?> create(Ref ref) {
    final argument = this.argument as String;
    return itemHub(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemHubProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemHubHash() => r'61a8430bc6c2f4a52803c1f110e21aa26fa691be';

final class ItemHubFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ItemHubData?>, String> {
  ItemHubFamily._()
    : super(
        retry: null,
        name: r'itemHubProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ItemHubProvider call(String cardId) =>
      ItemHubProvider._(argument: cardId, from: this);

  @override
  String toString() => r'itemHubProvider';
}
