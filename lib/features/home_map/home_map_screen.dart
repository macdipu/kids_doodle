import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

const _islands = <WorldId, (IconData, Color)>{
  WorldId.abcForest: (Icons.forest_rounded, Color(0xFF43A047)),
  WorldId.beach123: (Icons.beach_access_rounded, Color(0xFFFFB300)),
  WorldId.shapeMountain: (Icons.change_history_rounded, Color(0xFF8E24AA)),
  WorldId.colorLake: (Icons.palette_rounded, Color(0xFF1E88E5)),
  WorldId.artStudio: (Icons.brush_rounded, Color(0xFFE53935)),
};

/// Home map (FR-HOME-01). Only worlds that have content are shown, so a
/// child never meets an empty island. Sticker book, gallery and wardrobe
/// arrive with the rewards work.
class HomeMapScreen extends ConsumerWidget {
  const HomeMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worlds = ref.watch(availableWorldsProvider).value ?? const [];
    return Scaffold(
      backgroundColor: const Color(0xFFE1F5FE),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Wrap(
                spacing: 40,
                runSpacing: 40,
                alignment: WrapAlignment.center,
                children: [
                  for (final w in worlds)
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: InkResponse(
                        key: Key('island_${w.name}'),
                        onTap: () => context.push('/world/${w.name}/items'),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _islands[w]!.$2,
                            borderRadius: BorderRadius.circular(48),
                          ),
                          child: Icon(
                            _islands[w]!.$1,
                            size: 96,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: SizedBox(
                width: 72,
                height: 72,
                child: IconButton.filledTonal(
                  key: const Key('switch_child'),
                  iconSize: 40,
                  onPressed: () {
                    ref.read(activeProfileProvider.notifier).clear();
                    context.go('/profiles');
                  },
                  icon: const Icon(Icons.people_rounded),
                ),
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Row(
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: IconButton.filledTonal(
                      key: const Key('stickers_button'),
                      iconSize: 40,
                      onPressed: () => context.push('/stickers'),
                      icon: const Icon(Icons.collections_bookmark_rounded),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: IconButton.filledTonal(
                      key: const Key('gallery_button'),
                      iconSize: 40,
                      onPressed: () => context.push('/gallery'),
                      icon: const Icon(Icons.photo_library_rounded),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: IconButton.filled(
                      key: const Key('draw_button'),
                      iconSize: 40,
                      onPressed: () => context.push('/draw/new'),
                      icon: const Icon(Icons.brush_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: SizedBox(
                width: 72,
                height: 72,
                child: IconButton.filledTonal(
                  key: const Key('grownups_button'),
                  iconSize: 36,
                  onPressed: () => context.go('/gate?next=%2Fparent'),
                  icon: const Icon(Icons.lock_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
