// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pack_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PackInfo {

 String get id; String get type; int get version; String get minAppVersion; List<String> get fonts; List<String> get worlds;/// Shown in the Parent Zone pickers (`English`, `Latin (A-Z)`).
 String? get name;/// Voice packs: the locale whose strings they speak (`en`, `bn`).
 String? get locale;/// Voice packs: the language flutter_tts is set to (`en-US`).
 String? get ttsLanguage;/// Script packs: the alphabet whose letter cards they hold. A script
/// this version does not know reads as null (the pack is then ignored).
@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ScriptId? get script;
/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PackInfoCopyWith<PackInfo> get copyWith => _$PackInfoCopyWithImpl<PackInfo>(this as PackInfo, _$identity);

  /// Serializes this PackInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PackInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PackInfo&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.minAppVersion, _this.minAppVersion) || other.minAppVersion == _this.minAppVersion)&&const DeepCollectionEquality().equals(other.fonts, _this.fonts)&&const DeepCollectionEquality().equals(other.worlds, _this.worlds)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.ttsLanguage, _this.ttsLanguage) || other.ttsLanguage == _this.ttsLanguage)&&(identical(other.script, _this.script) || other.script == _this.script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PackInfo;
  return Object.hash(runtimeType,_this.id,_this.type,_this.version,_this.minAppVersion,const DeepCollectionEquality().hash(_this.fonts),const DeepCollectionEquality().hash(_this.worlds),_this.name,_this.locale,_this.ttsLanguage,_this.script);
}

@override
String toString() {
  final _this = this as PackInfo;
  return 'PackInfo(id: ${_this.id}, type: ${_this.type}, version: ${_this.version}, minAppVersion: ${_this.minAppVersion}, fonts: ${_this.fonts}, worlds: ${_this.worlds}, name: ${_this.name}, locale: ${_this.locale}, ttsLanguage: ${_this.ttsLanguage}, script: ${_this.script})';
}


}

/// @nodoc
abstract mixin class $PackInfoCopyWith<$Res>  {
  factory $PackInfoCopyWith(PackInfo value, $Res Function(PackInfo) _then) = _$PackInfoCopyWithImpl;
@useResult
$Res call({
 String id, String type, int version, String minAppVersion, List<String> fonts, List<String> worlds, String? name, String? locale, String? ttsLanguage,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ScriptId? script
});




}
/// @nodoc
class _$PackInfoCopyWithImpl<$Res>
    implements $PackInfoCopyWith<$Res> {
  _$PackInfoCopyWithImpl(this._self, this._then);

  final PackInfo _self;
  final $Res Function(PackInfo) _then;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? version = null,Object? minAppVersion = null,Object? fonts = null,Object? worlds = null,Object? name = freezed,Object? locale = freezed,Object? ttsLanguage = freezed,Object? script = freezed,}) {
  return _then(PackInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,fonts: null == fonts ? _self.fonts : fonts // ignore: cast_nullable_to_non_nullable
as List<String>,worlds: null == worlds ? _self.worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<String>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,ttsLanguage: freezed == ttsLanguage ? _self.ttsLanguage : ttsLanguage // ignore: cast_nullable_to_non_nullable
as String?,script: freezed == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as ScriptId?,
  ));
}

}


