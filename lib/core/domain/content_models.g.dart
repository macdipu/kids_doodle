// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PictureWord _$PictureWordFromJson(Map<String, dynamic> json) => _PictureWord(
  word: json['word'] as String,
  image: json['image'] as String,
  audio: json['audio'] as String,
  picture: json['picture'] as String?,
);

Map<String, dynamic> _$PictureWordToJson(_PictureWord instance) =>
    <String, dynamic>{
      'word': instance.word,
      'image': instance.image,
      'audio': instance.audio,
      'picture': instance.picture,
    };

_ContentCard _$ContentCardFromJson(Map<String, dynamic> json) => _ContentCard(
  id: json['id'] as String,
  type: $enumDecode(_$CardTypeEnumMap, json['type']),
  world: $enumDecode(_$WorldIdEnumMap, json['world']),
  order: (json['order'] as num).toInt(),
  display: json['display'] as String,
  names: Map<String, String>.from(json['names'] as Map),
  script: $enumDecodeNullable(_$ScriptIdEnumMap, json['script']),
  pictureWordsByLocale:
      (json['pictureWordsByLocale'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          (e as List<dynamic>)
              .map((e) => PictureWord.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      ) ??
      const {},
  category: json['category'] as String?,
  letters:
      (json['letters'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  numericValue: (json['numericValue'] as num?)?.toInt(),
  glyphGroup: json['glyphGroup'] as String?,
  sounds: (json['sounds'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, e as String),
  ),
  strokeSetId: json['strokeSetId'] as String?,
  coloringPageId: json['coloringPageId'] as String?,
  gameIds:
      (json['gameIds'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  buddyAnimal: json['buddyAnimal'] as String?,
);

Map<String, dynamic> _$ContentCardToJson(_ContentCard instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$CardTypeEnumMap[instance.type]!,
      'world': _$WorldIdEnumMap[instance.world]!,
      'order': instance.order,
      'display': instance.display,
      'names': instance.names,
      'script': _$ScriptIdEnumMap[instance.script],
      'pictureWordsByLocale': instance.pictureWordsByLocale,
      'category': instance.category,
      'letters': instance.letters,
      'numericValue': instance.numericValue,
      'glyphGroup': instance.glyphGroup,
      'sounds': instance.sounds,
      'strokeSetId': instance.strokeSetId,
      'coloringPageId': instance.coloringPageId,
      'gameIds': instance.gameIds,
      'buddyAnimal': instance.buddyAnimal,
    };

const _$CardTypeEnumMap = {
  CardType.letterUpper: 'letterUpper',
  CardType.letterLower: 'letterLower',
  CardType.number: 'number',
  CardType.shape: 'shape',
  CardType.color: 'color',
  CardType.picture: 'picture',
  CardType.word: 'word',
};

const _$WorldIdEnumMap = {
  WorldId.abcForest: 'abcForest',
  WorldId.beach123: 'beach123',
  WorldId.shapeMountain: 'shapeMountain',
  WorldId.colorLake: 'colorLake',
  WorldId.natureGarden: 'natureGarden',
  WorldId.artStudio: 'artStudio',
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

_Stroke _$StrokeFromJson(Map<String, dynamic> json) => _Stroke(
  order: (json['order'] as num).toInt(),
  points: const OffsetListConverter().fromJson(json['points'] as List),
  isDot: json['isDot'] as bool? ?? false,
);

Map<String, dynamic> _$StrokeToJson(_Stroke instance) => <String, dynamic>{
  'order': instance.order,
  'points': const OffsetListConverter().toJson(instance.points),
  'isDot': instance.isDot,
};

_StrokeSet _$StrokeSetFromJson(Map<String, dynamic> json) => _StrokeSet(
  id: json['id'] as String,
  width: (json['width'] as num).toDouble(),
  height: (json['height'] as num).toDouble(),
  strokes: (json['strokes'] as List<dynamic>)
      .map((e) => Stroke.fromJson(e as Map<String, dynamic>))
      .toList(),
  baseline: (json['baseline'] as num?)?.toDouble(),
);

Map<String, dynamic> _$StrokeSetToJson(_StrokeSet instance) =>
    <String, dynamic>{
      'id': instance.id,
      'width': instance.width,
      'height': instance.height,
      'strokes': instance.strokes,
      'baseline': instance.baseline,
    };

_Region _$RegionFromJson(Map<String, dynamic> json) => _Region(
  id: json['id'] as String,
  path: json['path'] as String,
  targetColor: (json['targetColor'] as num?)?.toInt(),
  label: json['label'] as String?,
);

Map<String, dynamic> _$RegionToJson(_Region instance) => <String, dynamic>{
  'id': instance.id,
  'path': instance.path,
  'targetColor': instance.targetColor,
  'label': instance.label,
};

_ColoringPage _$ColoringPageFromJson(Map<String, dynamic> json) =>
    _ColoringPage(
      id: json['id'] as String,
      theme: json['theme'] as String,
      width: (json['width'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      outlinePath: json['outlinePath'] as String,
      regions: (json['regions'] as List<dynamic>)
          .map((e) => Region.fromJson(e as Map<String, dynamic>))
          .toList(),
      palette: (json['palette'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      revealImage: json['revealImage'] as String?,
    );

Map<String, dynamic> _$ColoringPageToJson(_ColoringPage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'theme': instance.theme,
      'width': instance.width,
      'height': instance.height,
      'outlinePath': instance.outlinePath,
      'regions': instance.regions,
      'palette': instance.palette,
      'revealImage': instance.revealImage,
    };
