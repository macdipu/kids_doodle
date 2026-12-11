import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/content_models.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/card_face.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/pointing_hand.dart';
import 'package:smart_kids_doodle/core/widgets/star_meter.dart';
import 'package:smart_kids_doodle/features/activity_picker/activity_journey.dart';
import 'package:smart_kids_doodle/features/item_picker/item_providers.dart';

/// Vertical distance between two stops on the path.
const _step = 168.0;

/// Space above the first stop (room for the home button) and below the
/// last.
const _top = 120.0;
const _bottom = 96.0;

/// A world's cards as a level map (FR-HOME-03): round stops along a winding
/// road, each with 0-3 stars. The child's avatar stands on the next card to
/// play, with a hand pointing at it, and the map opens scrolled to it.
class ItemPickerScreen extends ConsumerStatefulWidget {
  const ItemPickerScreen({required this.world, super.key});

  final WorldId world;

  @override
  ConsumerState<ItemPickerScreen> createState() => _ItemPickerScreenState();
}

class _ItemPickerScreenState extends ConsumerState<ItemPickerScreen> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  /// The next card to play: the first without stars, else the first not yet
  /// at three, else the first.
  static int _nextIndex(List<ContentCard> cards, Map<String, int> stars) {
    final fresh = cards.indexWhere((c) => (stars[c.id] ?? 0) == 0);
    if (fresh >= 0) return fresh;
    final open = cards.indexWhere((c) => (stars[c.id] ?? 0) < 3);
    return open >= 0 ? open : 0;
  }

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(worldCardsProvider(widget.world)).value ?? const [];
    final starsAsync = ref.watch(cardStarsProvider);
    final stars = starsAsync.value ?? const {};
    final avatar = ref.watch(activeProfileProvider).value?.avatar ?? 'fox';
    final next = _nextIndex(cards, stars);

    return Scaffold(
      body: GameScene(
        sun: false,
        child: SafeArea(
          child: Stack(
            children: [
              if (cards.isNotEmpty && starsAsync.hasValue)
                LayoutBuilder(
                  builder: (context, box) {
                    final width = box.maxWidth;
                    final amplitude = math.min(width * 0.28, 260);
                    Offset stop(int i) => Offset(
                      width / 2 + math.sin(i * 1.1) * amplitude,
                      _top + i * _step,
                    );
                    final height = _top + (cards.length - 1) * _step + _bottom;
                    // Open with the next card in view (once per visit).
                    _scroll ??= ScrollController(
                      initialScrollOffset: math.max(
                        0,
                        stop(next).dy - box.maxHeight / 2,
                      ),
                    );
                    return SingleChildScrollView(
                      controller: _scroll,
                      child: SizedBox(
                        width: width,
                        height: height + 60,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _RoadPainter([
                                  for (var i = 0; i < cards.length; i++)
                                    stop(i),
                                ]),
                              ),
                            ),
                            for (var i = 0; i < cards.length; i++)
                              _Stop(
                                center: stop(i),
                                card: cards[i],
                                color: GameColors
                                    .cycle[i % GameColors.cycle.length],
                                stars: stars[cards[i].id] ?? 0,
                                isNext: i == next,
                                avatar: avatar,
                                onTap: () async {
                                  // Letter-first: steps return to the hub.
                                  ref
                                      .read(activityJourneyProvider.notifier)
                                      .clear();
                                  await context.push('/card/${cards[i].id}');
                                  ref.invalidate(cardStarsProvider);
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const Positioned(top: 16, left: 16, child: HomeButton()),
            ],
          ),
        ),
      ),
    );
  }
}

/// One stop on the road: a round candy button with the glyph, stars below.
/// The next stop is bigger, has the child's avatar standing on it and a
/// pointing hand.
class _Stop extends StatelessWidget {
  const _Stop({
    required this.center,
    required this.card,
    required this.color,
    required this.stars,
    required this.isNext,
    required this.avatar,
    required this.onTap,
  });

  final Offset center;
  final ContentCard card;
  final Color color;
  final int stars;
  final bool isNext;
  final String avatar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final d = isNext ? 128.0 : 108.0;
    final done = stars > 0;
    final button = GameButton(
      key: Key('card_${card.id}'),
      circle: true,
      width: d,
      height: d + 8,
      color: card.showsPicture ? GameColors.white : color,
      onPressed: onTap,
      child: card.showsPicture
          ? CardFace(card, size: d * 0.75)
          : Text(
              card.display,
              style: TextStyle(
                fontSize: d * 0.5,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                height: 1,
                shadows: [
                  Shadow(
                    color: GameColors.darken(color),
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
    );
    return Positioned(
      left: center.dx - 90,
      top: center.dy - d / 2 - 4,
      width: 180,
      child: Column(
        children: [
          SizedBox(
            width: d + 52,
            height: d + 8,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (isNext)
                  // A soft glow so the next stop stands out.
                  Container(
                    width: d + 28,
                    height: d + 28,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0x66FFFFFF),
                    ),
                  ),
                if (isNext)
                  Bobbing(
                    amplitude: 0,
                    scale: 0.06,
                    period: const Duration(milliseconds: 1300),
                    child: button,
                  )
                else
                  button,
                if (isNext) ...[
                  Positioned(
                    top: -50,
                    child: Bobbing(
                      amplitude: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x44000000),
                              offset: Offset(0, 3),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: AvatarBadge(avatar: avatar, size: 52),
                      ),
                    ),
                  ),
                  const Positioned(
                    right: -6,
                    bottom: -18,
                    child: PointingHand(),
                  ),
                ],
                if (done && !isNext)
                  // A finished stop gets a tick badge.
                  Positioned(
                    right: 14,
                    top: 0,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: GameColors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0x40000000),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              child: StarMeter(stars: stars, size: 26),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sandy road with a dashed white centre line through every stop.
class _RoadPainter extends CustomPainter {
  _RoadPainter(this.stops);

  final List<Offset> stops;

  @override
  void paint(Canvas canvas, Size size) {
    if (stops.length < 2) return;
    final path = Path()..moveTo(stops.first.dx, stops.first.dy);
    for (var i = 1; i < stops.length; i++) {
      final a = stops[i - 1];
      final b = stops[i];
      final midY = (a.dy + b.dy) / 2;
      path.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = const Color(0xFFD7A86E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 46
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = const Color(0xFFF3D19C)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 36
          ..strokeCap = StrokeCap.round,
      );
    final dash = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 34) {
        canvas.drawPath(m.extractPath(d, math.min(d + 16, m.length)), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.stops != stops;
}
