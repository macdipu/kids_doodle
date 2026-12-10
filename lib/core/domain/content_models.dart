import 'dart:ui';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:smart_kids_doodle/core/domain/enums.dart';
import 'package:smart_kids_doodle/core/domain/offset_converter.dart';

part 'content_models.freezed.dart';
part 'content_models.g.dart';

@freezed
abstract class PictureWord with _$PictureWord {
  const factory PictureWord({
    required String word,
    required String image,
    required String audio,
  }) = _PictureWord;

  factory PictureWord.fromJson(Map<String, dynamic> json) =>
      _$PictureWordFromJson(json);
}

/// A learnable item. Ids include the script: `latin_A`, `bengali_অ`.
@freezed
abstract class ContentCard with _$ContentCard {
  const factory ContentCard({
    required String id,
    required CardType type,
    required ScriptId script,
    required WorldId world,
    required int order,
    required String display,
    required Map<String, String> names,
    required Map<String, List<PictureWord>> pictureWordsByLocale,
    int? numericValue,
    String? glyphGroup,
    Map<String, String>? sounds,
    String? strokeSetId,
    String? coloringPageId,
    @Default([]) List<String> gameIds,
    String? buddyAnimal,
  }) = _ContentCard;

  factory ContentCard.fromJson(Map<String, dynamic> json) =>
      _$ContentCardFromJson(json);
}

@freezed
abstract class Stroke with _$Stroke {
  const factory Stroke({
    required int order,
    @OffsetListConverter() required List<Offset> points,
    @Default(false) bool isDot,
  }) = _Stroke;

  factory Stroke.fromJson(Map<String, dynamic> json) => _$StrokeFromJson(json);
}

@freezed
abstract class StrokeSet with _$StrokeSet {
  const factory StrokeSet({
    required String id,
    required double width,
    required double height,
    required List<Stroke> strokes,
    double? baseline,
  }) = _StrokeSet;

  factory StrokeSet.fromJson(Map<String, dynamic> json) =>
      _$StrokeSetFromJson(json);
}

@freezed
abstract class Region with _$Region {
  const factory Region({
    required String id,
    required String path,
    int? targetColor,
    String? label,
  }) = _Region;

  factory Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);
}

@freezed
abstract class ColoringPage with _$ColoringPage {
  const factory ColoringPage({
    required String id,
    required String theme,
    required double width,
    required double height,
    required String outlinePath,
    required List<Region> regions,
    required List<String> palette,
    String? revealImage,
  }) = _ColoringPage;

  factory ColoringPage.fromJson(Map<String, dynamic> json) =>
      _$ColoringPageFromJson(json);
}
