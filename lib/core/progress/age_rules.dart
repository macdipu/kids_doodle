import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';

/// What a child of an age band sees and how the child screens feel
/// (ADR-029). Pure Dart, so the rules are unit-tested on their own.
///
/// - 2–3 (toddler): pictures first, tracing with dots only, no words;
///   everything 20 % bigger, livelier motion, Doodle repeats the hint when
///   the child goes quiet.
/// - 3–4 (preK): letters first, no free trace or words; today's sizes.
/// - 4–6 (kinder): everything, including words, free trace and word games;
///   calmer motion.
class AgeRules {
  const AgeRules(this.band);

  /// The band a child plays at: the parent's difficulty override if set,
  /// else the child's age band; preK when no child is active.
  factory AgeRules.of(ChildProfile? child) => AgeRules(
    child?.settings.difficultyOverride ?? child?.ageBand ?? AgeBand.preK,
  );

  final AgeBand band;

  bool get _kinder => band == AgeBand.kinder;

  /// Word cards and their word games are for 4–6.
  bool showsCard(ContentCard card) => _kinder || !card.isWord;

  /// Free trace is for 4–6; younger children trace with dots.
  bool allowsStep(StepType step) => _kinder || step != StepType.freeTrace;

  /// [worlds] in the order this child sees them: pictures lead for 2–3.
  List<WorldId> orderWorlds(List<WorldId> worlds) => band == AgeBand.toddler
      ? [
          ...worlds.where((w) => w == WorldId.natureGarden),
          ...worlds.where((w) => w != WorldId.natureGarden),
        ]
      : worlds;

  /// How much bigger every child screen is drawn (buttons, cards, tiles).
  double get uiScale => band == AgeBand.toddler ? 1.2 : 1.0;

  /// How much looping motion (bobbing, breathing) there is.
  double get motion => switch (band) {
    AgeBand.toddler => 1.4,
    AgeBand.preK => 1.0,
    AgeBand.kinder => 0.5,
  };

  /// Whether Doodle repeats the spoken hint after a quiet spell.
  bool get idlePrompts => band == AgeBand.toddler;

  /// Whether a game's demo hand opens every round, not only the first
  /// (ADR-070): a 2–3 year old forgets the gesture between rounds, and
  /// each round lays out new pieces.
  bool get gameDemoEveryRound => band == AgeBand.toddler;

  /// Coloring shows fewer choices at once (UX audit minor 10): 2–3 gets
  /// fill, free paint, magic reveal and stickers, the first
  /// [coloringColors] colours, and no rainbow, glitter, pattern or pot.
  bool get simpleColoring => band == AgeBand.toddler;

  /// How many of the kid palette's colours coloring offers.
  int get coloringColors => band == AgeBand.toddler ? 8 : 12;
}
