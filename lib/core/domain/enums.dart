enum CardType { letterUpper, letterLower, number, shape, color, picture, word }

enum ScriptId {
  latin,
  bengali,
  devanagari,
  arabic,
  tamil,
  sinhala,
  thai,
  hangul,
  kana,
  han,
}

enum WorldId {
  abcForest,
  beach123,
  shapeMountain,
  colorLake,
  natureGarden,
  artStudio,
}

enum AgeBand { toddler, preK, kinder }

enum StepType { meet, watch, dotTrace, freeTrace, color, play }

enum TraceMode { dotGuide, arrowGuide, free, memory }

enum ColoringMode {
  tapFill,
  brushInside,
  freePaint,
  byNumber,
  magicReveal,
  patternSticker,
}

enum BrushType {
  crayon,
  marker,
  paint,
  chalk,
  rainbow,
  glitter,
  neon,
  stamp,
  sticker,
}

enum ActivityType { trace, coloring, drawing, dragGame, miniGame, meet, watch }

/// Whether a step is scored with 1–3 stars (ADR-072). Meet and Watch
/// cannot be done better or worse: they are only done or not, and the hub
/// and pickers show a tick for them. Their result row still holds 1 star,
/// which is what they add to the child's star total.
extension StepScoring on StepType {
  bool get isScored => this != StepType.meet && this != StepType.watch;
}
