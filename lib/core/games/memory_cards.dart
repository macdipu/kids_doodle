import 'dart:math';
import 'dart:ui';

import 'package:smart_kids_doodle/core/games/game_data.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/game_demo.dart';
import 'package:smart_kids_doodle/core/shapes/shape_paths.dart';

/// One card on the table. [face] is a shape name (drawn as the shape in its
/// colour) or a letter or numeral (drawn as itself).
class MemoryCard {
  const MemoryCard({
    required this.id,
    required this.face,
    required this.center,
    required this.size,
  });

  final String id;
  final String face;
  final Offset center;
  final double size;

  /// Whether [face] is a shape rather than a letter or numeral.
  bool get isShape => shapeColors.containsKey(face);

  Rect get rect => Rect.fromCenter(center: center, width: size, height: size);
}

/// What a tap on a card did.
enum MemoryTap {
  /// Nothing: the card is matched or already face up.
  ignored,

  /// Turned over as the first of a pair.
  flipped,

  /// Turned over and matches the open card: both stay up.
  match,

  /// Turned over and does not match: both turn back on the next tap or
  /// when [MemoryRound.closeMismatch] is called.
  mismatch,
}

/// Memory cards (FR-GAM-01): find the pairs. Pure Dart; the host turns a
/// mismatch back after a moment.
class MemoryRound extends GameRound {
  MemoryRound(this.cards);

  final List<MemoryCard> cards;
  final Set<int> matched = {};
  final List<int> _open = [];

  /// Cards face up but not yet matched (0, 1 or 2).
  List<int> get open => List.unmodifiable(_open);

  bool isFaceUp(int i) => matched.contains(i) || _open.contains(i);

  bool get isComplete => matched.length == cards.length;

  /// A tap on the first card still face down: turning cards is the
  /// gesture, and no card gives a pair away (ADR-070).
  @override
  GameDemo? answerDemo() {
    for (var i = 0; i < cards.length; i++) {
      if (!isFaceUp(i)) return TapDemo(cards[i].center);
    }
    return null;
  }

  /// The other card with the same face.
  int partnerOf(int i) {
    for (var j = 0; j < cards.length; j++) {
      if (j != i && cards[j].face == cards[i].face) return j;
    }
    return i;
  }

  int indexOf(String id) => cards.indexWhere((c) => c.id == id);

  MemoryTap tap(int i) {
    if (i < 0 || i >= cards.length || isFaceUp(i)) return MemoryTap.ignored;
    // A pair that did not match turns back as soon as the child goes on.
    if (_open.length == 2) closeMismatch();
    _open.add(i);
    if (_open.length == 1) return MemoryTap.flipped;
    final first = _open.first;
    if (cards[first].face == cards[i].face) {
      matched.addAll(_open);
      _open.clear();
      return MemoryTap.match;
    }
    return MemoryTap.mismatch;
  }

  /// Turns an unmatched pair back over.
  void closeMismatch() {
    if (_open.length == 2) _open.clear();
  }
}

/// Lays out and deals memory cards. Each level gives `pairs` (2–8) and
/// `faces` (shape names, letters, numerals or picture card ids; at least
/// `pairs` of them).
class MemoryCardsGame extends GameDefinition {
  const MemoryCardsGame({this.id = 'memory_cards'});

  static const gap = 12.0;

  /// Cards never get bigger than this (dp), however roomy the board.
  static const maxCard = 180.0;

  /// `memory_cards` (shapes and letters), `picture_memory` (picture
  /// cards; faces come from the card's group through `byGroup`) or
  /// `color_memory` (colour cards).
  @override
  final String id;

  @override
  MemoryRound buildRound(GameData data, int level, Random rng, Size board) {
    final l = data.level(level);
    final faces = (l['faces'] as List).cast<String>().toList()..shuffle(rng);
    final pairs = min(l['pairs'] as int, faces.length);
    final deck = [
      for (final f in faces.take(pairs)) ...[f, f],
    ]..shuffle(rng);
    final (cols, size) = _fit(deck.length, board);
    final rows = (deck.length / cols).ceil();
    final width = cols * size + (cols - 1) * gap;
    final height = rows * size + (rows - 1) * gap;
    final left = (board.width - width) / 2;
    final top = (board.height - height) / 2;
    return MemoryRound([
      for (var i = 0; i < deck.length; i++)
        MemoryCard(
          id: 'c$i',
          face: deck[i],
          size: size,
          center: Offset(
            left + (i % cols) * (size + gap) + size / 2,
            top + (i ~/ cols) * (size + gap) + size / 2,
          ),
        ),
    ]);
  }

  /// The column count that gives the biggest square cards on [board].
  static (int, double) _fit(int count, Size board) {
    var best = (count, 0.0);
    for (var cols = 1; cols <= count; cols++) {
      final rows = (count / cols).ceil();
      final size = min(
        (board.width - (cols - 1) * gap) / cols,
        (board.height - (rows - 1) * gap) / rows,
      );
      if (size > best.$2) best = (cols, size);
    }
    return (best.$1, min(best.$2, maxCard));
  }
}
