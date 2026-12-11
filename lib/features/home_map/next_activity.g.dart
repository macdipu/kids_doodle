// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'next_activity.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The active child's next activity, or null (no child, nothing left).
/// Reloads whenever a step is recorded, since both `saveCompletion` and
/// `recordStepDone` invalidate [stepCardStarsProvider].

@ProviderFor(nextActivity)
final nextActivityProvider = NextActivityProvider._();

/// The active child's next activity, or null (no child, nothing left).
/// Reloads whenever a step is recorded, since both `saveCompletion` and
/// `recordStepDone` invalidate [stepCardStarsProvider].

final class NextActivityProvider
    extends
        $FunctionalProvider<
          AsyncValue<NextActivity?>,
          NextActivity?,
          FutureOr<NextActivity?>
        >
    with $FutureModifier<NextActivity?>, $FutureProvider<NextActivity?> {
  /// The active child's next activity, or null (no child, nothing left).
  /// Reloads whenever a step is recorded, since both `saveCompletion` and
  /// `recordStepDone` invalidate [stepCardStarsProvider].
  NextActivityProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'nextActivityProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$nextActivityHash();

  @$internal
  @override
  $FutureProviderElement<NextActivity?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<NextActivity?> create(Ref ref) {
    return nextActivity(ref);
  }
}

String _$nextActivityHash() => r'47956c5c99cff39b1e6329a9b61d1f795307b44a';
