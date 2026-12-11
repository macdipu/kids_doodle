import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/audio/sfx.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_providers.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_service.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';
import 'package:smart_kids_doodle/core/widgets/star_counter.dart';
import 'package:smart_kids_doodle/core/widgets/wearable_painter.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Buddy wardrobe (FR-RWD-03, ADR-055): Doodle big on one side, the items
/// on the other. An item not yet owned shows its price as star pips; one
/// the child can afford is bought with a tap (stars go down, Doodle puts it
/// on), one they cannot afford looks locked and the voice says to collect
/// more stars. Owned items go on and off for free. No text: pictures,
/// pips and voice only.
class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref
              .read(audioServiceProvider)
              .speak('Dress up Doodle! Use your stars.'),
        );
      }
    });
  }

  Future<void> _tap(WardrobeItem item, WardrobeState state) async {
    if (_busy) return;
    final profile = ref.read(activeProfileProvider).value;
    if (profile == null) return;
    final audio = ref.read(audioServiceProvider);
    final sfx = ref.read(sfxProvider);
    final owned = state.owned.contains(item.id);
    if (!owned && state.stars < item.price) {
      // Locked: a soft spring and a hint, never a scolding (rule 5).
      sfx.play(Sfx.boing);
      unawaited(
        audio.speak(
          'The ${item.name} needs more stars. Play a game to win stars!',
        ),
      );
      return;
    }
    setState(() => _busy = true);
    final service = ref.read(wardrobeServiceProvider);
    try {
      if (owned) {
        final on = await service.toggle(profile.id, item);
        sfx.play(on ? Sfx.sparkle : Sfx.pop);
        if (on) unawaited(audio.speak(item.name));
      } else {
        final result = await service.buy(profile.id, item);
        if (result == BuyResult.bought) {
          sfx.play(Sfx.sparkle);
          unawaited(audio.speak('You got the ${item.name}!'));
        }
      }
    } on Object catch (e) {
      debugPrint('Wardrobe change failed: $e'); // never shown to a child
    }
    ref
      ..invalidate(wardrobeStateProvider)
      ..invalidate(spendableStarsProvider);
    try {
      await ref.read(wardrobeStateProvider.future);
    } on Object {
      // The provider already falls back to an empty wardrobe.
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(wardrobeCatalogProvider).value ?? const [];
    final state = ref.watch(wardrobeStateProvider).value;
    final worn = state == null
        ? const <WardrobeItem>[]
        : ref.watch(wornItemsProvider).value ?? const <WardrobeItem>[];
    final audio = ref.read(audioServiceProvider);

    final doodle = FittedBox(
      fit: BoxFit.scaleDown,
      child: Mascot(
        key: const Key('wardrobe_mascot'),
        size: 180,
        wearing: worn,
        onTap: () => unawaited(audio.speak('Look at me!')),
      ),
    );
    final grid = state == null
        ? const SizedBox.shrink()
        : GridView.extent(
            padding: const EdgeInsets.all(8),
            maxCrossAxisExtent: 150,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.9,
            children: [
              for (final item in items)
                _ItemTile(
                  item: item,
                  state: state,
                  onTap: () => unawaited(_tap(item, state)),
                ),
            ],
          );

    return Scaffold(
      body: GameScene(
        kind: SceneKind.candy,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 96, 16, 16),
                child: LayoutBuilder(
                  builder: (context, box) {
                    // Side by side in landscape, Doodle on top in portrait.
                    if (box.maxWidth > box.maxHeight) {
                      return Row(
                        children: [
                          SizedBox(width: box.maxWidth * 0.35, child: doodle),
                          const SizedBox(width: 16),
                          Expanded(child: grid),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        SizedBox(height: box.maxHeight * 0.32, child: doodle),
                        const SizedBox(height: 12),
                        Expanded(child: grid),
                      ],
                    );
                  },
                ),
              ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
              Positioned(
                top: 16,
                right: 16,
                child: StarCounter(
                  stars: state?.stars ?? 0,
                  countKey: const Key('wardrobe_stars'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One item: the thing itself, then a tick when worn, nothing more when
/// owned, or its price as star pips. Locked items are grey with a padlock.
class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.item,
    required this.state,
    required this.onTap,
  });

  final WardrobeItem item;
  final WardrobeState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final owned = state.owned.contains(item.id);
    final worn = state.isWorn(item);
    final locked = !owned && state.stars < item.price;
    final key = owned
        ? 'wardrobe_owned_${item.id}'
        : locked
        ? 'wardrobe_locked_${item.id}'
        : 'wardrobe_buy_${item.id}';
    return LayoutBuilder(
      builder: (context, box) => GameButton(
        key: Key(key),
        width: box.maxWidth,
        height: box.maxHeight,
        color: worn
            ? GameColors.green
            : owned
            ? GameColors.blue
            : locked
            ? GameColors.grey
            : GameColors.orange,
        semanticLabel: item.name,
        onPressed: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Opacity(
                        opacity: locked ? 0.45 : 1,
                        child: CustomPaint(painter: WearablePainter(item)),
                      ),
                      if (locked)
                        const Align(
                          alignment: Alignment.bottomRight,
                          child: Icon(
                            Icons.lock_rounded,
                            size: 28,
                            color: GameColors.ink,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 24,
                child: worn
                    ? const Icon(
                        Icons.check_circle_rounded,
                        key: Key('wardrobe_worn_tick'),
                        size: 24,
                        color: Colors.white,
                      )
                    : owned
                    ? null
                    : FittedBox(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < item.price; i++)
                              Icon(
                                Icons.star_rounded,
                                key: ValueKey('price_pip_$i'),
                                size: 24,
                                color: GameColors.yellow,
                                shadows: const [
                                  Shadow(
                                    color: Color(0xFFE08E00),
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                          ],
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
