// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ProfileSettings _$ProfileSettingsFromJson(Map<String, dynamic> json) =>
    _ProfileSettings(
      voiceLocale: json['voiceLocale'] as String? ?? 'en',
      alphabetPacks:
          (json['alphabetPacks'] as List<dynamic>?)
              ?.map((e) => $enumDecode(_$ScriptIdEnumMap, e))
              .toList() ??
          const [ScriptId.latin],
      nativeDigits: json['nativeDigits'] as bool? ?? false,
      voiceOn: json['voiceOn'] as bool? ?? true,
      musicVolume: (json['musicVolume'] as num?)?.toDouble() ?? 0.6,
      sfxVolume: (json['sfxVolume'] as num?)?.toDouble() ?? 1.0,
      leftHanded: json['leftHanded'] as bool? ?? false,
      upperFirst: json['upperFirst'] as bool? ?? true,
      unlockAll: json['unlockAll'] as bool? ?? false,
      difficultyOverride: $enumDecodeNullable(
        _$AgeBandEnumMap,
        json['difficultyOverride'],
      ),
      dailyLimitMin: (json['dailyLimitMin'] as num?)?.toInt() ?? 0,
      traceBrush:
          $enumDecodeNullable(
            _$BrushTypeEnumMap,
            json['traceBrush'],
            unknownValue: BrushType.crayon,
          ) ??
          BrushType.crayon,
      reduceMotion: json['reduceMotion'] as bool? ?? false,
    );

Map<String, dynamic> _$ProfileSettingsToJson(_ProfileSettings instance) =>
    <String, dynamic>{
      'voiceLocale': instance.voiceLocale,
      'alphabetPacks': instance.alphabetPacks
          .map((e) => _$ScriptIdEnumMap[e]!)
          .toList(),
      'nativeDigits': instance.nativeDigits,
      'voiceOn': instance.voiceOn,
      'musicVolume': instance.musicVolume,
      'sfxVolume': instance.sfxVolume,
      'leftHanded': instance.leftHanded,
      'upperFirst': instance.upperFirst,
      'unlockAll': instance.unlockAll,
      'difficultyOverride': _$AgeBandEnumMap[instance.difficultyOverride],
      'dailyLimitMin': instance.dailyLimitMin,
      'traceBrush': _$BrushTypeEnumMap[instance.traceBrush]!,
      'reduceMotion': instance.reduceMotion,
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

const _$AgeBandEnumMap = {
  AgeBand.toddler: 'toddler',
  AgeBand.preK: 'preK',
  AgeBand.kinder: 'kinder',
};

const _$BrushTypeEnumMap = {
  BrushType.crayon: 'crayon',
  BrushType.marker: 'marker',
  BrushType.paint: 'paint',
  BrushType.chalk: 'chalk',
  BrushType.rainbow: 'rainbow',
  BrushType.glitter: 'glitter',
  BrushType.neon: 'neon',
  BrushType.stamp: 'stamp',
  BrushType.sticker: 'sticker',
};
