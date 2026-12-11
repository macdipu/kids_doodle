import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

/// Whether the active child is left-handed (FR-PAR-03, NFR-12). Watched, so
/// a change in Parent Zone moves the tool rails without a restart.
bool watchLeftHanded(WidgetRef ref) => ref.watch(
  activeProfileProvider.select((p) => p.value?.settings.leftHanded ?? false),
);
