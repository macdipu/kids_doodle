import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';

/// The fridge wall (FR-RWD-05): the child's saved art, newest first. Tapping
/// a picture continues it. Icons and pictures only.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final art = ref.watch(galleryProvider).value ?? const [];
    final repo = ref.watch(contentRepositoryProvider).value;
    return Scaffold(
      body: GameScene(
        kind: SceneKind.candy,
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 104, 16, 16),
                child: GridView.extent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  children: [
                    for (final a in art)
                      InkResponse(
                        key: Key('art_${a.id}'),
                        onTap: () {
                          final pageId = a.pageId;
                          if (pageId == null) {
                            // A free drawing: reopen it in the drawing pad.
                            unawaited(context.push<void>('/draw/${a.id}'));
                            return;
                          }
                          final card = repo?.cardForPage(pageId);
                          unawaited(
                            context.push<void>(
                              card == null
                                  ? '/coloring/$pageId'
                                  : '/coloring/$pageId?card=${card.id}',
                            ),
                          );
                        },
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white, width: 6),
                            boxShadow: const [
                              BoxShadow(
                                blurRadius: 6,
                                color: Color(0x33000000),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.memory(
                              a.thumbPng,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.image_rounded,
                                size: 64,
                                color: Color(0xFFBDBDBD),
                              ),
                            ),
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
      ),
    );
  }
}
