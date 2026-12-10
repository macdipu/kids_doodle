import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

const _stepIcons = <StepType, IconData>{
  StepType.meet: Icons.waving_hand_rounded,
  StepType.watch: Icons.play_circle_rounded,
  StepType.dotTrace: Icons.gesture_rounded,
  StepType.freeTrace: Icons.edit_rounded,
  StepType.color: Icons.palette_rounded,
  StepType.play: Icons.sports_esports_rounded,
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
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            if (hub != null)
              Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        hub.card.display,
                        key: const Key('hub_glyph'),
                        style: const TextStyle(
                          fontSize: 160,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final step in StepType.values)
                            _StepButton(
                              step: step,
                              unlocked:
                                  stepRoute(hub.card, step) != null &&
                                  hub.isUnlocked(step),
                              stars: hub.stepStars[step],
                              onTap: () async {
                                await context.push(stepRoute(hub.card, step)!);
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
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.step,
    required this.unlocked,
    required this.stars,
    required this.onTap,
  });

  final StepType step;
  final bool unlocked;
  final int? stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1 : 0.45,
      child: SizedBox(
        width: 104,
        child: Column(
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: IconButton.filled(
                key: Key('step_${step.name}'),
                iconSize: 52,
                onPressed: unlocked ? onTap : null,
                icon: Icon(unlocked ? _stepIcons[step] : Icons.lock_rounded),
              ),
            ),
            const SizedBox(height: 4),
            StarMeter(stars: stars ?? 0, size: 22),
          ],
        ),
      ),
    );
  }
}
