import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';

enum DropKind { correct, wrong, none }

class DropResult {
  const DropResult(this.kind, {this.target});

  final DropKind kind;

  /// The target the piece was dropped on (null for [DropKind.none]).
  final Target? target;
}

/// Decides what a drop means. A piece snaps when its centre is within
/// [snapFactor] × piece size of a target's centre (FR-DRG-01); the nearest
/// target in range wins.
class DropResolver {
  const DropResolver({this.snapFactor = 1.5});

  final double snapFactor;

  /// [isFull] says which targets have no room left; they are skipped, so a
  /// drop near a full slot goes to the next one or back home.
  DropResult resolve(
    DragGameSpec spec,
    Piece piece,
    Offset dropCenter, {
    bool Function(Target target)? isFull,
  }) {
    Target? best;
    var bestDistance = double.infinity;
    final radius = piece.size * snapFactor;
    for (final t in spec.targets) {
      if (isFull?.call(t) ?? false) continue;
      final d = (t.center - dropCenter).distance;
      if (d <= radius && d < bestDistance) {
        best = t;
        bestDistance = d;
      }
    }
    if (best == null) return const DropResult(DropKind.none);
    return DropResult(
      spec.matches(piece, best) ? DropKind.correct : DropKind.wrong,
      target: best,
    );
  }
}
