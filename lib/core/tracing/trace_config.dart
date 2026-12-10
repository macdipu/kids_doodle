import 'package:smart_kids_doodle/core/domain/enums.dart';

enum InputKind { touch, stylus, mouse }

class TraceConfig {
  const TraceConfig({
    required this.mode,
    required this.tolerancePx,
    this.snap = true,
    this.enforceOrder = true,
    this.idleHintSeconds = 5,
    this.completeAt = 0.95,
  });

  /// Builds a config for an age band (FR-TRC-08): tolerance is a fraction of
  /// glyph height — toddler 10%, preK 8%, kinder 5%; mouse +2%; curved
  /// scripts +1%. Dot-guide mode snaps ink to the path.
  factory TraceConfig.forAge({
    required TraceMode mode,
    required AgeBand ageBand,
    required double glyphHeightPx,
    InputKind input = InputKind.touch,
    bool curvedScript = false,
  }) {
    var frac = switch (ageBand) {
      AgeBand.toddler => 0.10,
      AgeBand.preK => 0.08,
      AgeBand.kinder => 0.05,
    };
    if (input == InputKind.mouse) frac += 0.02;
    if (curvedScript) frac += 0.01;
    return TraceConfig(
      mode: mode,
      tolerancePx: glyphHeightPx * frac,
      snap: mode == TraceMode.dotGuide,
    );
  }

  final TraceMode mode;

  /// Guided modes show the way and give an idle hint (FR-TRC-04); free and
  /// memory trace leave the child to remember.
  bool get guided => mode == TraceMode.dotGuide || mode == TraceMode.arrowGuide;

  final double tolerancePx;

  /// Draw the matched path point instead of the raw finger point.
  final bool snap;

  /// Strokes must be drawn in order (FR-TRC-07).
  final bool enforceOrder;
  final int idleHintSeconds;

  /// Fraction of a stroke that counts as finished.
  final double completeAt;
}
