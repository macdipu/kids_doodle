import 'package:smart_kids_doodle/core/domain/enums.dart';

/// FR-HOME-04: steps 1-2 are always open; step n opens once step n-1 has been
/// completed, unless the parent turned on "unlock all".
class UnlockPolicy {
  const UnlockPolicy();

  /// Teaching order of the six steps.
  static const List<StepType> order = StepType.values;

  bool isUnlocked(
    StepType step,
    Set<StepType> completed, {
    bool unlockAll = false,
  }) {
    if (unlockAll) return true;
    final i = order.indexOf(step);
    return i <= 1 || completed.contains(order[i - 1]);
  }
}
