// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'content_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PictureWord {

 String get word; String get image; String get audio;/// The coloring page drawn, fully coloured, as the word's picture in
/// the Meet step (`page_fruits_apple`, `page_meet_ball`). Null when no
/// picture exists yet: Meet then shows a quiet speaker (ADR-056).
 String? get picture;
/// Create a copy of PictureWord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PictureWordCopyWith<PictureWord> get copyWith => _$PictureWordCopyWithImpl<PictureWord>(this as PictureWord, _$identity);

  /// Serializes this PictureWord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PictureWord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PictureWord&&(identical(other.word, _this.word) || other.word == _this.word)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.audio, _this.audio) || other.audio == _this.audio)&&(identical(other.picture, _this.picture) || other.picture == _this.picture));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PictureWord;
  return Object.hash(runtimeType,_this.word,_this.image,_this.audio,_this.picture);
}

@override
String toString() {
  final _this = this as PictureWord;
  return 'PictureWord(word: ${_this.word}, image: ${_this.image}, audio: ${_this.audio}, picture: ${_this.picture})';
}


}

/// @nodoc
abstract mixin class $PictureWordCopyWith<$Res>  {
  factory $PictureWordCopyWith(PictureWord value, $Res Function(PictureWord) _then) = _$PictureWordCopyWithImpl;
@useResult
$Res call({
 String word, String image, String audio, String? picture
});




}
/// @nodoc
class _$PictureWordCopyWithImpl<$Res>
    implements $PictureWordCopyWith<$Res> {
  _$PictureWordCopyWithImpl(this._self, this._then);

  final PictureWord _self;
  final $Res Function(PictureWord) _then;

/// Create a copy of PictureWord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? word = null,Object? image = null,Object? audio = null,Object? picture = freezed,}) {
  return _then(PictureWord(
word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as String,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PictureWord].
extension PictureWordPatterns on PictureWord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PictureWord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PictureWord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PictureWord value)  $default,){
final _that = this;
switch (_that) {
case _PictureWord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PictureWord value)?  $default,){
final _that = this;
switch (_that) {
case _PictureWord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String word,  String image,  String audio,  String? picture)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PictureWord() when $default != null:
return $default(_that.word,_that.image,_that.audio,_that.picture);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String word,  String image,  String audio,  String? picture)  $default,) {final _that = this;
switch (_that) {
case _PictureWord():
return $default(_that.word,_that.image,_that.audio,_that.picture);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String word,  String image,  String audio,  String? picture)?  $default,) {final _that = this;
switch (_that) {
case _PictureWord() when $default != null:
return $default(_that.word,_that.image,_that.audio,_that.picture);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PictureWord implements PictureWord {
  const _PictureWord({required this.word, required this.image, required this.audio, this.picture});
  factory _PictureWord.fromJson(Map<String, dynamic> json) => _$PictureWordFromJson(json);

@override final  String word;
@override final  String image;
@override final  String audio;
/// The coloring page drawn, fully coloured, as the word's picture in
/// the Meet step (`page_fruits_apple`, `page_meet_ball`). Null when no
/// picture exists yet: Meet then shows a quiet speaker (ADR-056).
@override final  String? picture;

/// Create a copy of PictureWord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PictureWordCopyWith<_PictureWord> get copyWith => __$PictureWordCopyWithImpl<_PictureWord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PictureWordToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PictureWord&&(identical(other.word, word) || other.word == word)&&(identical(other.image, image) || other.image == image)&&(identical(other.audio, audio) || other.audio == audio)&&(identical(other.picture, picture) || other.picture == picture));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,word,image,audio,picture);
}

@override
String toString() {
    return 'PictureWord(word: $word, image: $image, audio: $audio, picture: $picture)';
}


}

/// @nodoc
abstract mixin class _$PictureWordCopyWith<$Res> implements $PictureWordCopyWith<$Res> {
  factory _$PictureWordCopyWith(_PictureWord value, $Res Function(_PictureWord) _then) = __$PictureWordCopyWithImpl;
@override @useResult
$Res call({
 String word, String image, String audio, String? picture
});




}
/// @nodoc
class __$PictureWordCopyWithImpl<$Res>
    implements _$PictureWordCopyWith<$Res> {
  __$PictureWordCopyWithImpl(this._self, this._then);

  final _PictureWord _self;
  final $Res Function(_PictureWord) _then;

/// Create a copy of PictureWord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? word = null,Object? image = null,Object? audio = null,Object? picture = freezed,}) {
  return _then(_PictureWord(
word: null == word ? _self.word : word // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as String,picture: freezed == picture ? _self.picture : picture // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ContentCard {

 String get id; CardType get type; WorldId get world; int get order; String get display; Map<String, String> get names; ScriptId? get script; Map<String, List<PictureWord>> get pictureWordsByLocale;/// Picture cards: `animals`, `birds`, `fruits`; word cards: `words`.
/// Other cards are grouped by [type] (see `CardCategory.group`).
 String? get category;/// Word cards: the letter cards it is spelled with, in order
/// (`latin_C`, `latin_A`, `latin_T`). Tracing walks their strokes.
 List<String> get letters; int? get numericValue; String? get glyphGroup; Map<String, String>? get sounds; String? get strokeSetId; String? get coloringPageId; List<String> get gameIds; String? get buddyAnimal;
/// Create a copy of ContentCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentCardCopyWith<ContentCard> get copyWith => _$ContentCardCopyWithImpl<ContentCard>(this as ContentCard, _$identity);

  /// Serializes this ContentCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ContentCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.world, _this.world) || other.world == _this.world)&&(identical(other.order, _this.order) || other.order == _this.order)&&(identical(other.display, _this.display) || other.display == _this.display)&&const DeepCollectionEquality().equals(other.names, _this.names)&&(identical(other.script, _this.script) || other.script == _this.script)&&const DeepCollectionEquality().equals(other.pictureWordsByLocale, _this.pictureWordsByLocale)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.letters, _this.letters)&&(identical(other.numericValue, _this.numericValue) || other.numericValue == _this.numericValue)&&(identical(other.glyphGroup, _this.glyphGroup) || other.glyphGroup == _this.glyphGroup)&&const DeepCollectionEquality().equals(other.sounds, _this.sounds)&&(identical(other.strokeSetId, _this.strokeSetId) || other.strokeSetId == _this.strokeSetId)&&(identical(other.coloringPageId, _this.coloringPageId) || other.coloringPageId == _this.coloringPageId)&&const DeepCollectionEquality().equals(other.gameIds, _this.gameIds)&&(identical(other.buddyAnimal, _this.buddyAnimal) || other.buddyAnimal == _this.buddyAnimal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ContentCard;
  return Object.hash(runtimeType,_this.id,_this.type,_this.world,_this.order,_this.display,const DeepCollectionEquality().hash(_this.names),_this.script,const DeepCollectionEquality().hash(_this.pictureWordsByLocale),_this.category,const DeepCollectionEquality().hash(_this.letters),_this.numericValue,_this.glyphGroup,const DeepCollectionEquality().hash(_this.sounds),_this.strokeSetId,_this.coloringPageId,const DeepCollectionEquality().hash(_this.gameIds),_this.buddyAnimal);
}

@override
String toString() {
  final _this = this as ContentCard;
  return 'ContentCard(id: ${_this.id}, type: ${_this.type}, world: ${_this.world}, order: ${_this.order}, display: ${_this.display}, names: ${_this.names}, script: ${_this.script}, pictureWordsByLocale: ${_this.pictureWordsByLocale}, category: ${_this.category}, letters: ${_this.letters}, numericValue: ${_this.numericValue}, glyphGroup: ${_this.glyphGroup}, sounds: ${_this.sounds}, strokeSetId: ${_this.strokeSetId}, coloringPageId: ${_this.coloringPageId}, gameIds: ${_this.gameIds}, buddyAnimal: ${_this.buddyAnimal})';
}


}

/// @nodoc
abstract mixin class $ContentCardCopyWith<$Res>  {
  factory $ContentCardCopyWith(ContentCard value, $Res Function(ContentCard) _then) = _$ContentCardCopyWithImpl;
@useResult
$Res call({
 String id, CardType type, WorldId world, int order, String display, Map<String, String> names, ScriptId? script, Map<String, List<PictureWord>> pictureWordsByLocale, String? category, List<String> letters, int? numericValue, String? glyphGroup, Map<String, String>? sounds, String? strokeSetId, String? coloringPageId, List<String> gameIds, String? buddyAnimal
});




}
/// @nodoc
class _$ContentCardCopyWithImpl<$Res>
    implements $ContentCardCopyWith<$Res> {
  _$ContentCardCopyWithImpl(this._self, this._then);

  final ContentCard _self;
  final $Res Function(ContentCard) _then;

/// Create a copy of ContentCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? world = null,Object? order = null,Object? display = null,Object? names = null,Object? script = freezed,Object? pictureWordsByLocale = null,Object? category = freezed,Object? letters = null,Object? numericValue = freezed,Object? glyphGroup = freezed,Object? sounds = freezed,Object? strokeSetId = freezed,Object? coloringPageId = freezed,Object? gameIds = null,Object? buddyAnimal = freezed,}) {
  return _then(ContentCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CardType,world: null == world ? _self.world : world // ignore: cast_nullable_to_non_nullable
as WorldId,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self.names : names // ignore: cast_nullable_to_non_nullable
as Map<String, String>,script: freezed == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as ScriptId?,pictureWordsByLocale: null == pictureWordsByLocale ? _self.pictureWordsByLocale : pictureWordsByLocale // ignore: cast_nullable_to_non_nullable
as Map<String, List<PictureWord>>,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,letters: null == letters ? _self.letters : letters // ignore: cast_nullable_to_non_nullable
as List<String>,numericValue: freezed == numericValue ? _self.numericValue : numericValue // ignore: cast_nullable_to_non_nullable
as int?,glyphGroup: freezed == glyphGroup ? _self.glyphGroup : glyphGroup // ignore: cast_nullable_to_non_nullable
as String?,sounds: freezed == sounds ? _self.sounds : sounds // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,strokeSetId: freezed == strokeSetId ? _self.strokeSetId : strokeSetId // ignore: cast_nullable_to_non_nullable
as String?,coloringPageId: freezed == coloringPageId ? _self.coloringPageId : coloringPageId // ignore: cast_nullable_to_non_nullable
as String?,gameIds: null == gameIds ? _self.gameIds : gameIds // ignore: cast_nullable_to_non_nullable
as List<String>,buddyAnimal: freezed == buddyAnimal ? _self.buddyAnimal : buddyAnimal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ContentCard].
extension ContentCardPatterns on ContentCard {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ContentCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ContentCard() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ContentCard value)  $default,){
final _that = this;
switch (_that) {
case _ContentCard():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ContentCard value)?  $default,){
final _that = this;
switch (_that) {
case _ContentCard() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  CardType type,  WorldId world,  int order,  String display,  Map<String, String> names,  ScriptId? script,  Map<String, List<PictureWord>> pictureWordsByLocale,  String? category,  List<String> letters,  int? numericValue,  String? glyphGroup,  Map<String, String>? sounds,  String? strokeSetId,  String? coloringPageId,  List<String> gameIds,  String? buddyAnimal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ContentCard() when $default != null:
return $default(_that.id,_that.type,_that.world,_that.order,_that.display,_that.names,_that.script,_that.pictureWordsByLocale,_that.category,_that.letters,_that.numericValue,_that.glyphGroup,_that.sounds,_that.strokeSetId,_that.coloringPageId,_that.gameIds,_that.buddyAnimal);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  CardType type,  WorldId world,  int order,  String display,  Map<String, String> names,  ScriptId? script,  Map<String, List<PictureWord>> pictureWordsByLocale,  String? category,  List<String> letters,  int? numericValue,  String? glyphGroup,  Map<String, String>? sounds,  String? strokeSetId,  String? coloringPageId,  List<String> gameIds,  String? buddyAnimal)  $default,) {final _that = this;
switch (_that) {
case _ContentCard():
return $default(_that.id,_that.type,_that.world,_that.order,_that.display,_that.names,_that.script,_that.pictureWordsByLocale,_that.category,_that.letters,_that.numericValue,_that.glyphGroup,_that.sounds,_that.strokeSetId,_that.coloringPageId,_that.gameIds,_that.buddyAnimal);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  CardType type,  WorldId world,  int order,  String display,  Map<String, String> names,  ScriptId? script,  Map<String, List<PictureWord>> pictureWordsByLocale,  String? category,  List<String> letters,  int? numericValue,  String? glyphGroup,  Map<String, String>? sounds,  String? strokeSetId,  String? coloringPageId,  List<String> gameIds,  String? buddyAnimal)?  $default,) {final _that = this;
switch (_that) {
case _ContentCard() when $default != null:
return $default(_that.id,_that.type,_that.world,_that.order,_that.display,_that.names,_that.script,_that.pictureWordsByLocale,_that.category,_that.letters,_that.numericValue,_that.glyphGroup,_that.sounds,_that.strokeSetId,_that.coloringPageId,_that.gameIds,_that.buddyAnimal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ContentCard implements ContentCard {
  const _ContentCard({required this.id, required this.type, required this.world, required this.order, required this.display, required  Map<String, String> names, this.script,  Map<String, List<PictureWord>> pictureWordsByLocale = const {}, this.category,  List<String> letters = const [], this.numericValue, this.glyphGroup,  Map<String, String>? sounds, this.strokeSetId, this.coloringPageId,  List<String> gameIds = const [], this.buddyAnimal}): _names = names,_pictureWordsByLocale = pictureWordsByLocale,_letters = letters,_sounds = sounds,_gameIds = gameIds;
  factory _ContentCard.fromJson(Map<String, dynamic> json) => _$ContentCardFromJson(json);

@override final  String id;
@override final  CardType type;
@override final  WorldId world;
@override final  int order;
@override final  String display;
 final  Map<String, String> _names;
@override Map<String, String> get names {
  if (_names is EqualUnmodifiableMapView) return _names;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_names);
}

@override final  ScriptId? script;
 final  Map<String, List<PictureWord>> _pictureWordsByLocale;
@override@JsonKey() Map<String, List<PictureWord>> get pictureWordsByLocale {
  if (_pictureWordsByLocale is EqualUnmodifiableMapView) return _pictureWordsByLocale;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pictureWordsByLocale);
}

/// Picture cards: `animals`, `birds`, `fruits`; word cards: `words`.
/// Other cards are grouped by [type] (see `CardCategory.group`).
@override final  String? category;
/// Word cards: the letter cards it is spelled with, in order
/// (`latin_C`, `latin_A`, `latin_T`). Tracing walks their strokes.
 final  List<String> _letters;
/// Word cards: the letter cards it is spelled with, in order
/// (`latin_C`, `latin_A`, `latin_T`). Tracing walks their strokes.
@override@JsonKey() List<String> get letters {
  if (_letters is EqualUnmodifiableListView) return _letters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_letters);
}

@override final  int? numericValue;
@override final  String? glyphGroup;
 final  Map<String, String>? _sounds;
@override Map<String, String>? get sounds {
  final value = _sounds;
  if (value == null) return null;
  if (_sounds is EqualUnmodifiableMapView) return _sounds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  String? strokeSetId;
@override final  String? coloringPageId;
 final  List<String> _gameIds;
@override@JsonKey() List<String> get gameIds {
  if (_gameIds is EqualUnmodifiableListView) return _gameIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gameIds);
}

@override final  String? buddyAnimal;

/// Create a copy of ContentCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ContentCardCopyWith<_ContentCard> get copyWith => __$ContentCardCopyWithImpl<_ContentCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ContentCardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ContentCard&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.world, world) || other.world == world)&&(identical(other.order, order) || other.order == order)&&(identical(other.display, display) || other.display == display)&&const DeepCollectionEquality().equals(other.names, _names)&&(identical(other.script, script) || other.script == script)&&const DeepCollectionEquality().equals(other.pictureWordsByLocale, _pictureWordsByLocale)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.letters, _letters)&&(identical(other.numericValue, numericValue) || other.numericValue == numericValue)&&(identical(other.glyphGroup, glyphGroup) || other.glyphGroup == glyphGroup)&&const DeepCollectionEquality().equals(other.sounds, _sounds)&&(identical(other.strokeSetId, strokeSetId) || other.strokeSetId == strokeSetId)&&(identical(other.coloringPageId, coloringPageId) || other.coloringPageId == coloringPageId)&&const DeepCollectionEquality().equals(other.gameIds, _gameIds)&&(identical(other.buddyAnimal, buddyAnimal) || other.buddyAnimal == buddyAnimal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,world,order,display,const DeepCollectionEquality().hash(_names),script,const DeepCollectionEquality().hash(_pictureWordsByLocale),category,const DeepCollectionEquality().hash(_letters),numericValue,glyphGroup,const DeepCollectionEquality().hash(_sounds),strokeSetId,coloringPageId,const DeepCollectionEquality().hash(_gameIds),buddyAnimal);
}

@override
String toString() {
    return 'ContentCard(id: $id, type: $type, world: $world, order: $order, display: $display, names: $names, script: $script, pictureWordsByLocale: $pictureWordsByLocale, category: $category, letters: $letters, numericValue: $numericValue, glyphGroup: $glyphGroup, sounds: $sounds, strokeSetId: $strokeSetId, coloringPageId: $coloringPageId, gameIds: $gameIds, buddyAnimal: $buddyAnimal)';
}


}

/// @nodoc
abstract mixin class _$ContentCardCopyWith<$Res> implements $ContentCardCopyWith<$Res> {
  factory _$ContentCardCopyWith(_ContentCard value, $Res Function(_ContentCard) _then) = __$ContentCardCopyWithImpl;
@override @useResult
$Res call({
 String id, CardType type, WorldId world, int order, String display, Map<String, String> names, ScriptId? script, Map<String, List<PictureWord>> pictureWordsByLocale, String? category, List<String> letters, int? numericValue, String? glyphGroup, Map<String, String>? sounds, String? strokeSetId, String? coloringPageId, List<String> gameIds, String? buddyAnimal
});




}
/// @nodoc
class __$ContentCardCopyWithImpl<$Res>
    implements _$ContentCardCopyWith<$Res> {
  __$ContentCardCopyWithImpl(this._self, this._then);

  final _ContentCard _self;
  final $Res Function(_ContentCard) _then;

/// Create a copy of ContentCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? world = null,Object? order = null,Object? display = null,Object? names = null,Object? script = freezed,Object? pictureWordsByLocale = null,Object? category = freezed,Object? letters = null,Object? numericValue = freezed,Object? glyphGroup = freezed,Object? sounds = freezed,Object? strokeSetId = freezed,Object? coloringPageId = freezed,Object? gameIds = null,Object? buddyAnimal = freezed,}) {
  return _then(_ContentCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CardType,world: null == world ? _self.world : world // ignore: cast_nullable_to_non_nullable
as WorldId,order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,display: null == display ? _self.display : display // ignore: cast_nullable_to_non_nullable
as String,names: null == names ? _self._names : names // ignore: cast_nullable_to_non_nullable
as Map<String, String>,script: freezed == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as ScriptId?,pictureWordsByLocale: null == pictureWordsByLocale ? _self._pictureWordsByLocale : pictureWordsByLocale // ignore: cast_nullable_to_non_nullable
as Map<String, List<PictureWord>>,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,letters: null == letters ? _self._letters : letters // ignore: cast_nullable_to_non_nullable
as List<String>,numericValue: freezed == numericValue ? _self.numericValue : numericValue // ignore: cast_nullable_to_non_nullable
as int?,glyphGroup: freezed == glyphGroup ? _self.glyphGroup : glyphGroup // ignore: cast_nullable_to_non_nullable
as String?,sounds: freezed == sounds ? _self._sounds : sounds // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,strokeSetId: freezed == strokeSetId ? _self.strokeSetId : strokeSetId // ignore: cast_nullable_to_non_nullable
as String?,coloringPageId: freezed == coloringPageId ? _self.coloringPageId : coloringPageId // ignore: cast_nullable_to_non_nullable
as String?,gameIds: null == gameIds ? _self._gameIds : gameIds // ignore: cast_nullable_to_non_nullable
as List<String>,buddyAnimal: freezed == buddyAnimal ? _self.buddyAnimal : buddyAnimal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$Stroke {

 int get order;@OffsetListConverter() List<Offset> get points; bool get isDot;
/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StrokeCopyWith<Stroke> get copyWith => _$StrokeCopyWithImpl<Stroke>(this as Stroke, _$identity);

  /// Serializes this Stroke to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Stroke;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Stroke&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.points, _this.points)&&(identical(other.isDot, _this.isDot) || other.isDot == _this.isDot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Stroke;
  return Object.hash(runtimeType,_this.order,const DeepCollectionEquality().hash(_this.points),_this.isDot);
}

@override
String toString() {
  final _this = this as Stroke;
  return 'Stroke(order: ${_this.order}, points: ${_this.points}, isDot: ${_this.isDot})';
}


}

/// @nodoc
abstract mixin class $StrokeCopyWith<$Res>  {
  factory $StrokeCopyWith(Stroke value, $Res Function(Stroke) _then) = _$StrokeCopyWithImpl;
@useResult
$Res call({
 int order,@OffsetListConverter() List<Offset> points, bool isDot
});




}
/// @nodoc
class _$StrokeCopyWithImpl<$Res>
    implements $StrokeCopyWith<$Res> {
  _$StrokeCopyWithImpl(this._self, this._then);

  final Stroke _self;
  final $Res Function(Stroke) _then;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? points = null,Object? isDot = null,}) {
  return _then(Stroke(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<Offset>,isDot: null == isDot ? _self.isDot : isDot // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Stroke].
extension StrokePatterns on Stroke {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Stroke value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Stroke value)  $default,){
final _that = this;
switch (_that) {
case _Stroke():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Stroke value)?  $default,){
final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int order, @OffsetListConverter()  List<Offset> points,  bool isDot)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that.order,_that.points,_that.isDot);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int order, @OffsetListConverter()  List<Offset> points,  bool isDot)  $default,) {final _that = this;
switch (_that) {
case _Stroke():
return $default(_that.order,_that.points,_that.isDot);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int order, @OffsetListConverter()  List<Offset> points,  bool isDot)?  $default,) {final _that = this;
switch (_that) {
case _Stroke() when $default != null:
return $default(_that.order,_that.points,_that.isDot);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Stroke implements Stroke {
  const _Stroke({required this.order, @OffsetListConverter() required  List<Offset> points, this.isDot = false}): _points = points;
  factory _Stroke.fromJson(Map<String, dynamic> json) => _$StrokeFromJson(json);

@override final  int order;
 final  List<Offset> _points;
@override@OffsetListConverter() List<Offset> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}

@override@JsonKey() final  bool isDot;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StrokeCopyWith<_Stroke> get copyWith => __$StrokeCopyWithImpl<_Stroke>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StrokeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Stroke&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.points, _points)&&(identical(other.isDot, isDot) || other.isDot == isDot));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,order,const DeepCollectionEquality().hash(_points),isDot);
}

