/// An audio output that can get ready on the child's first tap: unlock
/// playback (browsers block audio until a user gesture) and load its sounds
/// so the first one plays without lag (FR-ONB-01, ADR-054).
abstract interface class AudioPrimer {
  /// Unlocks and preloads. Never throws: a child must not see audio errors.
  ///
  /// Call it straight from the tap handler: the work that needs the gesture
  /// runs before the first `await`.
  Future<void> prime();
}
