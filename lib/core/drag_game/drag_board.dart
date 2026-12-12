import 'dart:ui';

import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';

/// Pointer-driven state of one drag round. Pure Dart: the screen feeds
/// pointer events in and paints from the getters.
///
/// - Single active pointer; any other finger is ignored (FR-DRG-04).
/// - The held piece sits [liftOffset] dp above the finger so it stays
///   visible (docs/GAMES.md → DragPhysics).
/// - A wrong or missed drop sends the piece home with no penalty
///   (FR-DRG-03); a correct drop snaps it onto the target and it stays.
class DragBoard {
  DragBoard(this.spec, {this._resolver = const DropResolver()}) {
    final byId = {for (final t in spec.targets) t.id: t};
    for (final e in spec.initiallyPlaced.entries) {
      final t = byId[e.value];
      if (t != null) _placed[e.key] = t;
    }
  }

  static const liftOffset = 24.0;
  static const liftScale = 1.1;

  final DragGameSpec spec;
  final DropResolver _resolver;

  final _placed = <String, Target>{};
  int? _pointer;
  Piece? _held;
  Offset _heldCenter = Offset.zero;
  Offset _grab = Offset.zero;

  /// Target that was last dropped on wrongly, for the shake cue. Cleared on
  /// the next pointer down.
  Target? lastWrongTarget;

  Piece? get held => _held;
  int? get activePointer => _pointer;
  bool get isComplete =>
      _placed.length >= (spec.completeAt ?? spec.pieces.length);
  bool isPlaced(Piece p) => _placed.containsKey(p.id);
  Target? placedOn(Piece p) => _placed[p.id];

  /// Ids of the pieces placed on [targetId], in the order they were dropped
  /// (a color sort bucket takes several).
  List<String> placedIdsOn(String targetId) => [
    for (final e in _placed.entries)
      if (e.value.id == targetId) e.key,
  ];

  /// Where to paint [p] right now: snapped, held, or at home.
  Offset centerOf(Piece p) {
    final t = _placed[p.id];
    if (t != null) return t.center;
    if (identical(_held, p)) return _heldCenter;
    return p.home;
  }

  /// Returns true if a piece was picked up.
  bool pointerDown(int pointer, Offset position) {
    if (_pointer != null) return false; // second finger / palm
    final piece = _pieceAt(position);
    if (piece == null) return false;
    _pointer = pointer;
    _held = piece;
    lastWrongTarget = null;
    // Keep the offset between finger and piece centre so it doesn't jump.
    _grab = piece.home - position;
    _heldCenter = position + _grab + const Offset(0, -liftOffset);
    return true;
  }

  void pointerMove(int pointer, Offset position) {
    if (pointer != _pointer || _held == null) return;
    _heldCenter = position + _grab + const Offset(0, -liftOffset);
  }

  /// Ends the drag and reports what happened. Returns null if [pointer] is
  /// not the active one.
  DropResult? pointerUp(int pointer) {
    if (pointer != _pointer) return null;
    final piece = _held;
    _pointer = null;
    _held = null;
    if (piece == null) return null;
    final result = _resolver.resolve(
      spec,
      piece,
      _heldCenter,
      isFull: (t) => placedIdsOn(t.id).length >= t.capacity,
    );
    switch (result.kind) {
      case DropKind.correct:
        _placed[piece.id] = result.target!;
      case DropKind.wrong:
        lastWrongTarget = result.target;
      case DropKind.none:
        break;
    }
    return result;
  }

  /// The demo hand's right move (ADR-070): the first piece still at home
  /// that has a target with room, carried toward that target. Null when
  /// no piece is left to place.
  DragDemo? answerDemo() {
    for (final p in spec.pieces) {
      if (_placed.containsKey(p.id)) continue;
      for (final t in spec.targets) {
        if (!spec.matches(p, t) || placedIdsOn(t.id).length >= t.capacity) {
          continue;
        }
        return DragDemo(pieceId: p.id, from: p.home, to: t.center);
      }
    }
    return null;
  }

  /// The drag gesture without the answer: the first piece still at home is
  /// lifted toward the middle of the targets.
  DragDemo? neutralDemo() {
    if (spec.targets.isEmpty) return null;
    var mid = Offset.zero;
    for (final t in spec.targets) {
      mid += t.center;
    }
    mid /= spec.targets.length.toDouble();
    for (final p in spec.pieces) {
      if (_placed.containsKey(p.id)) continue;
      return DragDemo(pieceId: p.id, from: p.home, to: mid);
    }
    return null;
  }

  /// The pointer was cancelled (e.g. system gesture): drop it home.
  void pointerCancel(int pointer) {
    if (pointer != _pointer) return;
    _pointer = null;
    _held = null;
  }

  Piece? _pieceAt(Offset p) {
    // Topmost (last) piece wins; placed pieces cannot be picked up again.
    for (final piece in spec.pieces.reversed) {
      if (_placed.containsKey(piece.id)) continue;
      if (Rect.fromCenter(
        center: piece.home,
        width: piece.size,
        height: piece.size,
      ).contains(p)) {
        return piece;
      }
    }
    return null;
  }
}
