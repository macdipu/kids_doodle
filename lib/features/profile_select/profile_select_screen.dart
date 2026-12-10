import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/audio/audio_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';

/// FR-ONB-03: avatars only, no text. Tapping one starts that child's session.
/// The lock button leads to the parent gate (FR-PAR-01).
class ProfileSelectScreen extends ConsumerWidget {
  const ProfileSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
    // The child who played last is picked out so they are one tap away
    // (FR-ONB-05).
    final lastUsed = ref.watch(lastUsedProfileIdProvider).value;
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: profiles.when(
                // Never show an error to a child: fall back to an empty screen.
                error: (_, _) => const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                data: (list) => Wrap(
                  spacing: 32,
                  runSpacing: 32,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final p in list)
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: InkResponse(
                          key: Key('profile_${p.id}'),
                          onTap: () async {
                            // The avatar says the nickname aloud (FR-ONB-03).
                            unawaited(
                              ref.read(audioServiceProvider).speak(p.nickname),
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
                            child: AvatarBadge(avatar: p.avatar, size: 120),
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

/// A ring and a slightly larger badge for the child who played last.
class _Highlight extends StatelessWidget {
  const _Highlight({required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!on) return child;
    return DecoratedBox(
      key: const Key('last_used_ring'),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFFB300), width: 8),
      ),
      child: child,
    );
  }
}
