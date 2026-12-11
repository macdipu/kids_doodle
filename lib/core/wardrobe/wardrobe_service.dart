import 'dart:convert';

import 'package:smart_kids_doodle/core/db/progress_dao.dart';
import 'package:smart_kids_doodle/core/wardrobe/wardrobe_item.dart';

/// What one child has in the wardrobe.
class WardrobeState {
  const WardrobeState({
    this.stars = 0,
    this.owned = const {},
    this.worn = const {},
  });

  /// Spendable stars.
  final int stars;

  /// Ids of the items the child bought.
  final Set<String> owned;

  /// Item id worn in each slot.
  final Map<WardrobeSlot, String> worn;

  bool isWorn(WardrobeItem item) => worn[item.slot] == item.id;
}

enum BuyResult {
  /// Stars taken, item owned and now worn.
  bought,

  /// Already owned; nothing changed (wearing is free: use `toggle`).
  alreadyOwned,

  /// Not enough spendable stars; nothing changed.
  notEnoughStars,
}

/// Buddy wardrobe (FR-RWD-03, ADR-052): spends stars on items and dresses
/// Doodle. Owned items are `owned_items` rows with kind `wardrobe`; what is
/// worn is `rewards.equipped_json` (`{"head": "wardrobe_crown"}`). No other
/// code writes either.
class WardrobeService {
  WardrobeService(this._dao, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ProgressDao _dao;
  final DateTime Function() _clock;

  static const kind = 'wardrobe';

  Future<WardrobeState> state(String profileId) async {
    final reward = await _dao.rewardsFor(profileId);
    return WardrobeState(
      stars: reward?.spendableStars ?? 0,
      owned: {
        for (final i in await _dao.ownedItemsOfKind(profileId, kind)) i.itemId,
      },
      worn: decodeWorn(reward?.equippedJson),
    );
  }

  /// Buys [item] and puts it on, in one transaction: the stars, the owned
  /// row and the outfit change together or not at all.
  Future<BuyResult> buy(String profileId, WardrobeItem item) {
    return _dao.attachedDatabase.transaction(() async {
      final owned = await _dao.ownedItemsOfKind(profileId, kind);
      if (owned.any((i) => i.itemId == item.id)) return BuyResult.alreadyOwned;
      if (!await _dao.spendStars(profileId, item.price)) {
        return BuyResult.notEnoughStars;
      }
      await _dao.grantItem(
        profileId: profileId,
        itemId: item.id,
        kind: kind,
        at: _clock().toUtc().millisecondsSinceEpoch,
      );
      await _wear(profileId, item, on: true);
      return BuyResult.bought;
    });
  }

  /// Puts an owned [item] on (replacing whatever is in its slot) or takes it
  /// off. Free. Returns whether it is worn now; an item the child does not
  /// own is never worn and nothing changes.
  Future<bool> toggle(String profileId, WardrobeItem item) {
    return _dao.attachedDatabase.transaction(() async {
      final owned = await _dao.ownedItemsOfKind(profileId, kind);
      if (!owned.any((i) => i.itemId == item.id)) return false;
      final worn = decodeWorn((await _dao.rewardsFor(profileId))?.equippedJson);
      final on = worn[item.slot] != item.id;
      await _wear(profileId, item, on: on);
      return on;
    });
  }

  Future<void> _wear(
    String profileId,
    WardrobeItem item, {
    required bool on,
  }) async {
    final worn = decodeWorn((await _dao.rewardsFor(profileId))?.equippedJson);
    if (on) {
      worn[item.slot] = item.id;
    } else {
      worn.remove(item.slot);
    }
    await _dao.setEquippedJson(profileId, encodeWorn(worn));
  }

  /// Reads `equipped_json`; anything unreadable or unknown is dropped, so a
  /// damaged value just leaves Doodle undressed.
  static Map<WardrobeSlot, String> decodeWorn(String? json) {
    if (json == null) return {};
    try {
      final map = jsonDecode(json);
      if (map is! Map) return {};
      final slots = WardrobeSlot.values.asNameMap();
      return {
        for (final e in map.entries)
          if (slots[e.key] != null && e.value is String)
            slots[e.key]!: e.value as String,
      };
    } on FormatException {
      return {};
    }
  }

  static String encodeWorn(Map<WardrobeSlot, String> worn) =>
      jsonEncode({for (final e in worn.entries) e.key.name: e.value});
}
