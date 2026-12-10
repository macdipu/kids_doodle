import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Grid of a world's cards with 0-3 stars each (FR-HOME-03).
class ItemPickerScreen extends ConsumerWidget {
  const ItemPickerScreen({required this.world, super.key});

  final WorldId world;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = ref.watch(worldCardsProvider(world)).value ?? const [];
    final stars = ref.watch(cardStarsProvider).value ?? const {};
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 104, 16, 16),
              child: GridView.extent(
                maxCrossAxisExtent: 128,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  for (final c in cards)
                    InkResponse(
                      key: Key('card_${c.id}'),
                      onTap: () async {
                        await context.push('/card/${c.id}');
                        ref.invalidate(cardStarsProvider);
                      },
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              c.display,
                              style: const TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            StarMeter(stars: stars[c.id] ?? 0, size: 24),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Positioned(top: 16, left: 16, child: HomeButton()),
          ],
        ),
      ),
    );
  }
}
