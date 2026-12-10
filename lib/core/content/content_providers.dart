import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/content_repository.dart';
import 'package:smart_kids_doodle/core/content/pack_assets.dart';
import 'package:smart_kids_doodle/core/content/pack_manager.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';

part 'content_providers.g.dart';

@Riverpod(keepAlive: true)
PackAssets packAssets(Ref ref) => BundlePackAssets();

@Riverpod(keepAlive: true)
Future<ContentRepository> contentRepository(Ref ref) =>
    ContentRepository.load(ref.watch(packAssetsProvider));

@Riverpod(keepAlive: true)
Future<PackManager> packManager(Ref ref) async {
  final repo = await ref.watch(contentRepositoryProvider.future);
  return PackManager(ref.watch(appDatabaseProvider), repo.packs);
}
