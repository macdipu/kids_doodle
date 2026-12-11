import 'package:smart_kids_doodle/core/tracing/trace_session.dart';

/// Decides which tracing cues get a sound (FR-TRC-07, ADR-060), so a finger
/// wobbling along the edge of the path does not play one on every move.
///
/// Off-path sounds only when the finger has just left the path (it was on
/// it at the previous move) and at least [offPathGap] after the last
/// off-path sound. A wrong-stroke touch sounds at most once per
/// [wrongStrokeGap]. Time is passed in, so this stays pure and testable.
class CueSoundGate {
  CueSoundGate({
    this.offPathGap = const Duration(milliseconds: 1500),
    this.wrongStrokeGap = const Duration(milliseconds: 600),
  });

  final Duration offPathGap;
  final Duration wrongStrokeGap;

  Duration? _lastOffPath;
  Duration? _lastWrong;

  /// Whether [cue], seen at [now], should play its sound. [wasOffPath] is
  /// the session's off-path flag before the event that raised [cue].
  bool shouldSound(
    TraceCue cue, {
    required Duration now,
    bool wasOffPath = false,
  }) {
    switch (cue) {
      case TraceCue.offPath:
        if (wasOffPath) return false;
        if (!_since(_lastOffPath, now, offPathGap)) return false;
        _lastOffPath = now;
        return true;
      case TraceCue.wrongStroke:
        if (!_since(_lastWrong, now, wrongStrokeGap)) return false;
        _lastWrong = now;
        return true;
      case TraceCue.none:
      case TraceCue.strokeDone:
      case TraceCue.letterDone:
        return false;
    }
  }

  static bool _since(Duration? last, Duration now, Duration gap) =>
      last == null || now - last >= gap;
}
