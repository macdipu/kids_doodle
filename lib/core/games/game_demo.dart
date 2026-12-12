import 'dart:ui';

/// How a game's demo hand shows the gesture (ADR-070). A game declares it
/// in `games/<id>.json` (`"demo"`), else its `GameDefinition` default.
enum DemoStyle {
  /// The hand starts the right move (picks up the right piece and carries it
  /// part of the way, or presses on the right card) but never finishes it.
  answer,

  /// The hand shows the gesture without pointing at the answer: a piece is
  /// lifted toward the targets, or a tap lands between two choices. For
  /// games where the right choice is the whole question (letter to picture,
  /// odd one out).
  neutral,

  /// No hand.
  none;

  /// [name] as written in a game file, or null when unknown or missing.
  static DemoStyle? parse(Object? name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}

/// One showing of the gesture, in board coordinates. Pure Dart: the game
/// host paints the hand (and, for a drag, the carried piece) from
/// [frameAt].
sealed class GameDemo {
  const GameDemo();

  /// How long one showing takes.
  Duration get duration;

  /// Where the hand is [t] (0..1) through one showing.
  DemoFrame frameAt(double t);
}

/// A drag: the hand presses on the piece at [from], carries it toward [to]
/// and lets go before it gets there, so the piece goes home again and the
/// move is still the child's to make.
class DragDemo extends GameDemo {
  const DragDemo({required this.pieceId, required this.from, required this.to});

  /// How far toward [to] the hand carries the piece.
  static const reach = 0.65;

  final String pieceId;
  final Offset from;
  final Offset to;

  @override
  Duration get duration => const Duration(milliseconds: 2400);

  /// Where the carry stops.
  Offset get stop => Offset.lerp(from, to, reach)!;

  @override
  DemoFrame frameAt(double t) {
    final x = t.clamp(0.0, 1.0);
    // 0–0.2 press, 0.2–0.75 carry, 0.75–0.85 hold, 0.85–1 lift and fade.
    if (x < 0.2) {
      return DemoFrame(hand: from, opacity: _fade(x / 0.2), pressed: x > 0.1);
    }
    if (x < 0.85) {
      final along = ((x - 0.2) / 0.55).clamp(0.0, 1.0);
      final at = Offset.lerp(from, stop, _ease(along))!;
      return DemoFrame(hand: at, opacity: 1, pressed: true, carry: at);
    }
    return DemoFrame(hand: stop, opacity: 1 - (x - 0.85) / 0.15);
  }
}

/// A tap: the hand comes in, presses once on [at] and lifts off. The press
/// does not select anything.
class TapDemo extends GameDemo {
  const TapDemo(this.at);

  /// The hand comes in from this far away (down and to the right).
  static const approach = Offset(40, 60);

  final Offset at;

  @override
  Duration get duration => const Duration(milliseconds: 1800);

  @override
  DemoFrame frameAt(double t) {
    final x = t.clamp(0.0, 1.0);
    // 0–0.35 come in, 0.35–0.55 press, 0.55–0.75 lift, 0.75–1 fade.
    if (x < 0.35) {
      final along = _ease(x / 0.35);
      return DemoFrame(hand: at + approach * (1 - along), opacity: along);
    }
    if (x < 0.55) return DemoFrame(hand: at, opacity: 1, pressed: true);
    if (x < 0.75) return DemoFrame(hand: at, opacity: 1);
    return DemoFrame(hand: at, opacity: 1 - (x - 0.75) / 0.25);
  }
}

/// The hand at one moment of a demo.
class DemoFrame {
  const DemoFrame({
    required this.hand,
    required this.opacity,
    this.pressed = false,
    this.carry,
  });

  /// Where the fingertip is.
  final Offset hand;

  /// 0..1, so the hand fades in and out.
  final double opacity;

  /// The finger is down (drawn a little smaller).
  final bool pressed;

  /// Where the carried piece is, during a drag demo; null otherwise.
  final Offset? carry;
}

double _ease(double t) => t * t * (3 - 2 * t);

double _fade(double t) => t.clamp(0.0, 1.0);
