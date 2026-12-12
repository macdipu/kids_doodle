import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/age_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/grown_ups_icon.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/star_counter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/home_map/next_activity.dart';
import 'package:smart_kids_doodle/features/home_map/widgets/daily_gift_button.dart';
import 'package:smart_kids_doodle/features/home_map/widgets/footprint_trail.dart';
import 'package:smart_kids_doodle/features/item_hub/item_hub_screen.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Tile colour and fallback icon of each world.
const _worlds = <WorldId, (IconData, Color)>{
  WorldId.abcForest: (Icons.forest_rounded, GameColors.green),
  WorldId.beach123: (Icons.beach_access_rounded, GameColors.orange),
  WorldId.shapeMountain: (Icons.change_history_rounded, GameColors.purple),
  WorldId.colorLake: (Icons.palette_rounded, GameColors.blue),
  WorldId.natureGarden: (Icons.pets_rounded, GameColors.teal),
  WorldId.artStudio: (Icons.brush_rounded, GameColors.red),
};

/// Children greeted by Doodle since the app started, so the greeting plays
/// once per child per run rather than on every return to the map.
final _greeted = <String>{};

/// Home (FR-HOME-01): a grid of big candy tiles, one per world that has
/// content, then the activity-first way in, the drawing pad and the
/// wardrobe. Each tile shows what is inside (the first letters, a picture
/// from each group, the activity icons), never a word. The child's avatar
/// (switch child) and star count sit at the top like a game's HUD; sticker
/// book, gallery, Doodle (in whatever the child dressed it) and the
/// grown-ups lock along the bottom.
class HomeMapScreen extends ConsumerWidget {
  const HomeMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing until content has loaded, so the tiles pop in together.
    final worldsAsync = ref.watch(availableWorldsProvider);
    final worlds = worldsAsync.value ?? const <WorldId>[];
    final child = ref.watch(activeProfileProvider).value;
    final stars = ref.watch(spendableStarsProvider).value ?? 0;
    // What Doodle wears, bought in the wardrobe (FR-RWD-03).
    final worn = ref.watch(wornItemsProvider).value ?? const <WardrobeItem>[];
    final voice = ref.read(voiceProvider);
    Future<void> hello() => child == null
        ? voice.line('prompt.hello')
        : voice.line('prompt.hello_child', args: {'name': child.nickname});
    if (child != null && _greeted.add(child.id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(hello()));
    }
    // FR-HOME-02: paw prints lead to the world of the next activity and end
    // in a go button that opens it (ADR-046). For a first-time player they
    // lead to the first tile, where a pointing hand used to be.
    final next = ref.watch(nextActivityProvider).value;
    final nextKey = next == null ? null : Key('island_${next.world.name}');
    final trailLink = LayerLink();

    final tiles = <_TileSpec>[
      if (worldsAsync.hasValue) ...[
        for (final w in worlds)
          _TileSpec(
            key: Key('island_${w.name}'),
            color: _worlds[w]!.$2,
            preview: _WorldPreview(world: w, icon: _worlds[w]!.$1),
            onTap: () => context.push('/world/${w.name}/items'),
          ),
        // Activity-first way in: pick trace, color, play... then a card.
        if (worlds.isNotEmpty)
          _TileSpec(
            key: const Key('island_activities'),
            color: GameColors.yellow,
            preview: const _ActivityPreview(),
            onTap: () => context.push('/activities'),
          ),
        _TileSpec(
          key: const Key('draw_button'),
          color: GameColors.pink,
          preview: const _DrawPreview(),
          onTap: () => context.push('/draw/new'),
        ),
        // Buddy wardrobe: spend stars to dress Doodle (FR-RWD-03, ADR-055).
        _TileSpec(
          key: const Key('wardrobe_button'),
          color: GameColors.orange,
          preview: const _WardrobePreview(),
          onTap: () => context.push('/wardrobe'),
        ),
      ],
    ];

