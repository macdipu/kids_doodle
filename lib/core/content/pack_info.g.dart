// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pack_info.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PackInfo _$PackInfoFromJson(Map<String, dynamic> json) => _PackInfo(
  id: json['id'] as String,
  type: json['type'] as String,
  version: (json['version'] as num).toInt(),
  minAppVersion: json['minAppVersion'] as String? ?? '1.0.0',
  fonts:
      (json['fonts'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  worlds:
      (json['worlds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  name: json['name'] as String?,
  locale: json['locale'] as String?,
  ttsLanguage: json['ttsLanguage'] as String?,
  script: $enumDecodeNullable(
    _$ScriptIdEnumMap,
    json['script'],
    unknownValue: JsonKey.nullForUndefinedEnumValue,
  ),
);

Map<String, dynamic> _$PackInfoToJson(_PackInfo instance) => <String, dynamic>{
  'id': instance.id,
  'type': instance.type,
  'version': instance.version,
  'minAppVersion': instance.minAppVersion,
  'fonts': instance.fonts,
  'worlds': instance.worlds,
  'name': instance.name,
  'locale': instance.locale,
  'ttsLanguage': instance.ttsLanguage,
  'script': _$ScriptIdEnumMap[instance.script],
};

const _$ScriptIdEnumMap = {
  ScriptId.latin: 'latin',
  ScriptId.bengali: 'bengali',
  ScriptId.devanagari: 'devanagari',
  ScriptId.arabic: 'arabic',
  ScriptId.tamil: 'tamil',
  ScriptId.sinhala: 'sinhala',
  ScriptId.thai: 'thai',
  ScriptId.hangul: 'hangul',
  ScriptId.kana: 'kana',
  ScriptId.han: 'han',
};
