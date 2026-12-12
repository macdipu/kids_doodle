import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';
import 'package:smart_kids_doodle/core/widgets/bobbing.dart';
import 'package:smart_kids_doodle/core/widgets/game_button.dart';
import 'package:smart_kids_doodle/core/widgets/game_colors.dart';
import 'package:smart_kids_doodle/core/widgets/game_scene.dart';
import 'package:smart_kids_doodle/core/widgets/grown_ups_icon.dart';
import 'package:smart_kids_doodle/core/widgets/pop_in.dart';
import 'package:smart_kids_doodle/features/profile_select/start_play.dart';

/// FR-ONB-03: avatars only, no text. Tapping one starts that child's session.
/// The lock button leads to the parent gate (FR-PAR-01). With no profile at
/// all (a parent deleted them), a play button starts with a default child.
class ProfileSelectScreen extends ConsumerWidget {
  const ProfileSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    // The child who played last is picked out so they are one tap away
    // (FR-ONB-05).
    final lastUsed = ref.watch(lastUsedProfileIdProvider).value;
    return Scaffold(
      body: GameScene(
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: profiles.when(
                  // Never show an error to a child: fall back to an empty
                  // screen.
                  error: (_, _) => const SizedBox.shrink(),
                  loading: () => const SizedBox.shrink(),
                  data: (list) => list.isEmpty
                      ? GameButton(
                          key: const Key('profiles_play'),
                          circle: true,
                          width: 160,
                          height: 160,
                          color: GameColors.green,
                          icon: Icons.play_arrow_rounded,
                          iconSize: 104,
                          onPressed: () async {
                            final route = await startPlay(ref);
                            if (context.mounted) context.go(route);
                          },
                        )
                      : Wrap(
                          spacing: 40,
                          runSpacing: 40,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final (i, p) in list.indexed)
                              PopIn(
                                delay: 120 * i,
                                child: Bobbing(
                                  phase: i / 4,
                                  child: GameButton(
                                    key: Key('profile_${p.id}'),
                                    circle: true,
                                    width: 156,
                                    height: 164,
                                    color: GameColors.white,
                                    onPressed: () async {
                                      // The avatar says the nickname aloud
                                      // (FR-ONB-03).
                                      unawaited(
                                        ref
                                            .read(voiceProvider)
                                            .text(p.nickname),
                                      );
                                      await ref
                                          .read(activeProfileProvider.notifier)
                                          .select(p);
                                      if (context.mounted) {
                                        context.go('/home');
                                      }
                                    },
                                    child: _Highlight(
                                      on: p.id == lastUsed,
                                      child: AvatarBadge(
                                        avatar: p.avatar,
                                        size: p.id == lastUsed ? 118 : 124,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: GameButton(
                  key: const Key('grownups_button'),
                  color: GameColors.grey,
                  icon: grownUpsIcon,
                  iconSize: 34,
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

/// A thick gold ring around the avatar of the child who played last.
class _Highlight extends StatelessWidget {
  const _Highlight({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    return DecoratedBox(
      key: const Key('last_used_ring'),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: GameColors.gold,
      ),
      child: Padding(padding: const EdgeInsets.all(7), child: child),
    );
  }
}
