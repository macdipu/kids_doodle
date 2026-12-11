import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/backup/backup_providers.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/parent_gate/parent_gate_providers.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';
import 'package:smart_kids_doodle/features/parent_zone/widgets/add_profile_dialog.dart';

/// Parent Zone (text is allowed here). Only the Profiles section for now.
class ParentZoneScreen extends ConsumerWidget {
  const ParentZoneScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profiles = ref.watch(profilesProvider).value ?? const [];
    final full = profiles.length >= ProfileRepository.maxProfiles;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grown-ups'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Only the web build reminds, so other builds never read it.
          if (kIsWeb &&
              needsBackupReminder(
                ref.watch(lastBackupAtProvider).value,
                DateTime.now(),
              ))
            Card(
              key: const Key('backup_reminder'),
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: ListTile(
                leading: const Icon(Icons.warning_amber_rounded),
                title: const Text("Back up your child's progress"),
                subtitle: const Text(
                  'Browsers can clear saved data. Save a backup file now.',
                ),
                onTap: () => context.go('/parent/backup'),
              ),
            ),
          Text('Children', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final p in profiles)
            ListTile(
              key: Key('child_${p.id}'),
              leading: AvatarBadge(avatar: p.avatar, size: 48),
              title: Text(p.nickname),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    key: Key('settings_${p.id}'),
                    tooltip: 'Settings',
                    icon: const Icon(Icons.tune_rounded),
                    onPressed: () => context.go('/parent/child/${p.id}'),
                  ),
                  IconButton(
                    key: Key('delete_${p.id}'),
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _confirmDelete(context, ref, p),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const Key('add_child'),
            onPressed: full ? null : () => _add(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: Text(full ? 'Up to 4 children' : 'Add a child'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('open_backup'),
            onPressed: () => context.go('/parent/backup'),
            icon: const Icon(Icons.backup_rounded),
            label: const Text('Backup'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('open_print'),
            onPressed: () => context.go('/parent/print'),
            icon: const Icon(Icons.print_rounded),
            label: const Text('Print tracing sheets'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('open_privacy'),
            onPressed: () => context.go('/parent/privacy'),
            icon: const Icon(Icons.privacy_tip_outlined),
            label: const Text('Privacy policy'),
          ),
          const SizedBox(height: 32),
          OutlinedButton(
            key: const Key('parent_done'),
            onPressed: () {
              ref.read(parentGateServiceProvider).revoke();
              context.go(profiles.isEmpty ? '/' : '/profiles');
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<NewProfile>(
      context: context,
      builder: (_) => const AddProfileDialog(),
    );
    if (result == null) return;
    try {
      await ref
          .read(profileRepositoryProvider)
          .create(
            nickname: result.nickname,
            avatar: result.avatar,
            ageBand: result.ageBand,
          );
    } on ProfileLimitReached {
      // The button is disabled at 4; a race is ignored.
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    ChildProfile p,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete ${p.nickname}?'),
        content: const Text(
          'This removes their progress, stars and drawings. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm_delete'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok ?? false) {
      await ref.read(profileRepositoryProvider).delete(p.id);
      final active = ref.read(activeProfileProvider).value;
      if (active?.id == p.id) ref.read(activeProfileProvider.notifier).clear();
    }
  }
}
