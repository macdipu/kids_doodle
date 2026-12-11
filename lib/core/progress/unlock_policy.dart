import 'package:smart_kids_doodle/core/domain/enums.dart';

/// FR-HOME-04: steps 1-2 are always open; step n opens once step n-1 has been
/// completed, unless the parent turned on "unlock all".
///
/// A card that lacks some steps (a picture card has no tracing) passes the
/// steps it has as `available`; the rule then runs over those alone, so a
/// missing step never blocks the next one.
class UnlockPolicy {
  const UnlockPolicy();

  /// Teaching order of the six steps.
  static const List<StepType> order = StepType.values;

  bool isUnlocked(
    StepType step,
    Set<StepType> completed, {
    bool unlockAll = false,
    Set<StepType>? available,
  }) {
    if (unlockAll) return true;
    final steps = available == null
        ? order
        : [
            for (final s in order)
              if (available.contains(s)) s,
          ];
    final i = steps.indexOf(step);
    if (i < 0) return false;
    return i <= 1 || completed.contains(steps[i - 1]);
  }
}
