import 'dart:math' as math;
import 'dart:ui';

import 'package:smart_kids_doodle/core/coloring/coloring_document.dart';

/// Moves, resizes and turns one sticker with one or two fingers (FR-COL-06).
/// One finger drags it; two pinch to resize and twist to rotate it about
/// their midpoint. Points are in page units. Whenever a finger joins or
/// lifts, the gesture starts again from where the sticker is, so it never
/// jumps.
class StickerGesture {
  StickerGesture(
    StickerPlacement sticker, {
    required this.minSize,
    required this.maxSize,
  }) : _start = sticker,
       _current = sticker;

  final double minSize;
  final double maxSize;

  StickerPlacement _start;
  StickerPlacement _current;
  Map<int, Offset> _from = {};
  final Map<int, Offset> _now = {};

  /// Where the sticker is now.
  StickerPlacement get sticker => _current;

  /// Fingers on the sticker; the gesture ends when the last one lifts.
  bool get isActive => _now.isNotEmpty;

  bool has(int pointer) => _now.containsKey(pointer);

  /// A finger goes down. A third finger is ignored.
  void add(int pointer, Offset p) {
    if (_now.length >= 2) return;
    _now[pointer] = p;
    _rebase();
  }

  void move(int pointer, Offset p) {
    if (!_now.containsKey(pointer)) return;
    _now[pointer] = p;
    _current = _transform();
  }

  void remove(int pointer) {
    if (_now.remove(pointer) == null) return;
    _rebase();
  }

  void _rebase() {
    _start = _current;
    _from = Map.of(_now);
  }

  StickerPlacement _transform() {
    final ids = _from.keys.where(_now.containsKey).toList();
    if (ids.isEmpty) return _start;
    if (ids.length == 1) {
      final id = ids.single;
      return _start.copyWith(center: _start.center + (_now[id]! - _from[id]!));
    }
    final a0 = _from[ids[0]]!;
    final b0 = _from[ids[1]]!;
    final a1 = _now[ids[0]]!;
    final b1 = _now[ids[1]]!;
    final mid0 = (a0 + b0) / 2;
    final mid1 = (a1 + b1) / 2;
    final d0 = (b0 - a0).distance;
    final d1 = (b1 - a1).distance;
    final scale = d0 < 1 ? 1.0 : d1 / d0;
    final turn = (b1 - a1).direction - (b0 - a0).direction;
    // The sticker's centre turns and scales about the fingers' midpoint.
    final offset = _start.center - mid0;
    final rotated = Offset(
      offset.dx * math.cos(turn) - offset.dy * math.sin(turn),
      offset.dx * math.sin(turn) + offset.dy * math.cos(turn),
    );
    final size = (_start.size * scale).clamp(minSize, maxSize);
    return _start.copyWith(
      center: mid1 + rotated * (size / _start.size),
      size: size,
      rotation: _start.rotation + turn,
    );
  }
}
