import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/widgets/avatar_badge.dart';

/// Per-child settings (FR-PAR-03). Only settings that change something today
/// are listed. Changes save at once and reach the active child immediately.
class ChildSettingsScreen extends ConsumerWidget {
  const ChildSettingsScreen({required this.profileId, super.key});

  final String profileId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = (ref.watch(profilesProvider).value ?? const [])
        .where((p) => p.id == profileId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(profile?.nickname ?? 'Settings'),
        leading: IconButton(
          key: const Key('settings_back'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/parent'),
        ),
      ),
      body: profile == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Center(child: AvatarBadge(avatar: profile.avatar, size: 72)),
                const SizedBox(height: 16),
                Text('Age', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                SegmentedButton<AgeBand>(
                  key: const Key('setting_age'),
                  segments: const [
                    ButtonSegment(value: AgeBand.toddler, label: Text('2-3')),
                    ButtonSegment(value: AgeBand.preK, label: Text('3-4')),
                    ButtonSegment(value: AgeBand.kinder, label: Text('4-6')),
                  ],
                  selected: {profile.ageBand},
                  onSelectionChanged: (s) async {
                    await ref
                        .read(profileRepositoryProvider)
                        .updateAgeBand(profile.id, s.first);
                    ref
                        .read(activeProfileProvider.notifier)
                        .refresh(profile.copyWith(ageBand: s.first));
                  },
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'Younger ages get more forgiving tracing and easier games.',
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const Key('open_report'),
                  onPressed: () =>
                      context.go('/parent/child/${profile.id}/report'),
                  icon: const Icon(Icons.insights_rounded),
                  label: const Text('Progress report'),
                ),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  key: const Key('open_art'),
                  onPressed: () =>
                      context.go('/parent/child/${profile.id}/art'),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('Pictures'),
                ),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Daily play limit',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  key: const Key('setting_limit'),
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Off')),
                    ButtonSegment(value: 15, label: Text('15 min')),
                    ButtonSegment(value: 30, label: Text('30 min')),
                    ButtonSegment(value: 60, label: Text('60 min')),
                  ],
                  selected: {profile.settings.dailyLimitMin},
                  onSelectionChanged: (s) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(
                        dailyLimitMin: s.first,
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 4, bottom: 8),
                  child: Text(
                    'When time is up, a calm rest screen appears. '
                    'Change the limit here to continue today.',
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_voice'),
                  title: const Text('Voice'),
                  subtitle: const Text('Speak letters, words and praise'),
                  value: profile.settings.voiceOn,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(voiceOn: v),
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_music'),
                  title: const Text('Music'),
                  subtitle: const Text(
                    'Soft background tunes; quieter while the voice speaks',
                  ),
                  value: profile.settings.musicVolume > 0,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(
                        musicVolume: v
                            ? const ProfileSettings().musicVolume
                            : 0,
                      ),
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_sfx'),
                  title: const Text('Sound effects'),
                  subtitle: const Text('Pops, sparkles and a cheer at the end'),
                  value: profile.settings.sfxVolume > 0,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(
                        sfxVolume: v ? const ProfileSettings().sfxVolume : 0,
                      ),
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_unlock_all'),
                  title: const Text('Unlock every step'),
                  subtitle: const Text(
                    'Skip the order: Meet, Watch, Trace, Color, Play',
                  ),
                  value: profile.settings.unlockAll,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(unlockAll: v),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _save(WidgetRef ref, ChildProfile updated) async {
    await ref
        .read(profileRepositoryProvider)
        .updateSettings(updated.id, updated.settings);
    ref.read(activeProfileProvider.notifier).refresh(updated);
  }
}
