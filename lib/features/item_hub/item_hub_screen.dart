import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/games/game_registry.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/age_rules.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/step_meter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Icon and colour of each step, shared by the hub and the activity menu.
const stepIcons = <StepType, (IconData, Color)>{
  StepType.meet: (Icons.waving_hand_rounded, GameColors.orange),
  StepType.watch: (Icons.play_circle_rounded, GameColors.blue),
  StepType.dotTrace: (Icons.gesture_rounded, GameColors.green),
  StepType.freeTrace: (Icons.edit_rounded, GameColors.teal),
  StepType.color: (Icons.palette_rounded, GameColors.pink),
  StepType.play: (Icons.sports_esports_rounded, GameColors.purple),
};

/// Steps that need a stroke set; a picture card has none, so it skips them.
const Set<StepType> strokeSteps = {
  StepType.watch,
  StepType.dotTrace,
  StepType.freeTrace,
};

/// Steps that have a screen today. Play appears locked when none of the
/// card's games is implemented, so the hub never leads to a dead end.
/// [rules] hides steps the child is too young for (free trace below 4–6,
/// ADR-029); the default shows every step.
String? stepRoute(
  ContentCard card,
  StepType step, {
  AgeRules rules = const AgeRules(AgeBand.kinder),
}) {
  if (!rules.allowsStep(step)) return null;
  if (strokeSteps.contains(step) && !card.canTrace) return null;
  return _route(card, step);
}

/// The steps [card] can open.
Set<StepType> availableSteps(
  ContentCard card, {
  AgeRules rules = const AgeRules(AgeBand.kinder),
}) => {
  for (final s in StepType.values)
    if (stepRoute(card, s, rules: rules) != null) s,
};

String? _route(ContentCard card, StepType step) => switch (step) {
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
    final available = hub == null
        ? const <StepType>{}
        : availableSteps(hub.card, rules: ref.watch(ageRulesProvider));
    bool open(StepType s) =>
        hub != null && available.contains(s) && hub.isUnlocked(s, available);
    // Tracing steps are hidden for cards without strokes; Play stays (shown
    // locked) so the row keeps its shape.
    final shown = [
      for (final s in StepType.values)
        if (!strokeSteps.contains(s) || available.contains(s)) s,
    ];
    // The step to do next: the first open one not yet done. It bounces and
    // a hand points at it, so a child who cannot read knows where to go.
    final next = hub == null
        ? null
        : StepType.values
              .where((s) => open(s) && !hub.stepStars.containsKey(s))
              .firstOrNull;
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
                            child: CardFace(
                              hub.card,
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
                            for (final (i, step) in shown.indexed)
                              _StepButton(
                                delay: 80 * i,
                                step: step,
                                unlocked: open(step),
                                isNext: step == next,
                                stars: hub.stepStars[step],
                                onTap: () async {
                                  await context.push(
                                    stepRoute(hub.card, step)!,
                                  );
                                  ref.invalidate(itemHubProvider(cardId));
                                },
                                // A locked step used to do nothing at all;
                                // now a soft boing and a spoken pointer to
                                // the step with the hand (UX audit 2026-12).
                                onLocked: () {
                                  ref.read(sfxProvider).play(Sfx.boing);
                                  unawaited(
                                    ref
                                        .read(voiceProvider)
                                        .line('prompt.locked_step'),
                                  );
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              // Every step done: the hub was a dead end. A bobbing Next
              // with the hand goes on to the next card of the same group
              // on the map (B after A), as the map's own trail would.
              if (hub != null && next == null)
                if (_nextCard(ref, hub.card) case final after?)
                  Positioned(
                    right: 16,
                    bottom: 16,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        NextButton(
                          onPressed: () => context.go('/card/${after.id}'),
                        ),
                        const Positioned(
                          right: -10,
                          bottom: -24,
                          child: IgnorePointer(child: PointingHand()),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card after [card] on its world's map, in the same group, that the
/// child sees; null after the last one or while the cards load.
ContentCard? _nextCard(WidgetRef ref, ContentCard card) {
  final cards = [
    for (final c in ref.watch(allCardsProvider).value ?? const <ContentCard>[])
      if (c.world == card.world && c.group == card.group) c,
  ];
  final i = cards.indexWhere((c) => c.id == card.id);
  return i < 0 || i + 1 >= cards.length ? null : cards[i + 1];
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.delay,
    required this.step,
    required this.unlocked,
    required this.isNext,
    required this.stars,
    required this.onTap,
    required this.onLocked,
  });

  final int delay;
  final StepType step;
  final bool unlocked;
  final bool isNext;
  final int? stars;
  final VoidCallback onTap;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = stepIcons[step]!;
    return PopIn(
      delay: delay,
      child: SizedBox(
        width: 112,
        child: Column(
          children: [
            SizedBox(
              width: 112,
              height: 112,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (isNext)
                    Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(40),
                        color: const Color(0x66FFFFFF),
                      ),
                    ),
                  Bobbing(
                    amplitude: 0,
                    scale: isNext ? 0.07 : 0,
                    period: const Duration(milliseconds: 1300),
                    // The locked button stays grey (disabled), so its tap
                    // reaches this detector instead.
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: unlocked ? null : onLocked,
                      child: GameButton(
                        key: Key('step_${step.name}'),
                        width: 104,
                        height: 104,
                        color: color,
                        icon: unlocked ? icon : Icons.lock_rounded,
                        onPressed: unlocked ? onTap : null,
                      ),
                    ),
                  ),
                  if (isNext)
                    const Positioned(
                      right: -14,
                      bottom: -20,
                      child: PointingHand(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0x33000000),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: StepMeter(step: step, stars: stars ?? 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
