import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/drawing/draw_stroke.dart';
import 'package:smart_kids_doodle/core/drawing/drawing_session.dart';
import 'package:smart_kids_doodle/core/drawing/replay_player.dart';

DrawingSession session({DrawingDocument? doc, List<int>? clock}) {
  var t = 0;
  return DrawingSession(document: doc, nowMs: () => t += 10);
}

void stroke(DrawingSession s, double x) => s
  ..start(Offset(x, 0.1))
  ..extend(Offset(x, 0.2))
  ..extend(Offset(x, 0.3))
  ..end();

void main() {
  test('eight brushes and six backgrounds (FR-DRW-01, FR-DRW-04)', () {
    expect(drawingBrushes.toSet(), hasLength(8));
    expect(drawingBackgrounds.toSet(), hasLength(6));
  });

  group('DrawingSession', () {
    test('a stroke records points and times in order', () {
      final s = session()
        ..brush = BrushType.neon
        ..color = 0xFF00FF00;
      stroke(s, 0.5);
      final st = s.strokes.single;
      expect(st.brush, BrushType.neon);
      expect(st.points, hasLength(3));
      expect(st.times, [10, 20, 30]);
      expect(st.color, 0xFF00FF00);
    });

    test('tiny moves are skipped and points stay inside the canvas', () {
      final s = session()
        ..start(const Offset(0.5, 0.5))
        ..extend(const Offset(0.5005, 0.5))
        ..extend(const Offset(1.5, -0.5))
        ..end();
      expect(s.strokes.single.points, [
        const Offset(0.5, 0.5),
        const Offset(1, 0),
      ]);
    });

    test('undo and redo walk the strokes (FR-DRW-05)', () {
      final s = session();
      stroke(s, 0.2);
      stroke(s, 0.4);
      expect(s.canUndo, isTrue);
      expect(s.canRedo, isFalse);
      s.undo();
      expect(s.strokes, hasLength(1));
      expect(s.canRedo, isTrue);
      s.redo();
      expect(s.strokes, hasLength(2));
      // Drawing something new drops the redo history.
      s.undo();
      stroke(s, 0.9);
      expect(s.canRedo, isFalse);
    });

    test('undo goes back at most 50 strokes', () {
      final s = session();
      for (var i = 0; i < 60; i++) {
        stroke(s, (i % 9) / 10);
      }
      var undone = 0;
      while (s.canUndo) {
        s.undo();
        undone++;
      }
      expect(undone, 50);
      expect(s.strokes, hasLength(10));
    });

    test('clear empties the page and cannot be undone', () {
      final s = session();
      stroke(s, 0.2);
      s.clear();
      expect(s.isEmpty, isTrue);
      expect(s.canUndo, isFalse);
      expect(s.canRedo, isFalse);
    });

    test('undo is unavailable mid-stroke; a second start is ignored', () {
      final s = session();
      stroke(s, 0.2);
      s.start(const Offset(0.1, 0.1));
      expect(s.canUndo, isFalse);
      s.start(const Offset(0.9, 0.9)); // ignored
      s.extend(const Offset(0.1, 0.3));
      expect(s.end()!.points.first, const Offset(0.1, 0.1));
    });

    test('mirror is stored on the stroke and mirrorPoint reflects x', () {
      final s = session()..mirror = true;
      stroke(s, 0.2);
      expect(s.strokes.single.mirror, isTrue);
      expect(mirrorPoint(const Offset(0.2, 0.7)), const Offset(0.8, 0.7));
    });

    test('changing the background keeps the strokes (FR-DRW-04)', () {
      final s = session();
      stroke(s, 0.2);
      s.setBackground('night');
      s.setBackground('not-a-background'); // ignored
      expect(s.background, 'night');
      expect(s.strokes, hasLength(1));
    });

    test('stylus pressure is kept only when reported (FR-DRW-06)', () {
      final s = session()
        ..start(const Offset(0.1, 0.1), pressure: 0.3)
        ..extend(const Offset(0.1, 0.3), pressure: 0.9)
        ..end();
      expect(s.strokes.single.pressures, [0.3, 0.9]);
      stroke(s, 0.5);
      expect(s.strokes.last.pressures, isNull);
    });

    test('stamp strokes remember the shape', () {
      final s = session()
        ..brush = BrushType.stamp
        ..shape = 'heart';
      stroke(s, 0.3);
      expect(s.strokes.single.shape, 'heart');
    });

    test('a resumed drawing continues after its last stroke', () {
      final a = session();
      stroke(a, 0.2);
      final saved = a.document;
      final b = DrawingSession(document: saved);
      // Undo works for strokes that were loaded.
      expect(b.canUndo, isTrue);
      stroke(b, 0.6);
      expect(b.strokes.last.startMs, greaterThan(saved.strokes.last.endMs));
    });
  });

  group('DrawingDocument JSON', () {
    test('round-trips strokes, mirror, stamps and pressure', () {
      final s = session()
        ..brush = BrushType.stamp
        ..shape = 'star'
        ..mirror = true
        ..color = 0xFF112233
        ..width = 0.04
        ..start(const Offset(0.123456, 0.2), pressure: 0.5)
        ..extend(const Offset(0.3, 0.4), pressure: 0.6)
        ..end()
        ..setBackground('sky');
      final back = DrawingDocument.fromJson(s.document.toJson());
      expect(back.background, 'sky');
      final st = back.strokes.single;
      expect(st.brush, BrushType.stamp);
      expect(st.shape, 'star');
      expect(st.mirror, isTrue);
      expect(st.color, 0xFF112233);
      expect(st.points.first.dx, closeTo(0.1235, 1e-9)); // 4 decimals
      expect(st.pressures, [0.5, 0.6]);
      expect(st.times, s.strokes.single.times);
    });

    test('skips strokes it cannot read and fixes a bad background', () {
      final back = DrawingDocument.fromJson({
        'background': 'plaid',
        'strokes': [
          {
            'brush': 'warp-drive',
            'p': [0, 0],
            't': [1],
            'color': 1,
            'width': 0.1,
          },
          {
            'brush': 'crayon',
            'p': [0.1, 0.1, 0.2],
            't': [1, 2],
            'color': 1,
            'width': 0.1,
          },
          'garbage',
          {
            'brush': 'marker',
            'p': [0.1, 0.1],
            't': [5],
            'color': 7,
            'width': 0.02,
          },
        ],
      });
      expect(back.background, 'white');
      expect(back.strokes, hasLength(1));
      expect(back.strokes.single.brush, BrushType.marker);
      expect(DrawingDocument.fromJson({}).strokes, isEmpty);
    });

    test('a version 1 drawing (no aspect) is square (ADR-066)', () {
      final back = DrawingDocument.fromJson({
        'version': 1,
        'background': 'sky',
        'strokes': <Object>[],
      });
      expect(back.aspect, 1);
    });

    test('the aspect round-trips and is clamped (ADR-066)', () {
      const doc = DrawingDocument(aspect: 0.618);
      final json = doc.toJson();
      expect(json['version'], 2);
      expect(DrawingDocument.fromJson(json).aspect, closeTo(0.618, 1e-9));
      expect(DrawingDocument.fromJson({'aspect': 9}).aspect, maxDrawingAspect);
      expect(DrawingDocument.fromJson({'aspect': 0.1}).aspect, 0.5);
      expect(DrawingDocument.fromJson({'aspect': -1}).aspect, 1);
      expect(DrawingDocument.fromJson({'aspect': 'wide'}).aspect, 1);
    });
  });

  group('canvas aspect (ADR-066)', () {
    test('fitDrawingCanvas contains the aspect, never distorting', () {
      expect(fitDrawingCanvas(1, const Size(400, 600)), const Size(400, 400));
      expect(fitDrawingCanvas(2, const Size(400, 600)), const Size(400, 200));
      expect(fitDrawingCanvas(0.5, const Size(900, 400)), const Size(200, 400));
      expect(fitDrawingCanvas(1, Size.zero), Size.zero);
    });

    test('points are fractions of the width: y runs 0..1/aspect', () {
      final s = session(doc: const DrawingDocument(aspect: 0.5))
        ..start(const Offset(0.5, 1.5))
        ..extend(const Offset(2, 3))
        ..end();
      // On a canvas twice as tall as wide, y reaches 2 (not 1).
      expect(s.strokes.single.points, [
        const Offset(0.5, 1.5),
        const Offset(1, 2),
      ]);
    });

    test('a new drawing takes the shape of its space until drawn on', () {
      final s = session();
      expect(s.aspect, 1);
      expect(s.adoptAspect(1.6), isTrue);
      expect(s.aspect, 1.6);
      expect(s.adoptAspect(5), isTrue);
      expect(s.aspect, maxDrawingAspect);
      stroke(s, 0.2);
      expect(s.adoptAspect(0.7), isFalse);
      expect(s.document.aspect, maxDrawingAspect);
      // Undone strokes can come back, so the shape still stays.
      s.undo();
      expect(s.adoptAspect(0.7), isFalse);
      // A loaded drawing keeps its own shape.
      s.redo();
      final loaded = DrawingSession(document: s.document);
      expect(loaded.aspect, maxDrawingAspect);
      expect(loaded.adoptAspect(0.7), isFalse);
    });

    test('mirror reflects about the vertical centre on any aspect', () {
      // x is a fraction of the width whatever the aspect; y is untouched.
      expect(mirrorPoint(const Offset(0.1, 1.8)), const Offset(0.9, 1.8));
    });
  });

  group('ReplayPlayer', () {
    DrawingDocument doc() {
      final s = session();
      stroke(s, 0.2); // t 10..30
      stroke(s, 0.5); // t 40..60
      return s.document;
    }

    test('shows strokes in the order they were drawn', () {
      final r = ReplayPlayer(doc(), speed: 1);
      expect(r.strokesAt(Duration.zero), hasLength(1)); // first point already
      expect(r.strokesAt(Duration.zero).single.points, hasLength(1));
      expect(
        r.strokesAt(const Duration(milliseconds: 15)).single.points,
        hasLength(2),
      );
      final mid = r.strokesAt(const Duration(milliseconds: 45));
      expect(mid, hasLength(2));
      expect(mid.first.points, hasLength(3)); // first stroke complete
      expect(mid.last.points.length, lessThan(3)); // second cut short
      expect(
        r.strokesAt(r.duration + const Duration(seconds: 1)),
        hasLength(2),
      );
    });

    test('plays at 2x by default (FR-DRW-05)', () {
      final one = ReplayPlayer(doc(), speed: 1);
      final two = ReplayPlayer(doc());
      expect(
        two.duration.inMilliseconds * 2,
        closeTo(one.duration.inMilliseconds, 2),
      );
    });

    test('long pauses are shortened', () {
      final s = session();
      stroke(s, 0.2);
      final first = s.document;
      // A drawing resumed much later: its strokes start far after the first.
      final late = DrawStroke(
        brush: BrushType.crayon,
        color: 1,
        width: 0.02,
        points: const [Offset(0.5, 0.5), Offset(0.6, 0.6)],
        times: const [60000, 60020],
        seed: 1,
      );
      final r = ReplayPlayer(
        DrawingDocument(strokes: [...first.strokes, late]),
        speed: 1,
      );
      expect(r.totalMs, lessThan(1000));
      expect(r.strokesAt(r.duration), hasLength(2));
    });

    test('an empty drawing replays as nothing', () {
      final r = ReplayPlayer(const DrawingDocument());
      expect(r.duration, Duration.zero);
      expect(r.strokesAt(const Duration(seconds: 1)), isEmpty);
    });
  });
}