    return Scaffold(
      body: _IdlePrompt(
        // 2–3: Doodle says the hint again after a quiet spell (ADR-029).
        enabled: ref.watch(ageRulesProvider).idlePrompts,
        onIdle: () => unawaited(hello()),
        child: GameScene(
          child: SafeArea(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 100, bottom: 124),
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // Two tiles a row on phones, more on tablets.
                      const gap = 20.0;
                      const side = 20.0;
                      final columns = ((box.maxWidth - side * 2 + gap) / 260)
                          .floor()
                          .clamp(2, 4);
                      final width =
                          (box.maxWidth - side * 2 - gap * (columns - 1)) /
                          columns;
                      // A phone in landscape leaves about 200 dp between
                      // the top and bottom bars: keep a whole tile in view
                      // (smaller tiles, more a row) instead of showing only
                      // the tops of 280 dp tiles (FR-HOME-01).
                      final fitsHeight = (box.maxHeight - 16) / 1.05;
                      final tileWidth = math.min<double>(
                        width.clamp(140.0, 280.0),
                        math.max<double>(fitsHeight, 120),
                      );
                      final grid = Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: side,
                            vertical: 8,
                          ),
                          child: Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            alignment: WrapAlignment.center,
                            children: [
                              for (final (i, t) in tiles.indexed)
                                PopIn(
                                  delay: 100 * i,
                                  child: _TrailTarget(
                                    link: t.key == nextKey ? trailLink : null,
                                    child: GameButton(
                                      key: t.key,
                                      color: t.color,
                                      width: tileWidth,
                                      height: tileWidth * 1.05,
                                      onPressed: t.onTap,
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          tileWidth * 0.1,
                                        ),
                                        child: t.preview,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                      // The trail follows the tile (scroll, pop-in) and is
                      // clipped with the grid, so it never covers the HUD.
                      return ClipRect(
                        child: Stack(
                          children: [
                            Positioned.fill(child: grid),
                            if (next != null)
                              Positioned(
                                left: 0,
                                top: 0,
                                child: FootprintTrail(
                                  link: trailLink,
                                  next: next,
                                  tileSize: Size(tileWidth, tileWidth * 1.05),
                                  onGo: () {
                                    // Letter-first: the step returns to the hub.
                                    ref
                                        .read(activityJourneyProvider.notifier)
                                        .clear();
                                    unawaited(context.push(next.route));
                                  },
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 16,
                  child: GameButton(
                    key: const Key('switch_child'),
                    circle: true,
                    width: 76,
                    height: 80,
                    color: GameColors.white,
                    semanticLabel: 'switch child',
                    onPressed: () {
                      ref.read(activeProfileProvider.notifier).clear();
                      context.go('/profiles');
                    },
                    child: AvatarBadge(
                      avatar: child?.avatar ?? 'fox',
                      size: 60,
                    ),
                  ),
                ),
                // Today's gift, beside the avatar (FR-RWD-04). Next to it
                // rather than centred so a wide star count never meets it.
                const Positioned(top: 12, left: 108, child: DailyGiftButton()),
                Positioned(
                  top: 16,
                  right: 16,
                  child: StarCounter(
                    stars: stars,
                    countKey: const Key('home_stars'),
                  ),
                ),
                // Bottom bar: sticker book and gallery, Doodle in the middle
                // (a tap repeats the hint), the grown-ups lock on the right.
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GameButton(
                        key: const Key('stickers_button'),
                        color: GameColors.purple,
                        width: 80,
                        height: 80,
                        icon: Icons.collections_bookmark_rounded,
                        semanticLabel: 'stickers',
                        onPressed: () => context.push('/stickers'),
                      ),
                      const SizedBox(width: 16),
                      GameButton(
                        key: const Key('gallery_button'),
                        color: GameColors.teal,
                        width: 80,
                        height: 80,
                        icon: Icons.photo_library_rounded,
                        semanticLabel: 'gallery',
                        onPressed: () => context.push('/gallery'),
                      ),
                      Expanded(
                        child: FittedBox(
                          // Narrow phones: Doodle shrinks before the bar overflows.
                          fit: BoxFit.scaleDown,
                          child: Mascot(
                            key: const Key('mascot'),
                            size: 96,
                            wearing: worn,
                            onTap: () => unawaited(hello()),
                          ),
                        ),
                      ),
                      GameButton(
                        key: const Key('grownups_button'),
                        color: GameColors.grey,
                        width: 64,
                        height: 64,
                        icon: grownUpsIcon,
                        semanticLabel: 'grown-ups',
                        onPressed: () => context.go('/gate?next=%2Fparent'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Calls [onIdle] after [after] without a touch, up to [times] times while
/// the screen is open; any touch restarts the wait.
class _IdlePrompt extends StatefulWidget {
  const _IdlePrompt({
    required this.enabled,
    required this.onIdle,
    required this.child,
  });

  static const after = Duration(seconds: 15);
  static const times = 3;

  final bool enabled;
  final VoidCallback onIdle;
  final Widget child;

  @override
  State<_IdlePrompt> createState() => _IdlePromptState();
}

class _IdlePromptState extends State<_IdlePrompt> {
  Timer? _timer;
  int _said = 0;

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(_IdlePrompt old) {
    super.didUpdateWidget(old);
    if (old.enabled != widget.enabled) _arm();
  }

  void _arm() {
    _timer?.cancel();
    if (!widget.enabled || _said >= _IdlePrompt.times) return;
    _timer = Timer(_IdlePrompt.after, () {
      _said++;
      widget.onIdle();
      _arm();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _arm(),
    child: widget.child,
  );
}

/// Marks the tile the footprint trail leads to; other tiles pass through.
class _TrailTarget extends StatelessWidget {
  const _TrailTarget({required this.link, required this.child});

  final LayerLink? link;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (link) {
    final l? => CompositedTransformTarget(link: l, child: child),
    null => child,
  };
}

class _TileSpec {
  const _TileSpec({
    required this.key,
    required this.color,
    required this.preview,
    required this.onTap,
  });

  final Key key;
  final Color color;
  final Widget preview;
  final VoidCallback onTap;
}

/// Up to three cards from a world, so the tile shows what is inside: one
/// card from each group when there are several (a cat, a chick, an apple),
/// otherwise the first cards (A, B, C). Falls back to the world's icon.
class _WorldPreview extends ConsumerWidget {
  const _WorldPreview({required this.world, required this.icon});

  final WorldId world;
  final IconData icon;

  static List<ContentCard> pick(List<ContentCard> cards) {
    final firstOfGroup = <String, ContentCard>{};
    for (final c in cards) {
      firstOfGroup.putIfAbsent(c.group, () => c);
    }
    final picked = firstOfGroup.length >= 3
        ? firstOfGroup.values.toList()
        : cards;
    return picked.take(3).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cards = pick(ref.watch(worldCardsProvider(world)).value ?? const []);
    if (cards.isEmpty) {
      return FittedBox(child: Icon(icon, color: Colors.white));
    }
    final pictures = cards.every((c) => c.showsPicture);
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.maxWidth;
        if (pictures) {
          // A big picture in front, two smaller ones peeking behind it.
          return Stack(
            alignment: Alignment.center,
            children: [
              for (final (i, c) in cards.indexed.toList().reversed)
                Align(
                  alignment: switch (i) {
                    0 => Alignment.bottomCenter,
                    1 => Alignment.topLeft,
                    _ => Alignment.topRight,
                  },
                  child: _Chip(size: i == 0 ? s * 0.62 : s * 0.46, card: c),
                ),
            ],
          );
        }
        // Letters: the first one big, the next two beside it. Wide glyphs
        // (W, M) shrink to fit rather than overflow.
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, c) in cards.indexed)
                Padding(
                  padding: EdgeInsets.only(
                    left: i == 0 ? 0 : s * 0.03,
                    bottom: i == 0 ? 0 : s * 0.06,
                  ),
                  child: CardFace(
                    c,
                    plain: true,
                    size: i == 0 ? s * 0.5 : s * 0.3,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A picture card on a white disc.
class _Chip extends StatelessWidget {
  const _Chip({required this.size, required this.card});

  final double size;
  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Color(0x33000000), offset: Offset(0, 4))],
      ),
      child: CardFace(card, size: size * 0.76),
    );
  }
}

/// The activity-first tile: four of the step icons in a 2 × 2 grid.
class _ActivityPreview extends StatelessWidget {
  const _ActivityPreview();

  static const List<StepType> _steps = [
    StepType.meet,
    StepType.watch,
    StepType.dotTrace,
    StepType.color,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.maxWidth * 0.44;
        return Wrap(
          spacing: box.maxWidth * 0.08,
          runSpacing: box.maxWidth * 0.08,
          alignment: WrapAlignment.center,
          children: [
            for (final step in _steps)
              Container(
                width: s,
                height: s,
                decoration: BoxDecoration(
                  color: stepIcons[step]!.$2,
                  borderRadius: BorderRadius.circular(s * 0.3),
                  border: Border.all(color: Colors.white, width: 3),
                ),
                child: Icon(
                  stepIcons[step]!.$1,
                  size: s * 0.6,
                  color: Colors.white,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// The drawing pad tile: a brush that gently rocks over three paint blobs.
class _DrawPreview extends StatelessWidget {
  const _DrawPreview();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            for (final (i, c) in const [
              GameColors.yellow,
              GameColors.blue,
              GameColors.green,
            ].indexed)
              Align(
                alignment: Alignment(-0.7 + i * 0.7, 0.85),
                child: Container(
                  width: s * 0.24,
                  height: s * 0.24,
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            Align(
              alignment: const Alignment(0, -0.4),
              child: Bobbing(
                amplitude: 4,
                period: const Duration(milliseconds: 1800),
                child: Icon(
                  Icons.brush_rounded,
                  size: s * 0.62,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: GameColors.darken(GameColors.pink),
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The wardrobe tile: a coat hanger over three stars, since things there
/// are bought with stars.
class _WardrobePreview extends StatelessWidget {
  const _WardrobePreview();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final s = box.maxWidth;
        return Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: const Alignment(0, -0.5),
              child: Icon(
                Icons.checkroom_rounded,
                size: s * 0.66,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: GameColors.darken(GameColors.orange),
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.95),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++)
                    Icon(
                      Icons.star_rounded,
                      size: s * 0.24,
                      color: GameColors.yellow,
                      shadows: const [
                        Shadow(color: Color(0xFFE08E00), offset: Offset(0, 2)),
                      ],
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