/// Adds pattern-matching-related methods to [PackInfo].
extension PackInfoPatterns on PackInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PackInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PackInfo value)  $default,){
final _that = this;
switch (_that) {
case _PackInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PackInfo value)?  $default,){
final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String type,  int version,  String minAppVersion,  List<String> fonts,  List<String> worlds,  String? name,  String? locale,  String? ttsLanguage, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ScriptId? script)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
return $default(_that.id,_that.type,_that.version,_that.minAppVersion,_that.fonts,_that.worlds,_that.name,_that.locale,_that.ttsLanguage,_that.script);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String type,  int version,  String minAppVersion,  List<String> fonts,  List<String> worlds,  String? name,  String? locale,  String? ttsLanguage, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ScriptId? script)  $default,) {final _that = this;
switch (_that) {
case _PackInfo():
return $default(_that.id,_that.type,_that.version,_that.minAppVersion,_that.fonts,_that.worlds,_that.name,_that.locale,_that.ttsLanguage,_that.script);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String type,  int version,  String minAppVersion,  List<String> fonts,  List<String> worlds,  String? name,  String? locale,  String? ttsLanguage, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)  ScriptId? script)?  $default,) {final _that = this;
switch (_that) {
case _PackInfo() when $default != null:
return $default(_that.id,_that.type,_that.version,_that.minAppVersion,_that.fonts,_that.worlds,_that.name,_that.locale,_that.ttsLanguage,_that.script);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PackInfo extends PackInfo {
  const _PackInfo({required this.id, required this.type, required this.version, this.minAppVersion = '1.0.0',  List<String> fonts = const [],  List<String> worlds = const [], this.name, this.locale, this.ttsLanguage, @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) this.script}): _fonts = fonts,_worlds = worlds,super._();
  factory _PackInfo.fromJson(Map<String, dynamic> json) => _$PackInfoFromJson(json);

@override final  String id;
@override final  String type;
@override final  int version;
@override@JsonKey() final  String minAppVersion;
 final  List<String> _fonts;
@override@JsonKey() List<String> get fonts {
  if (_fonts is EqualUnmodifiableListView) return _fonts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fonts);
}

 final  List<String> _worlds;
@override@JsonKey() List<String> get worlds {
  if (_worlds is EqualUnmodifiableListView) return _worlds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_worlds);
}

/// Shown in the Parent Zone pickers (`English`, `Latin (A-Z)`).
@override final  String? name;
/// Voice packs: the locale whose strings they speak (`en`, `bn`).
@override final  String? locale;
/// Voice packs: the language flutter_tts is set to (`en-US`).
@override final  String? ttsLanguage;
/// Script packs: the alphabet whose letter cards they hold. A script
/// this version does not know reads as null (the pack is then ignored).
@override@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) final  ScriptId? script;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PackInfoCopyWith<_PackInfo> get copyWith => __$PackInfoCopyWithImpl<_PackInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PackInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PackInfo&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.version, version) || other.version == version)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion)&&const DeepCollectionEquality().equals(other.fonts, _fonts)&&const DeepCollectionEquality().equals(other.worlds, _worlds)&&(identical(other.name, name) || other.name == name)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.ttsLanguage, ttsLanguage) || other.ttsLanguage == ttsLanguage)&&(identical(other.script, script) || other.script == script));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,version,minAppVersion,const DeepCollectionEquality().hash(_fonts),const DeepCollectionEquality().hash(_worlds),name,locale,ttsLanguage,script);
}

@override
String toString() {
    return 'PackInfo(id: $id, type: $type, version: $version, minAppVersion: $minAppVersion, fonts: $fonts, worlds: $worlds, name: $name, locale: $locale, ttsLanguage: $ttsLanguage, script: $script)';
}


}

/// @nodoc
abstract mixin class _$PackInfoCopyWith<$Res> implements $PackInfoCopyWith<$Res> {
  factory _$PackInfoCopyWith(_PackInfo value, $Res Function(_PackInfo) _then) = __$PackInfoCopyWithImpl;
@override @useResult
$Res call({
 String id, String type, int version, String minAppVersion, List<String> fonts, List<String> worlds, String? name, String? locale, String? ttsLanguage,@JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue) ScriptId? script
});




}
/// @nodoc
class __$PackInfoCopyWithImpl<$Res>
    implements _$PackInfoCopyWith<$Res> {
  __$PackInfoCopyWithImpl(this._self, this._then);

  final _PackInfo _self;
  final $Res Function(_PackInfo) _then;

/// Create a copy of PackInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? version = null,Object? minAppVersion = null,Object? fonts = null,Object? worlds = null,Object? name = freezed,Object? locale = freezed,Object? ttsLanguage = freezed,Object? script = freezed,}) {
  return _then(_PackInfo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,fonts: null == fonts ? _self._fonts : fonts // ignore: cast_nullable_to_non_nullable
as List<String>,worlds: null == worlds ? _self._worlds : worlds // ignore: cast_nullable_to_non_nullable
as List<String>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,ttsLanguage: freezed == ttsLanguage ? _self.ttsLanguage : ttsLanguage // ignore: cast_nullable_to_non_nullable
as String?,script: freezed == script ? _self.script : script // ignore: cast_nullable_to_non_nullable
as ScriptId?,
  ));
}


}

// dart format on
