import 'dart:ui';

/// A draggable piece. Pieces are at least [minPieceSize] dp (docs/GAMES.md).
class Piece {
  const Piece({
    required this.id,
    required this.home,
    required this.size,
    this.payload,
  });

  final String id;

  /// Centre of the piece at rest.
  final Offset home;

  /// Edge length of the square the piece occupies.
  final double size;

  /// Game-specific value used by the match rule (e.g. a shape name).
  final Object? payload;

  static const minPieceSize = 72.0;
}

/// A place a piece can be dropped.
class Target {
  const Target({
    required this.id,
    required this.center,
    required this.size,
    this.payload,
  });

  final String id;
  final Offset center;
  final double size;
  final Object? payload;
}

/// What a game is made of: pieces, targets and the match rule.
class DragGameSpec {
  const DragGameSpec({
    required this.pieces,
    required this.targets,
    required this.matches,
  });

  final List<Piece> pieces;
  final List<Target> targets;
  final bool Function(Piece piece, Target target) matches;
}
