import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/mascot.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/core/widgets/star_counter.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

const _islands = <WorldId, (IconData, Color)>{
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

/// Home map (FR-HOME-01): floating islands in a painted sky. Only worlds
/// that have content are shown, so a child never meets an empty island.
/// The child's avatar (switch child) and star count sit at the top like a
/// game's HUD; sticker book, gallery and drawing pad along the bottom.
class HomeMapScreen extends ConsumerWidget {
  const HomeMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final worlds = ref.watch(availableWorldsProvider).value ?? const [];
    final child = ref.watch(activeProfileProvider).value;
    final stars = ref.watch(totalStarsProvider).value ?? 0;
    final audio = ref.read(audioServiceProvider);
    final hello = child == null
        ? 'Pick an island to play!'
        : 'Hi ${child.nickname}! Pick an island to play!';
    if (child != null && _greeted.add(child.id)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(audio.speak(hello)),
      );
    }
    // A first-time player sees a hand on the island.
    final firstTime = ref.watch(totalStarsProvider).value == 0;
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 88, bottom: 104),
                child: Center(
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 32,
                      runSpacing: 24,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final (i, w) in worlds.indexed)
                          PopIn(
                            delay: 150 * i,
                            child: Bobbing(
                              phase: i * 0.37,
                              amplitude: 8,
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  _Island(
                                    key: Key('island_${w.name}'),
                                    icon: _islands[w]!.$1,
                                    color: _islands[w]!.$2,
                                    onTap: () =>
                                        context.push('/world/${w.name}/items'),
                                  ),
                                  if (firstTime && i == 0)
                                    const Positioned(
                                      right: 40,
                                      top: 90,
                                      child: PointingHand(size: 72),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        // Activity-first way in: pick trace, color, play...
                        // then a letter.
                        if (worlds.isNotEmpty)
                          PopIn(
                            delay: 150 * worlds.length,
                            child: Bobbing(
                              phase: worlds.length * 0.37,
                              amplitude: 8,
                              child: _Island(
                                key: const Key('island_activities'),
                                icon: Icons.apps_rounded,
                                color: GameColors.yellow,
                                onTap: () => context.push('/activities'),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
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
                  child: AvatarBadge(avatar: child?.avatar ?? 'fox', size: 60),
                ),
              ),
              Positioned(
                top: 16,
                right: 16,
                child: StarCounter(
                  stars: stars,
                  countKey: const Key('home_stars'),
                ),
              ),
              Positioned(
                left: 16,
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
                    const SizedBox(width: 16),
                    Bobbing(
                      amplitude: 0,
                      scale: 0.05,
                      period: const Duration(milliseconds: 1800),
                      child: GameButton(
                        key: const Key('draw_button'),
                        color: GameColors.pink,
                        width: 96,
                        height: 96,
                        icon: Icons.brush_rounded,
                        semanticLabel: 'draw',
                        onPressed: () => context.push('/draw/new'),
                      ),
                    ),
                  ],
                ),
              ),
              // Doodle stands above the lock; a tap repeats the hint.
              Positioned(
                right: 8,
                bottom: 96,
                child: Mascot(
                  key: const Key('mascot'),
                  size: 120,
                  onTap: () => unawaited(audio.speak(hello)),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: GameButton(
                  key: const Key('grownups_button'),
                  color: GameColors.grey,
                  width: 64,
                  height: 64,
                  icon: Icons.lock_rounded,
                  semanticLabel: 'grown-ups',
                  onPressed: () => context.go('/gate?next=%2Fparent'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A floating island: rock underneath, grass on top and the world's badge
/// standing on it. Squashes a little while pressed.
class _Island extends StatefulWidget {
  const _Island({
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  State<_Island> createState() => _IslandState();
}

class _IslandState extends State<_Island> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.92 : 1,
          duration: const Duration(milliseconds: 90),
          child: SizedBox(
            width: 240,
            height: 230,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _IslandPainter()),
                ),
                Positioned(
                  top: 0,
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color,
                      border: Border.all(color: Colors.white, width: 6),
                      boxShadow: [
                        BoxShadow(
                          color: GameColors.darken(widget.color),
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Icon(
                      widget.icon,
                      size: 80,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: GameColors.darken(widget.color),
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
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

class _IslandPainter extends CustomPainter {
  const _IslandPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * 0.58; // grass line
    // Rock: a rounded wedge hanging below the grass.
    final rock = Path()
      ..moveTo(w * 0.06, top)
      ..quadraticBezierTo(w * 0.18, h * 0.86, w * 0.42, h * 0.96)
      ..quadraticBezierTo(w * 0.5, h * 1.0, w * 0.58, h * 0.96)
      ..quadraticBezierTo(w * 0.82, h * 0.86, w * 0.94, top)
      ..close();
    canvas
      ..drawPath(rock, Paint()..color = const Color(0xFF8D6E63))
      ..save()
      ..clipPath(rock)
      ..drawRect(
        Rect.fromLTWH(w * 0.5, top, w * 0.5, h),
        Paint()..color = const Color(0xFF6D4C41),
      )
      ..restore();
    // Grass cap with a darker lip.
    final cap = Rect.fromCenter(
      center: Offset(w / 2, top),
      width: w * 0.98,
      height: h * 0.2,
    );
    canvas
      ..drawOval(
        cap.shift(Offset(0, h * 0.03)),
        Paint()..color = const Color(0xFF43A047),
      )
      ..drawOval(cap, Paint()..color = const Color(0xFF7CDA3A));
    // Two little trees and a few pebbles.
    _tree(canvas, Offset(w * 0.14, top - h * 0.01), h * 0.11);
    _tree(canvas, Offset(w * 0.86, top + h * 0.01), h * 0.09);
    final pebble = Paint()..color = const Color(0xFFBCAAA4);
    for (var i = 0; i < 4; i++) {
      final a = i * 1.7;
      canvas.drawCircle(
        Offset(w * (0.32 + 0.12 * i), h * (0.78 + 0.04 * math.sin(a))),
        h * 0.015,
        pebble,
      );
    }
  }

  void _tree(Canvas canvas, Offset base, double r) {
    canvas
      ..drawRect(
        Rect.fromCenter(
          center: base.translate(0, -r * 0.4),
          width: r * 0.3,
          height: r * 0.8,
        ),
        Paint()..color = const Color(0xFF795548),
      )
      ..drawCircle(
        base.translate(0, -r * 1.1),
        r * 0.75,
        Paint()..color = const Color(0xFF2E7D32),
      )
      ..drawCircle(
        base.translate(-r * 0.2, -r * 1.3),
        r * 0.35,
        Paint()..color = const Color(0x334CAF50),
      );
  }

  @override
  bool shouldRepaint(_IslandPainter oldDelegate) => false;
}
