import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

/// Which alphabets' cards a child sees (FR-LOC-01, ADR-057): the parent
/// picks alphabet packs per child (`ProfileSettings.alphabetPacks`).
///
/// - A card with a `script` shows when that script is picked.
/// - A word card shows when every letter it is spelled with shows.
/// - Cards without a script (pictures, shapes, colours) always show.
///
/// Only scripts that are installed count. If none of the picked ones is
/// (a backup from a device with other packs), every card shows, so the
/// child never meets an empty map.
class AlphabetFilter {
  AlphabetFilter({
    required Iterable<ScriptId> picked,
    required Iterable<ScriptId> installed,
    required this.cardById,
  }) : scripts = picked.toSet().intersection(installed.toSet());

  /// The filter for a child's [settings] (defaults while no child is
  /// active) over the scripts installed in [repo].
  factory AlphabetFilter.forChild(
    ContentRepository repo,
    ProfileSettings? settings,
  ) => AlphabetFilter(
    picked: (settings ?? const ProfileSettings()).alphabetPacks,
    installed: [for (final p in repo.scriptPacks) p.script!],
    cardById: repo.card,
  );

  /// The picked scripts that are installed; empty means no filtering.
  final Set<ScriptId> scripts;

  /// Looks a word's letters up.
  final ContentCard? Function(String id) cardById;

  bool showsCard(ContentCard card) {
    if (scripts.isEmpty) return true;
    final script = card.script;
    if (script != null) return scripts.contains(script);
    for (final id in card.letters) {
      final letter = cardById(id);
      if (letter != null && !showsCard(letter)) return false;
    }
    return true;
  }
}
