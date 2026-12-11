import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/widgets/big_glyph.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

const _stepIcons = <StepType, (IconData, Color)>{
  StepType.meet: (Icons.waving_hand_rounded, GameColors.orange),
  StepType.watch: (Icons.play_circle_rounded, GameColors.blue),
  StepType.dotTrace: (Icons.gesture_rounded, GameColors.green),
  StepType.freeTrace: (Icons.edit_rounded, GameColors.teal),
  StepType.color: (Icons.palette_rounded, GameColors.pink),
  StepType.play: (Icons.sports_esports_rounded, GameColors.purple),
};

/// Steps that have a screen today. Play appears locked when none of the
/// card's games is implemented, so the hub never leads to a dead end.
String? stepRoute(ContentCard card, StepType step) => switch (step) {
  StepType.meet => '/card/${card.id}/meet',
  StepType.watch => '/card/${card.id}/watch',
  StepType.dotTrace => '/card/${card.id}/trace?mode=dotGuide',
  StepType.freeTrace => '/card/${card.id}/trace?mode=free',
  StepType.color =>
    card.coloringPageId == null
        ? null
        : '/coloring/${card.coloringPageId}?card=${card.id}',
  StepType.play =>
    GameRegistry.firstPlayable(card.gameIds) == null
        ? null
        : '/card/${card.id}/play',
};

/// The six steps for one card, with lock state (FR-HOME-04).
class ItemHubScreen extends ConsumerWidget {
  const ItemHubScreen({required this.cardId, super.key});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hub = ref.watch(itemHubProvider(cardId)).value;
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              if (hub != null)
                Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PopIn(
                          child: Bobbing(
                            child: BigGlyph(
                              hub.card.display,
                              glyphKey: const Key('hub_glyph'),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final (i, step) in StepType.values.indexed)
                              _StepButton(
                                delay: 80 * i,
                                step: step,
                                unlocked:
                                    stepRoute(hub.card, step) != null &&
                                    hub.isUnlocked(step),
                                stars: hub.stepStars[step],
                                onTap: () async {
                                  await context.push(
                                    stepRoute(hub.card, step)!,
                                  );
                                  ref.invalidate(itemHubProvider(cardId));
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.delay,
    required this.step,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });

  final int delay;
  final StepType step;
  final bool unlocked;
  final int? stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _stepIcons[step]!;
    return PopIn(
      delay: delay,
      child: SizedBox(
        width: 112,
        child: Column(
          children: [
            GameButton(
              key: Key('step_${step.name}'),
              width: 104,
              height: 104,
              color: color,
              icon: unlocked ? icon : Icons.lock_rounded,
              onPressed: unlocked ? onTap : null,
            ),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: StarMeter(stars: stars ?? 0, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
