import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Grid of a world's cards with 0-3 stars each (FR-HOME-03), as a level
/// select: one candy tile per card, colours cycling.
class ItemPickerScreen extends ConsumerWidget {
  const ItemPickerScreen({required this.world, super.key});

  final WorldId world;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(worldCardsProvider(world)).value ?? const [];
    final stars = ref.watch(cardStarsProvider).value ?? const {};
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 104, 16, 0),
                child: GridView.extent(
                  maxCrossAxisExtent: 136,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.82,
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final (i, c) in cards.indexed)
                      PopIn(
                        delay: 30 * (i % 12),
                        child: Column(
                          children: [
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, box) => GameButton(
                                  key: Key('card_${c.id}'),
                                  width: box.maxWidth,
                                  height: box.maxHeight,
                                  color: GameColors
                                      .cycle[i % GameColors.cycle.length],
                                  onPressed: () async {
                                    await context.push('/card/${c.id}');
                                    ref.invalidate(cardStarsProvider);
                                  },
                                  child: _Glyph(c.display, box.maxHeight),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            _StarStrip(stars: stars[c.id] ?? 0),
                          ],
                        ),
                      ),
                  ],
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

/// A card's glyph in chunky white with a drop shadow.
class _Glyph extends StatelessWidget {
  const _Glyph(this.text, this.height);

  final String text;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: height * 0.55,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        height: 1,
        shadows: const [Shadow(color: Color(0x55000000), offset: Offset(0, 4))],
      ),
    );
  }
}

/// Stars on a small dark pill so they read over the sky.
class _StarStrip extends StatelessWidget {
  const _StarStrip({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: StarMeter(stars: stars, size: 26),
      ),
    );
  }
}
