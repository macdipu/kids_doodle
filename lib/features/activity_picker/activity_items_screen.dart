import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Second half of the activity-first journey: every card that has this
/// [step] (letters today; numbers and shapes once their packs ship), with
/// the stars earned in this step. A tap goes straight into the activity.
class ActivityItemsScreen extends ConsumerWidget {
  const ActivityItemsScreen({required this.step, super.key});

  final StepType step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(allCardsProvider).value;
    final starsAsync = ref.watch(stepCardStarsProvider(step));
    final stars = starsAsync.value ?? const {};
    // Only cards this activity can open, so no tile leads nowhere.
    final cards = [
      for (final c in all ?? const <ContentCard>[])
        if (stepRoute(c, step) != null) c,
    ];
    final next = cards.indexWhere((c) => (stars[c.id] ?? 0) == 0);
    final (icon, color) = stepIcons[step]!;
    return Scaffold(
      body: GameScene(
        sun: false,
        child: SafeArea(
          child: Stack(
            children: [
              if (all != null && starsAsync.hasValue)
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 104, 16, 32),
                  child: Center(
                    child: Wrap(
                      spacing: 20,
                      runSpacing: 20,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final (i, card) in cards.indexed)
                          PopIn(
                            delay: 30 * i,
                            child: _Tile(
                              label: card.display,
                              buttonKey: Key('pick_${card.id}'),
                              color:
                                  GameColors.cycle[i % GameColors.cycle.length],
                              stars: stars[card.id] ?? 0,
                              isNext: i == next,
                              onTap: () async {
                                // Finishing this card moves on to the next
                                // card in the same activity.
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
                  ),
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              // The chosen activity stays in view so the child remembers
              // what the letters are for.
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

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.buttonKey,
    required this.color,
    required this.stars,
    required this.isNext,
    required this.onTap,
  });

  final String label;
  final Key buttonKey;
  final Color color;
  final int stars;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final button = GameButton(
      key: buttonKey,
      circle: true,
      width: 96,
      height: 104,
      color: color,
      onPressed: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 52,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          height: 1,
          shadows: [
            Shadow(color: GameColors.darken(color), offset: const Offset(0, 4)),
          ],
        ),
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
              child: StarMeter(stars: stars, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
