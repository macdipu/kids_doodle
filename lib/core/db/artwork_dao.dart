import 'package:drift/drift.dart';
import 'package:smart_kids_doodle/core/db/app_database.dart';
import 'package:smart_kids_doodle/core/db/tables.dart';

part 'artwork_dao.g.dart';

@DriftAccessor(tables: [Artworks])
class ArtworkDao extends DatabaseAccessor<AppDatabase> with _$ArtworkDaoMixin {
  ArtworkDao(super.db);

  /// Inserts or updates one artwork, keeping its original `created_at`.
  Future<void> upsert({
    required String id,
    required String profileId,
    required String kind,
    required String dataJson,
    required Uint8List thumbPng,
    required int at,
    String? pageId,
  }) => transaction(() async {
    final existing = await byId(id);
    await into(artworks).insertOnConflictUpdate(
      ArtworksCompanion(
        id: Value(id),
        profileId: Value(profileId),
        pageId: Value(pageId),
        kind: Value(kind),
        dataJson: Value(dataJson),
        thumbPng: Value(thumbPng),
        createdAt: Value(existing?.createdAt ?? at),
        updatedAt: Value(at),
      ),
    );
  });

  Future<Artwork?> byId(String id) =>
      (select(artworks)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Newest first.
  Future<List<Artwork>> forProfile(String profileId) =>
      (select(artworks)
            ..where((t) => t.profileId.equals(profileId))
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .get();

  Future<void> deleteById(String id) =>
      (delete(artworks)..where((t) => t.id.equals(id))).go();
}
