import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';

/// FR-ONB-03: avatars only, no text. Tapping one starts that child's session.
/// The lock button leads to the parent gate (FR-PAR-01).
class ProfileSelectScreen extends ConsumerWidget {
  const ProfileSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider);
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
                            await ref
                                .read(activeProfileProvider.notifier)
                                .select(p);
                            if (context.mounted) {
                              // Placeholder target until the home map exists.
                              context.go('/card/latin_A/trace?mode=dotGuide');
                            }
                          },
                          child: AvatarBadge(avatar: p.avatar, size: 120),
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
