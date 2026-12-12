import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/step_meter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Accessibility labels of card groups (FR-HOME-07). What a child hears
/// comes from the voice pack (`group.<id>`, FR-LOC-01).
const groupNames = <String, String>{
  'letters': 'Letters',
  'numbers': 'Numbers',
  'shapes': 'Shapes',
  'colors': 'Colors',
  'animals': 'Animals',
  'birds': 'Birds',
  'fruits': 'Fruits',
  'vegetables': 'Vegetables',
  'vehicles': 'Vehicles',
  'things': 'Things',
  'words': 'Words',
};

/// Groups drawn as a sign of their own instead of their first card, where
/// that card would look like another group's: the red colour card is an
/// apple, like the fruits (UX audit minor 11).
const groupIcons = <String, IconData>{'colors': Icons.palette_rounded};

/// Second half of the activity-first journey: the cards that have this
/// [step], one group at a time (letters, animals, birds, fruits…), with
/// the stars earned in this step. A tap goes straight into the activity.
class ActivityItemsScreen extends ConsumerStatefulWidget {
  const ActivityItemsScreen({required this.step, this.group, super.key});

  final StepType step;

  /// Group to open on (the one just finished, when coming back).
  final String? group;

  @override
  ConsumerState<ActivityItemsScreen> createState() =>
      _ActivityItemsScreenState();
}

class _ActivityItemsScreenState extends ConsumerState<ActivityItemsScreen> {
  String? _group;

  /// Says what to do on entry (UX audit minor 11, ADR-069).
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(ref.read(voiceProvider).line('prompt.pick_item'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final all = ref.watch(allCardsProvider).value;
    final rules = ref.watch(ageRulesProvider);
    final starsAsync = ref.watch(stepCardStarsProvider(step));
    final stars = starsAsync.value ?? const {};
    // Only cards this activity can open, so no tile leads nowhere.
    final usable = [
      for (final c in all ?? const <ContentCard>[])
        if (stepRoute(c, step, rules: rules) != null) c,
    ];
    // Groups in content order, each shown by its first card.
    final firstOfGroup = <String, ContentCard>{};
    for (final c in usable) {
      firstOfGroup.putIfAbsent(c.group, () => c);
    }
    final groups = firstOfGroup.keys.toList();
    final group = groups.contains(_group)
        ? _group!
        : groups.contains(widget.group)
        ? widget.group!
        : groups.firstOrNull;
    final cards = [
      for (final c in usable)
        if (c.group == group) c,
    ];
    final next = cards.indexWhere((c) => (stars[c.id] ?? 0) == 0);
    final (icon, color) = stepIcons[step]!;
    final voice = ref.read(voiceProvider);
    final showGroups = groups.length > 1;
    return Scaffold(
      body: GameScene(
        sun: false,
        child: SafeArea(
          child: Stack(
            children: [
              if (all != null && starsAsync.hasValue)
                SingleChildScrollView(
                  key: ValueKey(group),
                  padding: const EdgeInsets.fromLTRB(16, 100, 16, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Every group in view, on more lines when they do not
                      // fit: no sideways scrolling (UX rule: no hidden
                      // gestures).
                      if (showGroups)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final g in groups)
                                _GroupButton(
                                  group: g,
                                  face: firstOfGroup[g]!,
                                  selected: g == group,
                                  onTap: () {
                                    unawaited(voice.line('group.$g'));
                                    setState(() => _group = g);
                                  },
                                ),
                            ],
                          ),
                        ),
                      Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final (i, card) in cards.indexed)
                            PopIn(
                              delay: 30 * i,
                              child: _Tile(
                                card: card,
                                color: GameColors
                                    .cycle[i % GameColors.cycle.length],
                                step: step,
                                stars: stars[card.id] ?? 0,
                                isNext: i == next,
                                onTap: () async {
                                  if (card.showsPicture) {
                                    unawaited(voice.card(card.id));
                                  }
                                  // Finishing this card moves on to the next
                                  // card of its group in the same activity.
                                  ref
                                      .read(activityJourneyProvider.notifier)
                                      .start(step);
                                  await context.push(stepRoute(card, step)!);
                                  ref
                                    ..invalidate(stepCardStarsProvider(step))
                                    ..invalidate(cardStarsProvider);
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              // The chosen activity stays in view so the child remembers
              // what the cards are for.
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: IgnorePointer(
                    child: Container(
                      key: const Key('activity_badge'),
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 5),
                        boxShadow: [
                          BoxShadow(
                            color: GameColors.darken(color),
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Icon(icon, size: 44, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One group in the category row, drawn as its first card (A for letters,
/// the cat for animals). The chosen one is raised with a gold ring.
class _GroupButton extends StatelessWidget {
  const _GroupButton({
    required this.group,
    required this.face,
    required this.selected,
    required this.onTap,
  });

  final String group;
  final ContentCard face;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Pictures, shapes and colours are drawn in colour on white; letters,
    // numbers and words in white on blue.
    final onWhite = face.facesOnWhite;
    return AnimatedScale(
      scale: selected ? 1.1 : 0.9,
      duration: const Duration(milliseconds: 150),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? GameColors.gold : Colors.transparent,
            width: 5,
          ),
        ),
        child: GameButton(
          key: Key('group_$group'),
          circle: true,
          width: 76,
          height: 80,
          color: onWhite ? GameColors.white : GameColors.blue,
          semanticLabel: groupNames[group] ?? group,
          onPressed: onTap,
          child: switch (groupIcons[group]) {
            // A rainbow palette, so it reads as "colours".
            final IconData icon => ShaderMask(
              key: Key('group_icon_$group'),
              shaderCallback: (rect) => const SweepGradient(
                colors: [
                  GameColors.red,
                  GameColors.orange,
                  GameColors.yellow,
                  GameColors.green,
                  GameColors.blue,
                  GameColors.purple,
                  GameColors.red,
                ],
              ).createShader(rect),
              child: Icon(icon, size: 56, color: GameColors.white),
            ),
            null => CardFace(face, size: onWhite ? 60 : 40, plain: true),
          },
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.card,
    required this.step,
    required this.color,
    required this.stars,
    required this.isNext,
    required this.onTap,
  });

  final ContentCard card;
  final StepType step;
  final Color color;
  final int stars;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final button = GameButton(
      key: Key('pick_${card.id}'),
      circle: true,
      width: 96,
      height: 104,
      color: card.showsPicture ? GameColors.white : color,
      onPressed: onTap,
      child: CardFace(
        card,
        size: card.showsPicture ? 76 : 52,
        plain: !card.showsPicture,
      ),
    );
    return SizedBox(
      width: 112,
      child: Column(
        children: [
          SizedBox(
            height: 112,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (isNext)
                  Bobbing(
                    amplitude: 0,
                    scale: 0.06,
                    period: const Duration(milliseconds: 1300),
                    child: button,
                  )
                else
                  button,
                if (isNext)
                  const Positioned(
                    right: -10,
                    bottom: -14,
                    child: PointingHand(),
                  ),
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x40000000),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: StepMeter(step: step, stars: stars, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
