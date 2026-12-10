import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';

/// Game id → definition. A new game is one class, one entry here and one
/// `games/<id>.json` file.
class GameRegistry {
  const GameRegistry._();

  static const Map<String, GameDefinition> games = {
    'shape_sorter': ShapeSorterGame(),
  };

  static GameDefinition? of(String id) => games[id];

  /// First of [ids] that has a definition, or null.
  static String? firstPlayable(Iterable<String> ids) {
    for (final id in ids) {
      if (games.containsKey(id)) return id;
    }
    return null;
  }
}
