import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/unlock_policy.dart';

void main() {
  const policy = UnlockPolicy();

  test('meet and watch are always open', () {
    expect(policy.isUnlocked(StepType.meet, {}), isTrue);
    expect(policy.isUnlocked(StepType.watch, {}), isTrue);
  });

  test('later steps open only after the previous step is done', () {
    expect(policy.isUnlocked(StepType.dotTrace, {}), isFalse);
    expect(policy.isUnlocked(StepType.dotTrace, {StepType.watch}), isTrue);
    expect(policy.isUnlocked(StepType.freeTrace, {StepType.watch}), isFalse);
    expect(policy.isUnlocked(StepType.freeTrace, {StepType.dotTrace}), isTrue);
    // Skipping ahead does not unlock: only step n-1 counts.
    expect(policy.isUnlocked(StepType.play, {StepType.dotTrace}), isFalse);
  });

  test('missing steps are skipped (picture card: meet, color, play)', () {
    const avail = {StepType.meet, StepType.color, StepType.play};
    expect(policy.isUnlocked(StepType.color, {}, available: avail), isTrue);
    expect(policy.isUnlocked(StepType.play, {}, available: avail), isFalse);
    expect(
      policy.isUnlocked(StepType.play, {StepType.color}, available: avail),
      isTrue,
    );
    expect(policy.isUnlocked(StepType.dotTrace, {}, available: avail), isFalse);
  });

  test('unlockAll opens every step', () {
    for (final s in StepType.values) {
      expect(policy.isUnlocked(s, {}, unlockAll: true), isTrue);
    }
  });
}