@override
String toString() {
    return 'Stroke(order: $order, points: $points, isDot: $isDot)';
}


}

/// @nodoc
abstract mixin class _$StrokeCopyWith<$Res> implements $StrokeCopyWith<$Res> {
  factory _$StrokeCopyWith(_Stroke value, $Res Function(_Stroke) _then) = __$StrokeCopyWithImpl;
@override @useResult
$Res call({
 int order,@OffsetListConverter() List<Offset> points, bool isDot
});




}
/// @nodoc
class __$StrokeCopyWithImpl<$Res>
    implements _$StrokeCopyWith<$Res> {
  __$StrokeCopyWithImpl(this._self, this._then);

  final _Stroke _self;
  final $Res Function(_Stroke) _then;

/// Create a copy of Stroke
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? points = null,Object? isDot = null,}) {
  return _then(_Stroke(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as int,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<Offset>,isDot: null == isDot ? _self.isDot : isDot // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$StrokeSet {

 String get id; double get width; double get height; List<Stroke> get strokes; double? get baseline;
/// Create a copy of StrokeSet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StrokeSetCopyWith<StrokeSet> get copyWith => _$StrokeSetCopyWithImpl<StrokeSet>(this as StrokeSet, _$identity);

  /// Serializes this StrokeSet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StrokeSet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StrokeSet&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&const DeepCollectionEquality().equals(other.strokes, _this.strokes)&&(identical(other.baseline, _this.baseline) || other.baseline == _this.baseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StrokeSet;
  return Object.hash(runtimeType,_this.id,_this.width,_this.height,const DeepCollectionEquality().hash(_this.strokes),_this.baseline);
}

@override
String toString() {
  final _this = this as StrokeSet;
  return 'StrokeSet(id: ${_this.id}, width: ${_this.width}, height: ${_this.height}, strokes: ${_this.strokes}, baseline: ${_this.baseline})';
}


}

/// @nodoc
abstract mixin class $StrokeSetCopyWith<$Res>  {
  factory $StrokeSetCopyWith(StrokeSet value, $Res Function(StrokeSet) _then) = _$StrokeSetCopyWithImpl;
@useResult
$Res call({
 String id, double width, double height, List<Stroke> strokes, double? baseline
});




}
/// @nodoc
class _$StrokeSetCopyWithImpl<$Res>
    implements $StrokeSetCopyWith<$Res> {
  _$StrokeSetCopyWithImpl(this._self, this._then);

  final StrokeSet _self;
  final $Res Function(StrokeSet) _then;

/// Create a copy of StrokeSet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? width = null,Object? height = null,Object? strokes = null,Object? baseline = freezed,}) {
  return _then(StrokeSet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,strokes: null == strokes ? _self.strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<Stroke>,baseline: freezed == baseline ? _self.baseline : baseline // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [StrokeSet].
extension StrokeSetPatterns on StrokeSet {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StrokeSet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StrokeSet() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StrokeSet value)  $default,){
final _that = this;
switch (_that) {
case _StrokeSet():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StrokeSet value)?  $default,){
final _that = this;
switch (_that) {
case _StrokeSet() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  double width,  double height,  List<Stroke> strokes,  double? baseline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StrokeSet() when $default != null:
return $default(_that.id,_that.width,_that.height,_that.strokes,_that.baseline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  double width,  double height,  List<Stroke> strokes,  double? baseline)  $default,) {final _that = this;
switch (_that) {
case _StrokeSet():
return $default(_that.id,_that.width,_that.height,_that.strokes,_that.baseline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  double width,  double height,  List<Stroke> strokes,  double? baseline)?  $default,) {final _that = this;
switch (_that) {
case _StrokeSet() when $default != null:
return $default(_that.id,_that.width,_that.height,_that.strokes,_that.baseline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StrokeSet implements StrokeSet {
  const _StrokeSet({required this.id, required this.width, required this.height, required  List<Stroke> strokes, this.baseline}): _strokes = strokes;
  factory _StrokeSet.fromJson(Map<String, dynamic> json) => _$StrokeSetFromJson(json);

@override final  String id;
@override final  double width;
@override final  double height;
 final  List<Stroke> _strokes;
@override List<Stroke> get strokes {
  if (_strokes is EqualUnmodifiableListView) return _strokes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_strokes);
}

@override final  double? baseline;

/// Create a copy of StrokeSet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StrokeSetCopyWith<_StrokeSet> get copyWith => __$StrokeSetCopyWithImpl<_StrokeSet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StrokeSetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StrokeSet&&(identical(other.id, id) || other.id == id)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&const DeepCollectionEquality().equals(other.strokes, _strokes)&&(identical(other.baseline, baseline) || other.baseline == baseline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,width,height,const DeepCollectionEquality().hash(_strokes),baseline);
}

@override
String toString() {
    return 'StrokeSet(id: $id, width: $width, height: $height, strokes: $strokes, baseline: $baseline)';
}


}

/// @nodoc
abstract mixin class _$StrokeSetCopyWith<$Res> implements $StrokeSetCopyWith<$Res> {
  factory _$StrokeSetCopyWith(_StrokeSet value, $Res Function(_StrokeSet) _then) = __$StrokeSetCopyWithImpl;
@override @useResult
$Res call({
 String id, double width, double height, List<Stroke> strokes, double? baseline
});




}
/// @nodoc
class __$StrokeSetCopyWithImpl<$Res>
    implements _$StrokeSetCopyWith<$Res> {
  __$StrokeSetCopyWithImpl(this._self, this._then);

  final _StrokeSet _self;
  final $Res Function(_StrokeSet) _then;

/// Create a copy of StrokeSet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? width = null,Object? height = null,Object? strokes = null,Object? baseline = freezed,}) {
  return _then(_StrokeSet(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,strokes: null == strokes ? _self._strokes : strokes // ignore: cast_nullable_to_non_nullable
as List<Stroke>,baseline: freezed == baseline ? _self.baseline : baseline // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$Region {

 String get id; String get path; int? get targetColor; String? get label;
/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegionCopyWith<Region> get copyWith => _$RegionCopyWithImpl<Region>(this as Region, _$identity);

  /// Serializes this Region to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Region;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Region&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.targetColor, _this.targetColor) || other.targetColor == _this.targetColor)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Region;
  return Object.hash(runtimeType,_this.id,_this.path,_this.targetColor,_this.label);
}

@override
String toString() {
  final _this = this as Region;
  return 'Region(id: ${_this.id}, path: ${_this.path}, targetColor: ${_this.targetColor}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $RegionCopyWith<$Res>  {
  factory $RegionCopyWith(Region value, $Res Function(Region) _then) = _$RegionCopyWithImpl;
@useResult
$Res call({
 String id, String path, int? targetColor, String? label
});




}
/// @nodoc
class _$RegionCopyWithImpl<$Res>
    implements $RegionCopyWith<$Res> {
  _$RegionCopyWithImpl(this._self, this._then);

  final Region _self;
  final $Res Function(Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? path = null,Object? targetColor = freezed,Object? label = freezed,}) {
  return _then(Region(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,targetColor: freezed == targetColor ? _self.targetColor : targetColor // ignore: cast_nullable_to_non_nullable
as int?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Region].
extension RegionPatterns on Region {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Region value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Region value)  $default,){
final _that = this;
switch (_that) {
case _Region():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Region value)?  $default,){
final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String path,  int? targetColor,  String? label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.id,_that.path,_that.targetColor,_that.label);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String path,  int? targetColor,  String? label)  $default,) {final _that = this;
switch (_that) {
case _Region():
return $default(_that.id,_that.path,_that.targetColor,_that.label);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String path,  int? targetColor,  String? label)?  $default,) {final _that = this;
switch (_that) {
case _Region() when $default != null:
return $default(_that.id,_that.path,_that.targetColor,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Region implements Region {
  const _Region({required this.id, required this.path, this.targetColor, this.label});
  factory _Region.fromJson(Map<String, dynamic> json) => _$RegionFromJson(json);

@override final  String id;
@override final  String path;
@override final  int? targetColor;
@override final  String? label;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegionCopyWith<_Region> get copyWith => __$RegionCopyWithImpl<_Region>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Region&&(identical(other.id, id) || other.id == id)&&(identical(other.path, path) || other.path == path)&&(identical(other.targetColor, targetColor) || other.targetColor == targetColor)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,path,targetColor,label);
}

@override
String toString() {
    return 'Region(id: $id, path: $path, targetColor: $targetColor, label: $label)';
}


}

/// @nodoc
abstract mixin class _$RegionCopyWith<$Res> implements $RegionCopyWith<$Res> {
  factory _$RegionCopyWith(_Region value, $Res Function(_Region) _then) = __$RegionCopyWithImpl;
@override @useResult
$Res call({
 String id, String path, int? targetColor, String? label
});




}
/// @nodoc
class __$RegionCopyWithImpl<$Res>
    implements _$RegionCopyWith<$Res> {
  __$RegionCopyWithImpl(this._self, this._then);

  final _Region _self;
  final $Res Function(_Region) _then;

/// Create a copy of Region
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? path = null,Object? targetColor = freezed,Object? label = freezed,}) {
  return _then(_Region(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,targetColor: freezed == targetColor ? _self.targetColor : targetColor // ignore: cast_nullable_to_non_nullable
as int?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ColoringPage {

 String get id; String get theme; double get width; double get height; String get outlinePath; List<Region> get regions; List<String> get palette; String? get revealImage;
/// Create a copy of ColoringPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColoringPageCopyWith<ColoringPage> get copyWith => _$ColoringPageCopyWithImpl<ColoringPage>(this as ColoringPage, _$identity);

  /// Serializes this ColoringPage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ColoringPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColoringPage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.theme, _this.theme) || other.theme == _this.theme)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.outlinePath, _this.outlinePath) || other.outlinePath == _this.outlinePath)&&const DeepCollectionEquality().equals(other.regions, _this.regions)&&const DeepCollectionEquality().equals(other.palette, _this.palette)&&(identical(other.revealImage, _this.revealImage) || other.revealImage == _this.revealImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ColoringPage;
  return Object.hash(runtimeType,_this.id,_this.theme,_this.width,_this.height,_this.outlinePath,const DeepCollectionEquality().hash(_this.regions),const DeepCollectionEquality().hash(_this.palette),_this.revealImage);
}

@override
String toString() {
  final _this = this as ColoringPage;
  return 'ColoringPage(id: ${_this.id}, theme: ${_this.theme}, width: ${_this.width}, height: ${_this.height}, outlinePath: ${_this.outlinePath}, regions: ${_this.regions}, palette: ${_this.palette}, revealImage: ${_this.revealImage})';
}


}

/// @nodoc
abstract mixin class $ColoringPageCopyWith<$Res>  {
  factory $ColoringPageCopyWith(ColoringPage value, $Res Function(ColoringPage) _then) = _$ColoringPageCopyWithImpl;
@useResult
$Res call({
 String id, String theme, double width, double height, String outlinePath, List<Region> regions, List<String> palette, String? revealImage
});




}
/// @nodoc
class _$ColoringPageCopyWithImpl<$Res>
    implements $ColoringPageCopyWith<$Res> {
  _$ColoringPageCopyWithImpl(this._self, this._then);

  final ColoringPage _self;
  final $Res Function(ColoringPage) _then;

/// Create a copy of ColoringPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? theme = null,Object? width = null,Object? height = null,Object? outlinePath = null,Object? regions = null,Object? palette = null,Object? revealImage = freezed,}) {
  return _then(ColoringPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,outlinePath: null == outlinePath ? _self.outlinePath : outlinePath // ignore: cast_nullable_to_non_nullable
as String,regions: null == regions ? _self.regions : regions // ignore: cast_nullable_to_non_nullable
as List<Region>,palette: null == palette ? _self.palette : palette // ignore: cast_nullable_to_non_nullable
as List<String>,revealImage: freezed == revealImage ? _self.revealImage : revealImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ColoringPage].
extension ColoringPagePatterns on ColoringPage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColoringPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColoringPage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColoringPage value)  $default,){
final _that = this;
switch (_that) {
case _ColoringPage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColoringPage value)?  $default,){
final _that = this;
switch (_that) {
case _ColoringPage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String theme,  double width,  double height,  String outlinePath,  List<Region> regions,  List<String> palette,  String? revealImage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColoringPage() when $default != null:
return $default(_that.id,_that.theme,_that.width,_that.height,_that.outlinePath,_that.regions,_that.palette,_that.revealImage);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String theme,  double width,  double height,  String outlinePath,  List<Region> regions,  List<String> palette,  String? revealImage)  $default,) {final _that = this;
switch (_that) {
case _ColoringPage():
return $default(_that.id,_that.theme,_that.width,_that.height,_that.outlinePath,_that.regions,_that.palette,_that.revealImage);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String theme,  double width,  double height,  String outlinePath,  List<Region> regions,  List<String> palette,  String? revealImage)?  $default,) {final _that = this;
switch (_that) {
case _ColoringPage() when $default != null:
return $default(_that.id,_that.theme,_that.width,_that.height,_that.outlinePath,_that.regions,_that.palette,_that.revealImage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ColoringPage implements ColoringPage {
  const _ColoringPage({required this.id, required this.theme, required this.width, required this.height, required this.outlinePath, required  List<Region> regions, required  List<String> palette, this.revealImage}): _regions = regions,_palette = palette;
  factory _ColoringPage.fromJson(Map<String, dynamic> json) => _$ColoringPageFromJson(json);

@override final  String id;
@override final  String theme;
@override final  double width;
@override final  double height;
@override final  String outlinePath;
 final  List<Region> _regions;
@override List<Region> get regions {
  if (_regions is EqualUnmodifiableListView) return _regions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_regions);
}

 final  List<String> _palette;
@override List<String> get palette {
  if (_palette is EqualUnmodifiableListView) return _palette;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_palette);
}

@override final  String? revealImage;

/// Create a copy of ColoringPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColoringPageCopyWith<_ColoringPage> get copyWith => __$ColoringPageCopyWithImpl<_ColoringPage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ColoringPageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColoringPage&&(identical(other.id, id) || other.id == id)&&(identical(other.theme, theme) || other.theme == theme)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.outlinePath, outlinePath) || other.outlinePath == outlinePath)&&const DeepCollectionEquality().equals(other.regions, _regions)&&const DeepCollectionEquality().equals(other.palette, _palette)&&(identical(other.revealImage, revealImage) || other.revealImage == revealImage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,theme,width,height,outlinePath,const DeepCollectionEquality().hash(_regions),const DeepCollectionEquality().hash(_palette),revealImage);
}

@override
String toString() {
    return 'ColoringPage(id: $id, theme: $theme, width: $width, height: $height, outlinePath: $outlinePath, regions: $regions, palette: $palette, revealImage: $revealImage)';
}


}

/// @nodoc
abstract mixin class _$ColoringPageCopyWith<$Res> implements $ColoringPageCopyWith<$Res> {
  factory _$ColoringPageCopyWith(_ColoringPage value, $Res Function(_ColoringPage) _then) = __$ColoringPageCopyWithImpl;
@override @useResult
$Res call({
 String id, String theme, double width, double height, String outlinePath, List<Region> regions, List<String> palette, String? revealImage
});




}
/// @nodoc
class __$ColoringPageCopyWithImpl<$Res>
    implements _$ColoringPageCopyWith<$Res> {
  __$ColoringPageCopyWithImpl(this._self, this._then);

  final _ColoringPage _self;
  final $Res Function(_ColoringPage) _then;

/// Create a copy of ColoringPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? theme = null,Object? width = null,Object? height = null,Object? outlinePath = null,Object? regions = null,Object? palette = null,Object? revealImage = freezed,}) {
  return _then(_ColoringPage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,theme: null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,outlinePath: null == outlinePath ? _self.outlinePath : outlinePath // ignore: cast_nullable_to_non_nullable
as String,regions: null == regions ? _self._regions : regions // ignore: cast_nullable_to_non_nullable
as List<Region>,palette: null == palette ? _self._palette : palette // ignore: cast_nullable_to_non_nullable
as List<String>,revealImage: freezed == revealImage ? _self.revealImage : revealImage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
