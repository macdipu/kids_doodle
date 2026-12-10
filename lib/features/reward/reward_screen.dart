import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/widgets/home_button.dart';
import 'package:smart_kids_doodle/core/widgets/next_button.dart';
import 'package:smart_kids_doodle/core/widgets/sticker_badge.dart';
import 'package:smart_kids_doodle/features/reward/reward_providers.dart';

/// Celebrates a finished activity: 1-3 stars (always at least one) and, the
/// first time a card is completed, its sticker (FR-RWD-01/02, FR-TRC-10).
class RewardScreen extends ConsumerStatefulWidget {
  const RewardScreen({super.key});

  @override
  ConsumerState<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends ConsumerState<RewardScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(audioServiceProvider).speak('Great job!'));
  }

  @override
  Widget build(BuildContext context) {
    final completion = ref.watch(lastCompletionProvider);
    if (completion == null) {
      // Nothing to celebrate (e.g. a reload): quietly return to the map.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go('/home');
      });
      return const Scaffold();
    }
    final stars = completion.outcome.stars.clamp(1, 3);
    final card = ref
        .watch(contentRepositoryProvider)
        .value
        ?.card(completion.cardId);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E0),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < 3; i++)
                        _PopIn(
                          delay: i * 250,
                          child: Icon(
                            i < stars
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            key: Key(
                              i < stars ? 'reward_star_on' : 'reward_star_off',
                            ),
                            size: 96,
                            color: const Color(0xFFFFB300),
                          ),
                        ),
                    ],
                  ),
                  if (completion.outcome.newSticker && card != null) ...[
                    const SizedBox(height: 24),
                    _PopIn(
                      delay: 900,
                      child: StickerBadge(
                        key: const Key('reward_sticker'),
                        glyph: card.display,
                        colorIndex: card.order,
                        size: 160,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Positioned(top: 16, left: 16, child: HomeButton()),
            Positioned(
              right: 16,
              bottom: 16,
              child: NextButton(
                onPressed: () => context.go('/card/${completion.cardId}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouncy scale-in after [delay] ms.
class _PopIn extends StatelessWidget {
  const _PopIn({required this.delay, required this.child});

  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + delay),
      curve: Interval(delay / (350 + delay), 1, curve: Curves.elasticOut),
      builder: (context, t, child) =>
          Transform.scale(scale: t.clamp(0, 1.2), child: child),
      child: child,
    );
  }
}
