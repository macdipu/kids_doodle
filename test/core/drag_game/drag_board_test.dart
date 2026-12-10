import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_board.dart';
import 'package:smart_kids_doodle/core/drag_game/drag_models.dart';
import 'package:smart_kids_doodle/core/drag_game/drop_resolver.dart';

DragGameSpec spec() => DragGameSpec(
  pieces: const [
    Piece(id: 'p1', home: Offset(100, 500), size: 80, payload: 'circle'),
    Piece(id: 'p2', home: Offset(250, 500), size: 80, payload: 'square'),
  ],
  targets: const [
    Target(id: 't1', center: Offset(100, 100), size: 90, payload: 'circle'),
    Target(id: 't2', center: Offset(300, 100), size: 90, payload: 'square'),
  ],
  matches: (p, t) => p.payload == t.payload,
);

/// Drags the finger so the held piece ends near [piece centre target].
DropResult? drag(DragBoard b, Offset from, Offset toCentre, {int id = 1}) {
  b.pointerDown(id, from);
  // Held piece sits 24 above finger + grab offset; aim the finger below it.
  b.pointerMove(id, toCentre + const Offset(0, DragBoard.liftOffset));
  return b.pointerUp(id);
}

void main() {
  test('correct drop snaps onto the target and stays', () {
    final b = DragBoard(spec());
    final r = drag(b, const Offset(100, 500), const Offset(110, 120));
    expect(r!.kind, DropKind.correct);
    expect(b.isPlaced(b.spec.pieces[0]), isTrue);
    expect(b.centerOf(b.spec.pieces[0]), const Offset(100, 100));
    // Placed pieces cannot be picked up again.
    expect(b.pointerDown(2, const Offset(100, 100)), isFalse);
  });

  test('wrong drop returns home, nothing placed, target marked', () {
    final b = DragBoard(spec());
    final r = drag(b, const Offset(100, 500), const Offset(300, 100));
    expect(r!.kind, DropKind.wrong);
    expect(b.isPlaced(b.spec.pieces[0]), isFalse);
    expect(b.centerOf(b.spec.pieces[0]), const Offset(100, 500));
    expect(b.lastWrongTarget!.id, 't2');
  });

  test('drop far from every target is a quiet miss', () {
    final b = DragBoard(spec());
    final r = drag(b, const Offset(100, 500), const Offset(200, 300));
    expect(r!.kind, DropKind.none);
    expect(b.lastWrongTarget, isNull);
  });

  test('snap radius is 1.5x piece size', () {
    final b = DragBoard(spec());
    // 119 from target centre (< 120): snaps; 125: does not.
    expect(
      drag(b, const Offset(100, 500), const Offset(100, 100 + 119))!.kind,
      DropKind.correct,
    );
    final b2 = DragBoard(spec());
    expect(
      drag(b2, const Offset(100, 500), const Offset(100, 100 + 125))!.kind,
      DropKind.none,
    );
  });

  test('second pointer is ignored while one is dragging (FR-DRG-04)', () {
    final b = DragBoard(spec());
    expect(b.pointerDown(1, const Offset(100, 500)), isTrue);
    expect(b.pointerDown(2, const Offset(250, 500)), isFalse);
    b.pointerMove(2, const Offset(300, 100));
    expect(b.pointerUp(2), isNull);
    expect(b.held!.id, 'p1');
    expect(b.pointerUp(1), isNotNull);
  });

  test('touching empty space picks nothing up', () {
    final b = DragBoard(spec());
    expect(b.pointerDown(1, const Offset(5, 5)), isFalse);
    expect(b.activePointer, isNull);
  });

  test('held piece floats above the finger without jumping', () {
    final b = DragBoard(spec());
    b.pointerDown(1, const Offset(110, 510)); // grabbed off-centre
    final piece = b.spec.pieces[0];
    expect(b.centerOf(piece), const Offset(100, 500 - DragBoard.liftOffset));
    b.pointerMove(1, const Offset(210, 410));
    expect(b.centerOf(piece), const Offset(200, 400 - DragBoard.liftOffset));
  });

  test('cancel sends the piece home', () {
    final b = DragBoard(spec());
    b.pointerDown(1, const Offset(100, 500));
    b.pointerMove(1, const Offset(300, 300));
    b.pointerCancel(1);
    expect(b.held, isNull);
    expect(b.centerOf(b.spec.pieces[0]), const Offset(100, 500));
  });

  test('complete when every piece is placed', () {
    final b = DragBoard(spec());
    drag(b, const Offset(100, 500), const Offset(100, 100));
    expect(b.isComplete, isFalse);
    drag(b, const Offset(250, 500), const Offset(300, 100), id: 2);
    expect(b.isComplete, isTrue);
  });
}
