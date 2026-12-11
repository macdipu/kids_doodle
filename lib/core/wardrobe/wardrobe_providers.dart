import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:smart_kids_doodle/core/content/content_providers.dart';
import 'package:smart_kids_doodle/core/db/db_providers.dart';
import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/progress/progress_providers.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_service.dart';

part 'wardrobe_providers.g.dart';

@Riverpod(keepAlive: true)
WardrobeService wardrobeService(Ref ref) =>
    WardrobeService(ProgressDao(ref.watch(appDatabaseProvider)));

/// Every wardrobe item, in file order. Empty if the file cannot be read:
/// the wardrobe is then just empty, never an error.
@Riverpod(keepAlive: true)
Future<List<WardrobeItem>> wardrobeCatalog(Ref ref) async {
  try {
    return await loadWardrobe(ref.watch(packAssetsProvider));
  } on Object catch (e) {
    debugPrint('Wardrobe not loaded: $e');
    return const [];
  }
}

/// The active child's stars, owned items and outfit.
@riverpod
Future<WardrobeState> wardrobeState(Ref ref) async {
  final profile = ref.watch(activeProfileProvider).value;
  if (profile == null) return const WardrobeState();
  try {
    return await ref.watch(wardrobeServiceProvider).state(profile.id);
  } on Object catch (e) {
    debugPrint('Wardrobe state not read: $e');
    return const WardrobeState();
  }
}

/// What Doodle wears for the active child, head first.
@riverpod
Future<List<WardrobeItem>> wornItems(Ref ref) async {
  final items = await ref.watch(wardrobeCatalogProvider.future);
  final state = await ref.watch(wardrobeStateProvider.future);
  return [
    for (final i in items)
      if (state.isWorn(i)) i,
  ]..sort((a, b) => a.slot.index.compareTo(b.slot.index));
}
