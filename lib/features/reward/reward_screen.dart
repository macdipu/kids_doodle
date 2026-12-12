import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/confetti_burst.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/sticker_badge.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/reward/praise_chooser.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Celebrates a finished activity: 1-3 stars (always at least one) and, the
/// first time a card is completed, its sticker (FR-RWD-01/02, FR-TRC-10).
class RewardScreen extends ConsumerStatefulWidget {
  const RewardScreen({super.key});

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(sfxProvider).play(Sfx.cheer);
    _praise();
  }

  /// Says one of the voice pack's praise lines, not the last one said
  /// (UX audit minor 13).
  void _praise() {
    final voice = ref.read(voiceProvider);
    final key = ref
        .read(praiseChooserProvider)
        .next(voice.book.keysWithPrefix('praise.'));
    if (key != null) unawaited(voice.line(key));
  }

  @override
  Widget build(BuildContext context) {
    final completion = ref.watch(lastCompletionProvider);
    if (completion == null) {
      // Nothing to celebrate (e.g. a reload): quietly return to the map.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/home');
      });
      return const Scaffold();
    }
    final stars = completion.outcome.stars.clamp(1, 3);
    final card = ref
        .watch(contentRepositoryProvider)
        .value
        ?.card(completion.cardId);

    return Scaffold(
      body: GameScene(
        kind: SceneKind.sunset,
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < 3; i++)
                          PopIn(
                            delay: i * 250,
                            child: Padding(
                              // The middle star sits higher, like a podium.
                              padding: EdgeInsets.only(bottom: i == 1 ? 28 : 0),
                              child: Icon(
                                i < stars
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                key: Key(
                                  i < stars
                                      ? 'reward_star_on'
                                      : 'reward_star_off',
                                ),
                                size: i == 1 ? 136 : 108,
                                color: i < stars
                                    ? GameColors.yellow
                                    : const Color(0xCCFFFFFF),
                                shadows: const [
                                  Shadow(
                                    color: Color(0xFFE08E00),
                                    offset: Offset(0, 6),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (completion.outcome.newSticker && card != null) ...[
                      const SizedBox(height: 24),
                      PopIn(
                        delay: 900,
                        child: Bobbing(
                          amplitude: 0,
                          scale: 0.06,
                          child: StickerBadge(
                            key: const Key('reward_sticker'),
                            card: card,
                            size: 168,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: PopIn(
                  delay: 400,
                  child: Mascot(
                    key: const Key('mascot'),
                    size: 150,
                    mood: MascotMood.cheer,
                    onTap: _praise,
                  ),
                ),
              ),
              const Positioned.fill(child: ConfettiBurst()),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              // After free trace a 4–6 child may also write the letter from
              // memory (FR-TRC-06, ADR-050). Optional: Next is unchanged.
              if (completion.step == StepType.freeTrace &&
                  (card?.canTrace ?? false) &&
                  ref.watch(ageRulesProvider).allowsStep(StepType.freeTrace))
                Positioned(
                  // Above Next, centred on it, clear of the mascot.
                  right: 28,
                  bottom: 112,
                  child: PopIn(
                    delay: 600,
                    child: GameButton(
                      key: const Key('memory_trace_button'),
                      circle: true,
                      width: 80,
                      height: 80,
                      color: GameColors.purple,
                      icon: Icons.psychology_rounded,
                      semanticLabel: 'from memory',
                      onPressed: () => context.go(
                        '/card/${completion.cardId}/trace?mode=memory',
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 16,
                bottom: 16,
                child: NextButton(
                  onPressed: () => context.go(
                    afterStepRoute(ref, completion.cardId, completion.step),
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
