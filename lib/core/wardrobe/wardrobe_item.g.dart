// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wardrobe_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WardrobeItem _$WardrobeItemFromJson(Map<String, dynamic> json) =>
    _WardrobeItem(
      id: json['id'] as String,
      slot: $enumDecode(_$WardrobeSlotEnumMap, json['slot']),
      style: $enumDecode(_$WardrobeStyleEnumMap, json['style']),
      rgb: json['rgb'] as String,
      price: (json['price'] as num).toInt(),
      name: json['name'] as String,
    );

Map<String, dynamic> _$WardrobeItemToJson(_WardrobeItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'slot': _$WardrobeSlotEnumMap[instance.slot]!,
      'style': _$WardrobeStyleEnumMap[instance.style]!,
      'rgb': instance.rgb,
      'price': instance.price,
      'name': instance.name,
    };

const _$WardrobeSlotEnumMap = {
  WardrobeSlot.head: 'head',
  WardrobeSlot.eyes: 'eyes',
  WardrobeSlot.neck: 'neck',
};

const _$WardrobeStyleEnumMap = {
  WardrobeStyle.partyHat: 'partyHat',
  WardrobeStyle.flower: 'flower',
  WardrobeStyle.cap: 'cap',
  WardrobeStyle.crown: 'crown',
  WardrobeStyle.roundGlasses: 'roundGlasses',
  WardrobeStyle.sunglasses: 'sunglasses',
  WardrobeStyle.bowTie: 'bowTie',
  WardrobeStyle.scarf: 'scarf',
};
