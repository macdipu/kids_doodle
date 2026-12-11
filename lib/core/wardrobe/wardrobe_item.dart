import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/content/pack_assets.dart';

part 'wardrobe_item.freezed.dart';
part 'wardrobe_item.g.dart';

/// Where on Doodle an item is worn. One item per slot (FR-RWD-03).
enum WardrobeSlot { head, eyes, neck }

/// How an item is drawn; each style is painted in code
/// (`core/widgets/wearable_painter.dart`), tinted with the item's colour.
enum WardrobeStyle {
  partyHat,
  flower,
  cap,
  crown,
  roundGlasses,
  sunglasses,
  bowTie,
  scarf,
}

/// One thing Doodle can wear, bought with stars (`assets/wardrobe/`,
/// docs/CONTENT_SPEC.md → Wardrobe).
@freezed
abstract class WardrobeItem with _$WardrobeItem {
  const factory WardrobeItem({
    required String id,
    required WardrobeSlot slot,
    required WardrobeStyle style,

    /// `#RRGGBB`.
    required String rgb,

    /// Stars it costs, 1–6, shown as star pips.
    required int price,

    /// Spoken name (TTS); never shown.
    required String name,
  }) = _WardrobeItem;

  factory WardrobeItem.fromJson(Map<String, dynamic> json) =>
      _$WardrobeItemFromJson(json);
}

/// The bundled wardrobe file.
const wardrobeAsset = 'assets/wardrobe/wardrobe.json';

/// Reads the wardrobe items, in file order.
Future<List<WardrobeItem>> loadWardrobe(PackAssets assets) async {
  final json = jsonDecode(
    await assets.loadString(wardrobeAsset),
  ) as Map<String, dynamic>;
  return [
    for (final i in json['items'] as List)
      WardrobeItem.fromJson(i as Map<String, dynamic>),
  ];
}
