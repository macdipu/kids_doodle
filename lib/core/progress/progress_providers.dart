import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/db/profile_dao.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/domain/profile_models.dart';
import 'package:smart_kids_doodle/core/progress/profile_repository.dart';
import 'package:smart_kids_doodle/core/progress/progress_report.dart';
import 'package:smart_kids_doodle/core/progress/progress_service.dart';

part 'progress_providers.g.dart';

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    ProfileRepository(ProfileDao(ref.watch(appDatabaseProvider)));

@Riverpod(keepAlive: true)
ProgressService progressService(Ref ref) =>
    ProgressService(ProgressDao(ref.watch(appDatabaseProvider)));

@Riverpod(keepAlive: true)
Stream<List<ChildProfile>> profiles(Ref ref) =>
    ref.watch(profileRepositoryProvider).watchAll();

/// Id of the child who played last, or null (nobody yet, or unreadable).
@riverpod
Future<String?> lastUsedProfileId(Ref ref) async {
  try {
    return (await ref.watch(profileRepositoryProvider).lastUsed())?.id;
  } on Object {
    return null; // a child never sees an error
  }
}

/// The parent's progress report for one child; reloads when reopened.
@riverpod
Future<ProgressReport> progressReport(Ref ref, String profileId) =>
    ref.watch(progressServiceProvider).report(profileId);

/// The child currently playing; null until one is picked on profile select.
@Riverpod(keepAlive: true)
class ActiveProfile extends _$ActiveProfile {
  @override
  Future<ChildProfile?> build() => Future.value();

  Future<void> select(ChildProfile profile) async {
    await ref.read(profileRepositoryProvider).markUsed(profile.id);
    state = AsyncData(profile);
  }

  void clear() => state = const AsyncData(null);

  /// Replaces the active child's copy after a parent changed their settings,
  /// so the change applies without a restart (FR-PAR-03).
  void refresh(ChildProfile profile) {
    if (state.value?.id == profile.id) state = AsyncData(profile);
  }
}
