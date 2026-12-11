import 'package:smart_kids_doodle/core/games/balloon_pop.dart';
import 'package:smart_kids_doodle/core/games/bubble_count.dart';
import 'package:smart_kids_doodle/core/games/build_picture.dart';
import 'package:smart_kids_doodle/core/games/color_sort.dart';
import 'package:smart_kids_doodle/core/games/count_drop.dart';
import 'package:smart_kids_doodle/core/games/dot_to_dot.dart';
import 'package:smart_kids_doodle/core/games/feed_monster.dart';
import 'package:smart_kids_doodle/core/games/game_definition.dart';
import 'package:smart_kids_doodle/core/games/memory_cards.dart';
import 'package:smart_kids_doodle/core/games/missing_letter.dart';
import 'package:smart_kids_doodle/core/games/number_train.dart';
import 'package:smart_kids_doodle/core/games/odd_one_out.dart';
import 'package:smart_kids_doodle/core/games/picture_sort.dart';
import 'package:smart_kids_doodle/core/games/shadow_match.dart';
import 'package:smart_kids_doodle/core/games/shape_sorter.dart';
import 'package:smart_kids_doodle/core/games/size_order.dart';
import 'package:smart_kids_doodle/core/games/sound_safari.dart';
import 'package:smart_kids_doodle/core/games/word_picture.dart';

/// Game id → definition (drag games and tap games). A new game is one
/// class, one entry here and one `games/<id>.json` file.
class GameRegistry {
  const GameRegistry._();

  static const Map<String, GameDefinition> games = {
    'shape_sorter': ShapeSorterGame(),
    'shadow_match': ShadowMatchGame(),
    'color_sort': ColorSortGame(),
    'size_order': SizeOrderGame(),
    'number_train': NumberTrainGame(),
    'count_drop': CountDropGame(),
    'build_picture': BuildPictureGame(),
    'memory_cards': MemoryCardsGame(),
    'picture_memory': MemoryCardsGame(id: 'picture_memory'),
    'color_memory': MemoryCardsGame(id: 'color_memory'),
    'word_picture': WordPictureGame(),
    'letter_picture': WordPictureGame(id: 'letter_picture'),
    'odd_one_out': OddOneOutGame(),
    'missing_letter': MissingLetterGame(),
    'missing_number': MissingLetterGame(id: 'missing_number'),
    'balloon_pop': BalloonPopGame(),
    'bubble_count': BubbleCountGame(),
    'dot_to_dot': DotToDotGame(),
    'feed_monster': FeedMonsterGame(),
    'picture_sort': PictureSortGame(),
    'sound_safari': SoundSafariGame(),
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
