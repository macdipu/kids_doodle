import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/artwork/artwork_repository.dart';
import 'package:smart_kids_doodle/core/db/artwork_dao.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';

part 'artwork_providers.g.dart';

@Riverpod(keepAlive: true)
ArtworkRepository artworkRepository(Ref ref) =>
    ArtworkRepository(ArtworkDao(ref.watch(appDatabaseProvider)));

/// The active child's saved art, newest first.
@riverpod
Future<List<ArtworkSummary>> gallery(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return const [];
  return await ref.watch(artworkRepositoryProvider).list(profile.id);
}

/// A child's saved art for the Parent Zone (any child, not just the active
/// one). Invalidate after a delete.
@riverpod
Future<List<ArtworkSummary>> childArtwork(Ref ref, String profileId) =>
    ref.watch(artworkRepositoryProvider).list(profileId);
