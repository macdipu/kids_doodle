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

    /// The coloring page drawn, fully coloured, as the word's picture in
    /// the Meet step (`page_fruits_apple`, `page_meet_ball`). Null when no
    /// picture exists yet: Meet then shows a quiet speaker (ADR-056).
    String? picture,
  }) = _PictureWord;

  factory PictureWord.fromJson(Map<String, dynamic> json) =>
      _$PictureWordFromJson(json);
}

/// A learnable item. Ids include the script: `latin_A`, `bengali_অ`.
/// Picture cards (animals, birds, fruits) have no script; their ids start
/// with their category instead: `animals_cat`.
@freezed
abstract class ContentCard with _$ContentCard {
  const factory ContentCard({
    required String id,
    required CardType type,
    required WorldId world,
    required int order,
    required String display,
    required Map<String, String> names,
    ScriptId? script,
    @Default({}) Map<String, List<PictureWord>> pictureWordsByLocale,

    /// Picture cards: `animals`, `birds`, `fruits`; word cards: `words`.
    /// Other cards are grouped by [type] (see `CardCategory.group`).
    String? category,

    /// Word cards: the letter cards it is spelled with, in order
    /// (`latin_C`, `latin_A`, `latin_T`). Tracing walks their strokes.
    @Default([]) List<String> letters,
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

/// Groups cards for the activity picker (FR-HOME-07).
extension CardCategory on ContentCard {
  /// [ContentCard.category] when set, otherwise one derived from the type:
  /// `letters`, `numbers`, `shapes`, `colors` or `pictures`.
  String get group =>
      category ??
      switch (type) {
        CardType.letterUpper || CardType.letterLower => 'letters',
        CardType.number => 'numbers',
        CardType.shape => 'shapes',
        CardType.color => 'colors',
        CardType.picture => 'pictures',
        CardType.word => 'words',
      };

  /// A picture card (animals, birds, fruits).
  bool get isPicture => type == CardType.picture;

  /// A word card, spelled with [ContentCard.letters].
  bool get isWord => type == CardType.word;

  /// A shape card (circle, star…); its face is its coloring page.
  bool get isShape => type == CardType.shape;

  /// A colour card (red, blue…); its face is its coloring page, a thing
  /// of that colour.
  bool get isColor => type == CardType.color;

  /// Shown on white as its finished picture (picture, shape and colour
  /// cards), not on a coloured tile.
  bool get facesOnWhite => isPicture || isShape || isColor;

  /// Drawn as its picture (picture, word, shape and colour cards) rather
  /// than a glyph, so a shape's or colour's name is never shown as text.
  bool get showsPicture => isPicture || isWord || isShape || isColor;

  /// Has strokes to trace: its own stroke set, or a word's letters.
  bool get canTrace => strokeSetId != null || letters.isNotEmpty;
}
