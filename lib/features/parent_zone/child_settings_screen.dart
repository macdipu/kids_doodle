import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/content/pack_info.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/tracing/trace_ink.dart';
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
    // Only installed packs can be picked (FR-LOC-01); nothing until loaded.
    final repo = ref.watch(contentRepositoryProvider).value;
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
                if (repo != null) ...[
                  _LanguagePicker(
                    voices: repo.voicePacks,
                    selected: profile.settings.voiceLocale,
                    onSelected: (locale) => _save(
                      ref,
                      profile.copyWith(
                        settings: profile.settings.copyWith(
                          voiceLocale: locale,
                        ),
                      ),
                    ),
                  ),
                  _AlphabetPicker(
                    scripts: repo.scriptPacks,
                    selected: profile.settings.alphabetPacks.toSet(),
                    onChanged: (scripts) => _save(
                      ref,
                      profile.copyWith(
                        settings: profile.settings.copyWith(
                          alphabetPacks: [
                            for (final s in ScriptId.values)
                              if (scripts.contains(s)) s,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                _VolumeTile(
                  key: const Key('setting_music'),
                  title: 'Music',
                  subtitle:
                      'Soft background tunes; quieter while the voice speaks',
                  value: profile.settings.musicVolume,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(musicVolume: v),
                    ),
                  ),
                ),
                _VolumeTile(
                  key: const Key('setting_sfx'),
                  title: 'Sound effects',
                  subtitle: 'Pops, sparkles and a cheer at the end',
                  value: profile.settings.sfxVolume,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(sfxVolume: v),
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_left_handed'),
                  title: const Text('Left-handed'),
                  subtitle: const Text(
                    'Tool buttons move to the other side when tracing, '
                    'coloring and drawing',
                  ),
                  value: profile.settings.leftHanded,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(leftHanded: v),
                    ),
                  ),
                ),
                SwitchListTile(
                  key: const Key('setting_reduce_motion'),
                  title: const Text('Reduce motion'),
                  subtitle: const Text(
                    'Stills bobbing, pulsing and confetti; fills and '
                    'rewards appear at once',
                  ),
                  value: profile.settings.reduceMotion,
                  onChanged: (v) => _save(
                    ref,
                    profile.copyWith(
                      settings: profile.settings.copyWith(reduceMotion: v),
                    ),
                  ),
                ),
                const ListTile(
                  title: Text('Trace ink'),
                  subtitle: Text(
                    'The child can also change it on the trace screen',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    key: const Key('setting_trace_ink'),
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final ink in traceInks)
                        ChoiceChip(
                          key: Key('setting_ink_${ink.name}'),
                          label: Text(_inkNames[ink] ?? ink.name),
                          selected:
                              traceInkOf(profile.settings.traceBrush) == ink,
                          onSelected: (_) => _save(
                            ref,
                            profile.copyWith(
                              settings: profile.settings.copyWith(
                                traceBrush: ink,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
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

const Map<BrushType, String> _inkNames = {
  BrushType.crayon: 'Crayon',
  BrushType.marker: 'Marker',
  BrushType.rainbow: 'Rainbow',
  BrushType.glitter: 'Glitter',
  BrushType.neon: 'Neon',
};

/// The voice language (FR-LOC-01): one chip per installed voice pack. A
/// locale with no pack (from a backup) shows as the code, still selected.
class _LanguagePicker extends StatelessWidget {
  const _LanguagePicker({
    required this.voices,
    required this.selected,
    required this.onSelected,
  });

  final List<PackInfo> voices;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final installed = {for (final v in voices) v.locale!: v.name ?? v.locale!};
    final options = {
      ...installed,
      if (!installed.containsKey(selected)) selected: selected,
    };
    return _ChipSection(
      title: 'Voice language',
      subtitle:
          'The language Doodle speaks: names, prompts and praise. '
          'Missing words are said in English.',
      child: Wrap(
        key: const Key('setting_voice_language'),
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final MapEntry(key: locale, value: name) in options.entries)
            ChoiceChip(
              key: Key('setting_locale_$locale'),
              label: Text(name),
              selected: locale == selected,
              onSelected: installed.containsKey(locale)
                  ? (_) => onSelected(locale)
                  : null,
            ),
        ],
      ),
    );
  }
}

/// The alphabets whose letters the child sees (FR-LOC-01): one chip per
/// installed script pack. At least one stays picked.
class _AlphabetPicker extends StatelessWidget {
  const _AlphabetPicker({
    required this.scripts,
    required this.selected,
    required this.onChanged,
  });

  final List<PackInfo> scripts;
  final Set<ScriptId> selected;
  final ValueChanged<Set<ScriptId>> onChanged;

  @override
  Widget build(BuildContext context) => _ChipSection(
    title: 'Alphabets',
    subtitle: 'Which letters appear on the map and in the activities',
    child: Wrap(
      key: const Key('setting_alphabets'),
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final p in scripts)
          FilterChip(
            key: Key('setting_script_${p.script!.name}'),
            label: Text(p.name ?? p.script!.name),
            selected: selected.contains(p.script),
            onSelected: (on) {
              final next = {...selected};
              on ? next.add(p.script!) : next.remove(p.script);
              // Never leave a child without letters.
              if (next.any((s) => scripts.any((p) => p.script == s))) {
                onChanged(next);
              }
            },
          ),
      ],
    ),
  );
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ListTile(title: Text(title), subtitle: Text(subtitle)),
      Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: child),
    ],
  );
}

/// A volume from off to full in fifths. Saves only when the step changes,
/// so a drag writes a handful of rows, not one per frame.
class _VolumeTile extends StatelessWidget {
  const _VolumeTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;
  final String subtitle;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = value.clamp(0.0, 1.0);
    final label = shown == 0 ? 'Off' : '${(shown * 100).round()} %';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(label),
            ],
          ),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          Slider(
            value: shown,
            divisions: 5,
            label: label,
            semanticFormatterCallback: (_) => '$title $label',
            onChanged: (v) {
              if (v != shown) onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}
