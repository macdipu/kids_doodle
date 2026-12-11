import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// The daily gift on the home map (FR-RWD-04, ADR-048): a gently bouncing
/// present while today's gift is unopened. A tap wiggles it, bursts it into
/// three stars that spill out, says so, and then it is gone until the next
/// local day. Nothing shows when there is no gift (or it cannot be read).
class DailyGiftButton extends ConsumerStatefulWidget {
  const DailyGiftButton({super.key});

  static const size = 80.0;

  @override
  ConsumerState<DailyGiftButton> createState() => _DailyGiftButtonState();
}

class _DailyGiftButtonState extends ConsumerState<DailyGiftButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _opening = false;

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  Future<void> _onTap() async {
    if (_opening) return;
    final profile = ref.read(activeProfileProvider).value;
    if (profile == null) return;
    setState(() => _opening = true);
    int? stars;
    try {
      stars = await ref.read(progressServiceProvider).openDailyGift(profile.id);
    } on Object catch (e) {
      debugPrint('Opening the daily gift failed: $e'); // never shown to a child
    }
    if (!mounted) return;
    if (stars != null) {
      unawaited(
        ref
            .read(audioServiceProvider)
            .speak('A present for you! $stars shiny stars!'),
      );
      // With reduce motion the present opens at once (FR-PAR-03).
      if (MediaQuery.disableAnimationsOf(context)) {
        _open.value = 1;
      } else {
        await _open.forward();
      }
      if (!mounted) return;
    }
    // Gone until tomorrow; the star count picks up the new stars. The faded
    // last frame stays until the check has reloaded, so nothing flashes.
    ref
      ..invalidate(dailyGiftReadyProvider)
      ..invalidate(totalStarsProvider)
      ..invalidate(spendableStarsProvider);
    try {
      await ref.read(dailyGiftReadyProvider.future);
    } on Object {
      // The provider already falls back to no gift.
    }
    if (!mounted) return;
    setState(() => _opening = false);
    _open.reset();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(dailyGiftReadyProvider).value ?? false;
    if (!ready && !_opening) return const SizedBox.shrink();
    return SizedBox(
      width: DailyGiftButton.size,
      height: DailyGiftButton.size,
      child: AnimatedBuilder(
        animation: _open,
        builder: (context, _) {
          final t = _open.value;
          if (t == 0) {
            return Bobbing(
              amplitude: 5,
              scale: 0.06,
              period: const Duration(milliseconds: 1600),
              child: _box(onPressed: _onTap),
            );
          }
          // 0–0.35 wiggle, 0.3–0.5 the box pops away, 0.3–1 stars spill out.
          final wiggle = t < 0.35 ? math.sin(t / 0.35 * math.pi * 6) * 0.18 : 0;
          final pop = ((t - 0.3) / 0.2).clamp(0.0, 1.0);
          final fly = Curves.easeOutCubic.transform(
            ((t - 0.3) / 0.7).clamp(0.0, 1.0),
          );
          final fade = 1 - ((t - 0.8) / 0.2).clamp(0.0, 1.0);
          return Stack(
            key: const Key('daily_gift_opening'),
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: 1 - pop,
                child: Transform.scale(
                  scale: 1 + pop * 0.4,
                  child: Transform.rotate(
                    angle: wiggle.toDouble(),
                    child: _box(onPressed: () {}),
                  ),
                ),
              ),
              if (t > 0.3)
                for (final (dx, dy) in const [
                  (-56.0, 40.0),
                  (0.0, 64.0),
                  (56.0, 40.0),
                ])
                  Transform.translate(
                    offset: Offset(dx * fly, dy * fly),
                    child: Opacity(
                      opacity: fade,
                      child: Transform.scale(
                        scale: 0.4 + fly * 0.8,
                        child: const Icon(
                          Icons.star_rounded,
                          key: Key('daily_gift_star'),
                          size: 56,
                          color: GameColors.yellow,
                          shadows: [
                            Shadow(
                              color: Color(0xFFE08E00),
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _box({required VoidCallback onPressed}) => GameButton(
    key: const Key('daily_gift'),
    color: GameColors.red,
    width: DailyGiftButton.size,
    height: DailyGiftButton.size,
    semanticLabel: 'gift',
    onPressed: onPressed,
    child: const _Present(),
  );
}

/// A white present with a yellow ribbon and bow, drawn from boxes so it reads
/// as a gift at a glance (the gift icon looks like a card when small).
class _Present extends StatelessWidget {
  const _Present();

  static const Color _ribbon = GameColors.yellow;

  @override
  Widget build(BuildContext context) {
    const edge = Color(0xFFE08E00);
    Widget part(double w, double h, {double radius = 4}) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Container(width: 9, color: _ribbon),
    );
    Widget loop(double angle) => Transform.rotate(
      angle: angle,
      child: Container(
        width: 18,
        height: 12,
        decoration: BoxDecoration(
          color: _ribbon,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: edge, width: 1.5),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [loop(0.5), loop(-0.5)]),
        part(46, 13),
        const SizedBox(height: 2),
        part(40, 24, radius: 3),
        const SizedBox(height: 4),
      ],
    );
  }
}
