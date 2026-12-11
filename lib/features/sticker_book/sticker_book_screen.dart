import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/star_counter.dart';
import 'package:smart_kids_doodle/core/widgets/sticker_badge.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Every card as a sticker slot: earned ones in colour, the rest as grey
/// outlines to collect. Shows the total star count too.
class StickerBookScreen extends ConsumerWidget {
  const StickerBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worlds = ref.watch(availableWorldsProvider).value ?? const [];
    final owned = ref.watch(ownedStickersProvider).value ?? const {};
    final stars = ref.watch(totalStarsProvider).value ?? 0;
    final cards = [
      for (final w in worlds) ...?ref.watch(worldCardsProvider(w)).value,
    ];
    return Scaffold(
      body: GameScene(
        kind: SceneKind.candy,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 104, 16, 16),
                child: GridView.extent(
                  maxCrossAxisExtent: 112,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  children: [
                    for (final c in cards)
                      StickerBadge(
                        key: Key(
                          owned.contains(c.id)
                              ? 'sticker_${c.id}'
                              : 'sticker_locked_${c.id}',
                        ),
                        glyph: c.display,
                        colorIndex: c.order,
                        locked: !owned.contains(c.id),
                      ),
                  ],
                ),
              ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              Positioned(
                top: 16,
                right: 16,
                child: StarCounter(
                  stars: stars,
                  countKey: const Key('total_stars'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
