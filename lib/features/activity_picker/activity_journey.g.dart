// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_journey.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The activity a child is working through card by card (A, then B, ...),
/// set when a card is picked in the activity-first picker and cleared when
/// a card is picked from a world's letter map. Null means the letter-first
/// journey: steps return to the card's hub.

@ProviderFor(ActivityJourney)
final activityJourneyProvider = ActivityJourneyProvider._();

/// The activity a child is working through card by card (A, then B, ...),
/// set when a card is picked in the activity-first picker and cleared when
/// a card is picked from a world's letter map. Null means the letter-first
/// journey: steps return to the card's hub.
final class ActivityJourneyProvider
    extends $NotifierProvider<ActivityJourney, StepType?> {
  /// The activity a child is working through card by card (A, then B, ...),
  /// set when a card is picked in the activity-first picker and cleared when
  /// a card is picked from a world's letter map. Null means the letter-first
  /// journey: steps return to the card's hub.
  ActivityJourneyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityJourneyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityJourneyHash();

  @$internal
  @override
  ActivityJourney create() => ActivityJourney();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StepType? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StepType?>(value),
    );
  }
}

String _$activityJourneyHash() => r'74c2ee462f54a92f7e03ae7c2d685c3004f050f3';

/// The activity a child is working through card by card (A, then B, ...),
/// set when a card is picked in the activity-first picker and cleared when
/// a card is picked from a world's letter map. Null means the letter-first
/// journey: steps return to the card's hub.

abstract class _$ActivityJourney extends $Notifier<StepType?> {
  StepType? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StepType?, StepType?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StepType?, StepType?>,
              StepType?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
