// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProfileSettings {

 String get voiceLocale; List<ScriptId> get alphabetPacks; bool get nativeDigits; bool get voiceOn; double get musicVolume; double get sfxVolume; bool get leftHanded; bool get upperFirst; bool get unlockAll; AgeBand? get difficultyOverride; int get dailyLimitMin;@JsonKey(unknownEnumValue: BrushType.crayon) BrushType get traceBrush; bool get reduceMotion;
/// Create a copy of ProfileSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileSettingsCopyWith<ProfileSettings> get copyWith => _$ProfileSettingsCopyWithImpl<ProfileSettings>(this as ProfileSettings, _$identity);

  /// Serializes this ProfileSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileSettings&&(identical(other.voiceLocale, _this.voiceLocale) || other.voiceLocale == _this.voiceLocale)&&const DeepCollectionEquality().equals(other.alphabetPacks, _this.alphabetPacks)&&(identical(other.nativeDigits, _this.nativeDigits) || other.nativeDigits == _this.nativeDigits)&&(identical(other.voiceOn, _this.voiceOn) || other.voiceOn == _this.voiceOn)&&(identical(other.musicVolume, _this.musicVolume) || other.musicVolume == _this.musicVolume)&&(identical(other.sfxVolume, _this.sfxVolume) || other.sfxVolume == _this.sfxVolume)&&(identical(other.leftHanded, _this.leftHanded) || other.leftHanded == _this.leftHanded)&&(identical(other.upperFirst, _this.upperFirst) || other.upperFirst == _this.upperFirst)&&(identical(other.unlockAll, _this.unlockAll) || other.unlockAll == _this.unlockAll)&&(identical(other.difficultyOverride, _this.difficultyOverride) || other.difficultyOverride == _this.difficultyOverride)&&(identical(other.dailyLimitMin, _this.dailyLimitMin) || other.dailyLimitMin == _this.dailyLimitMin)&&(identical(other.traceBrush, _this.traceBrush) || other.traceBrush == _this.traceBrush)&&(identical(other.reduceMotion, _this.reduceMotion) || other.reduceMotion == _this.reduceMotion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileSettings;
  return Object.hash(runtimeType,_this.voiceLocale,const DeepCollectionEquality().hash(_this.alphabetPacks),_this.nativeDigits,_this.voiceOn,_this.musicVolume,_this.sfxVolume,_this.leftHanded,_this.upperFirst,_this.unlockAll,_this.difficultyOverride,_this.dailyLimitMin,_this.traceBrush,_this.reduceMotion);
}

@override
String toString() {
  final _this = this as ProfileSettings;
  return 'ProfileSettings(voiceLocale: ${_this.voiceLocale}, alphabetPacks: ${_this.alphabetPacks}, nativeDigits: ${_this.nativeDigits}, voiceOn: ${_this.voiceOn}, musicVolume: ${_this.musicVolume}, sfxVolume: ${_this.sfxVolume}, leftHanded: ${_this.leftHanded}, upperFirst: ${_this.upperFirst}, unlockAll: ${_this.unlockAll}, difficultyOverride: ${_this.difficultyOverride}, dailyLimitMin: ${_this.dailyLimitMin}, traceBrush: ${_this.traceBrush}, reduceMotion: ${_this.reduceMotion})';
}


}

/// @nodoc
abstract mixin class $ProfileSettingsCopyWith<$Res>  {
  factory $ProfileSettingsCopyWith(ProfileSettings value, $Res Function(ProfileSettings) _then) = _$ProfileSettingsCopyWithImpl;
@useResult
$Res call({
 String voiceLocale, List<ScriptId> alphabetPacks, bool nativeDigits, bool voiceOn, double musicVolume, double sfxVolume, bool leftHanded, bool upperFirst, bool unlockAll, AgeBand? difficultyOverride, int dailyLimitMin,@JsonKey(unknownEnumValue: BrushType.crayon) BrushType traceBrush, bool reduceMotion
});




}
/// @nodoc
class _$ProfileSettingsCopyWithImpl<$Res>
    implements $ProfileSettingsCopyWith<$Res> {
  _$ProfileSettingsCopyWithImpl(this._self, this._then);

  final ProfileSettings _self;
  final $Res Function(ProfileSettings) _then;

/// Create a copy of ProfileSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? voiceLocale = null,Object? alphabetPacks = null,Object? nativeDigits = null,Object? voiceOn = null,Object? musicVolume = null,Object? sfxVolume = null,Object? leftHanded = null,Object? upperFirst = null,Object? unlockAll = null,Object? difficultyOverride = freezed,Object? dailyLimitMin = null,Object? traceBrush = null,Object? reduceMotion = null,}) {
  return _then(ProfileSettings(
voiceLocale: null == voiceLocale ? _self.voiceLocale : voiceLocale // ignore: cast_nullable_to_non_nullable
as String,alphabetPacks: null == alphabetPacks ? _self.alphabetPacks : alphabetPacks // ignore: cast_nullable_to_non_nullable
as List<ScriptId>,nativeDigits: null == nativeDigits ? _self.nativeDigits : nativeDigits // ignore: cast_nullable_to_non_nullable
as bool,voiceOn: null == voiceOn ? _self.voiceOn : voiceOn // ignore: cast_nullable_to_non_nullable
as bool,musicVolume: null == musicVolume ? _self.musicVolume : musicVolume // ignore: cast_nullable_to_non_nullable
as double,sfxVolume: null == sfxVolume ? _self.sfxVolume : sfxVolume // ignore: cast_nullable_to_non_nullable
as double,leftHanded: null == leftHanded ? _self.leftHanded : leftHanded // ignore: cast_nullable_to_non_nullable
as bool,upperFirst: null == upperFirst ? _self.upperFirst : upperFirst // ignore: cast_nullable_to_non_nullable
as bool,unlockAll: null == unlockAll ? _self.unlockAll : unlockAll // ignore: cast_nullable_to_non_nullable
as bool,difficultyOverride: freezed == difficultyOverride ? _self.difficultyOverride : difficultyOverride // ignore: cast_nullable_to_non_nullable
as AgeBand?,dailyLimitMin: null == dailyLimitMin ? _self.dailyLimitMin : dailyLimitMin // ignore: cast_nullable_to_non_nullable
as int,traceBrush: null == traceBrush ? _self.traceBrush : traceBrush // ignore: cast_nullable_to_non_nullable
as BrushType,reduceMotion: null == reduceMotion ? _self.reduceMotion : reduceMotion // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileSettings].
extension ProfileSettingsPatterns on ProfileSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileSettings value)  $default,){
final _that = this;
switch (_that) {
case _ProfileSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileSettings value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String voiceLocale,  List<ScriptId> alphabetPacks,  bool nativeDigits,  bool voiceOn,  double musicVolume,  double sfxVolume,  bool leftHanded,  bool upperFirst,  bool unlockAll,  AgeBand? difficultyOverride,  int dailyLimitMin, @JsonKey(unknownEnumValue: BrushType.crayon)  BrushType traceBrush,  bool reduceMotion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileSettings() when $default != null:
return $default(_that.voiceLocale,_that.alphabetPacks,_that.nativeDigits,_that.voiceOn,_that.musicVolume,_that.sfxVolume,_that.leftHanded,_that.upperFirst,_that.unlockAll,_that.difficultyOverride,_that.dailyLimitMin,_that.traceBrush,_that.reduceMotion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String voiceLocale,  List<ScriptId> alphabetPacks,  bool nativeDigits,  bool voiceOn,  double musicVolume,  double sfxVolume,  bool leftHanded,  bool upperFirst,  bool unlockAll,  AgeBand? difficultyOverride,  int dailyLimitMin, @JsonKey(unknownEnumValue: BrushType.crayon)  BrushType traceBrush,  bool reduceMotion)  $default,) {final _that = this;
switch (_that) {
case _ProfileSettings():
return $default(_that.voiceLocale,_that.alphabetPacks,_that.nativeDigits,_that.voiceOn,_that.musicVolume,_that.sfxVolume,_that.leftHanded,_that.upperFirst,_that.unlockAll,_that.difficultyOverride,_that.dailyLimitMin,_that.traceBrush,_that.reduceMotion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String voiceLocale,  List<ScriptId> alphabetPacks,  bool nativeDigits,  bool voiceOn,  double musicVolume,  double sfxVolume,  bool leftHanded,  bool upperFirst,  bool unlockAll,  AgeBand? difficultyOverride,  int dailyLimitMin, @JsonKey(unknownEnumValue: BrushType.crayon)  BrushType traceBrush,  bool reduceMotion)?  $default,) {final _that = this;
switch (_that) {
case _ProfileSettings() when $default != null:
return $default(_that.voiceLocale,_that.alphabetPacks,_that.nativeDigits,_that.voiceOn,_that.musicVolume,_that.sfxVolume,_that.leftHanded,_that.upperFirst,_that.unlockAll,_that.difficultyOverride,_that.dailyLimitMin,_that.traceBrush,_that.reduceMotion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileSettings implements ProfileSettings {
  const _ProfileSettings({this.voiceLocale = 'en',  List<ScriptId> alphabetPacks = const [ScriptId.latin], this.nativeDigits = false, this.voiceOn = true, this.musicVolume = 0.6, this.sfxVolume = 1.0, this.leftHanded = false, this.upperFirst = true, this.unlockAll = false, this.difficultyOverride, this.dailyLimitMin = 0, @JsonKey(unknownEnumValue: BrushType.crayon) this.traceBrush = BrushType.crayon, this.reduceMotion = false}): _alphabetPacks = alphabetPacks;
  factory _ProfileSettings.fromJson(Map<String, dynamic> json) => _$ProfileSettingsFromJson(json);

@override@JsonKey() final  String voiceLocale;
 final  List<ScriptId> _alphabetPacks;
@override@JsonKey() List<ScriptId> get alphabetPacks {
  if (_alphabetPacks is EqualUnmodifiableListView) return _alphabetPacks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alphabetPacks);
}

@override@JsonKey() final  bool nativeDigits;
@override@JsonKey() final  bool voiceOn;
@override@JsonKey() final  double musicVolume;
@override@JsonKey() final  double sfxVolume;
@override@JsonKey() final  bool leftHanded;
@override@JsonKey() final  bool upperFirst;
@override@JsonKey() final  bool unlockAll;
@override final  AgeBand? difficultyOverride;
@override@JsonKey() final  int dailyLimitMin;
@override@JsonKey(unknownEnumValue: BrushType.crayon) final  BrushType traceBrush;
@override@JsonKey() final  bool reduceMotion;

/// Create a copy of ProfileSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileSettingsCopyWith<_ProfileSettings> get copyWith => __$ProfileSettingsCopyWithImpl<_ProfileSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileSettings&&(identical(other.voiceLocale, voiceLocale) || other.voiceLocale == voiceLocale)&&const DeepCollectionEquality().equals(other.alphabetPacks, _alphabetPacks)&&(identical(other.nativeDigits, nativeDigits) || other.nativeDigits == nativeDigits)&&(identical(other.voiceOn, voiceOn) || other.voiceOn == voiceOn)&&(identical(other.musicVolume, musicVolume) || other.musicVolume == musicVolume)&&(identical(other.sfxVolume, sfxVolume) || other.sfxVolume == sfxVolume)&&(identical(other.leftHanded, leftHanded) || other.leftHanded == leftHanded)&&(identical(other.upperFirst, upperFirst) || other.upperFirst == upperFirst)&&(identical(other.unlockAll, unlockAll) || other.unlockAll == unlockAll)&&(identical(other.difficultyOverride, difficultyOverride) || other.difficultyOverride == difficultyOverride)&&(identical(other.dailyLimitMin, dailyLimitMin) || other.dailyLimitMin == dailyLimitMin)&&(identical(other.traceBrush, traceBrush) || other.traceBrush == traceBrush)&&(identical(other.reduceMotion, reduceMotion) || other.reduceMotion == reduceMotion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,voiceLocale,const DeepCollectionEquality().hash(_alphabetPacks),nativeDigits,voiceOn,musicVolume,sfxVolume,leftHanded,upperFirst,unlockAll,difficultyOverride,dailyLimitMin,traceBrush,reduceMotion);
}

@override
String toString() {
    return 'ProfileSettings(voiceLocale: $voiceLocale, alphabetPacks: $alphabetPacks, nativeDigits: $nativeDigits, voiceOn: $voiceOn, musicVolume: $musicVolume, sfxVolume: $sfxVolume, leftHanded: $leftHanded, upperFirst: $upperFirst, unlockAll: $unlockAll, difficultyOverride: $difficultyOverride, dailyLimitMin: $dailyLimitMin, traceBrush: $traceBrush, reduceMotion: $reduceMotion)';
}


}

/// @nodoc
abstract mixin class _$ProfileSettingsCopyWith<$Res> implements $ProfileSettingsCopyWith<$Res> {
  factory _$ProfileSettingsCopyWith(_ProfileSettings value, $Res Function(_ProfileSettings) _then) = __$ProfileSettingsCopyWithImpl;
@override @useResult
$Res call({
 String voiceLocale, List<ScriptId> alphabetPacks, bool nativeDigits, bool voiceOn, double musicVolume, double sfxVolume, bool leftHanded, bool upperFirst, bool unlockAll, AgeBand? difficultyOverride, int dailyLimitMin,@JsonKey(unknownEnumValue: BrushType.crayon) BrushType traceBrush, bool reduceMotion
});




}
/// @nodoc
class __$ProfileSettingsCopyWithImpl<$Res>
    implements _$ProfileSettingsCopyWith<$Res> {
  __$ProfileSettingsCopyWithImpl(this._self, this._then);

  final _ProfileSettings _self;
  final $Res Function(_ProfileSettings) _then;

/// Create a copy of ProfileSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? voiceLocale = null,Object? alphabetPacks = null,Object? nativeDigits = null,Object? voiceOn = null,Object? musicVolume = null,Object? sfxVolume = null,Object? leftHanded = null,Object? upperFirst = null,Object? unlockAll = null,Object? difficultyOverride = freezed,Object? dailyLimitMin = null,Object? traceBrush = null,Object? reduceMotion = null,}) {
  return _then(_ProfileSettings(
voiceLocale: null == voiceLocale ? _self.voiceLocale : voiceLocale // ignore: cast_nullable_to_non_nullable
as String,alphabetPacks: null == alphabetPacks ? _self._alphabetPacks : alphabetPacks // ignore: cast_nullable_to_non_nullable
as List<ScriptId>,nativeDigits: null == nativeDigits ? _self.nativeDigits : nativeDigits // ignore: cast_nullable_to_non_nullable
as bool,voiceOn: null == voiceOn ? _self.voiceOn : voiceOn // ignore: cast_nullable_to_non_nullable
as bool,musicVolume: null == musicVolume ? _self.musicVolume : musicVolume // ignore: cast_nullable_to_non_nullable
as double,sfxVolume: null == sfxVolume ? _self.sfxVolume : sfxVolume // ignore: cast_nullable_to_non_nullable
as double,leftHanded: null == leftHanded ? _self.leftHanded : leftHanded // ignore: cast_nullable_to_non_nullable
as bool,upperFirst: null == upperFirst ? _self.upperFirst : upperFirst // ignore: cast_nullable_to_non_nullable
as bool,unlockAll: null == unlockAll ? _self.unlockAll : unlockAll // ignore: cast_nullable_to_non_nullable
as bool,difficultyOverride: freezed == difficultyOverride ? _self.difficultyOverride : difficultyOverride // ignore: cast_nullable_to_non_nullable
as AgeBand?,dailyLimitMin: null == dailyLimitMin ? _self.dailyLimitMin : dailyLimitMin // ignore: cast_nullable_to_non_nullable
as int,traceBrush: null == traceBrush ? _self.traceBrush : traceBrush // ignore: cast_nullable_to_non_nullable
as BrushType,reduceMotion: null == reduceMotion ? _self.reduceMotion : reduceMotion // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ChildProfile {

 String get id; String get nickname; String get avatar; AgeBand get ageBand; DateTime get createdAt; ProfileSettings get settings;
/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChildProfileCopyWith<ChildProfile> get copyWith => _$ChildProfileCopyWithImpl<ChildProfile>(this as ChildProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChildProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChildProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nickname, _this.nickname) || other.nickname == _this.nickname)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.ageBand, _this.ageBand) || other.ageBand == _this.ageBand)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.settings, _this.settings) || other.settings == _this.settings));
}


@override
int get hashCode {
  final _this = this as ChildProfile;
  return Object.hash(runtimeType,_this.id,_this.nickname,_this.avatar,_this.ageBand,_this.createdAt,_this.settings);
}

@override
String toString() {
  final _this = this as ChildProfile;
  return 'ChildProfile(id: ${_this.id}, nickname: ${_this.nickname}, avatar: ${_this.avatar}, ageBand: ${_this.ageBand}, createdAt: ${_this.createdAt}, settings: ${_this.settings})';
}


}

/// @nodoc
abstract mixin class $ChildProfileCopyWith<$Res>  {
  factory $ChildProfileCopyWith(ChildProfile value, $Res Function(ChildProfile) _then) = _$ChildProfileCopyWithImpl;
@useResult
$Res call({
 String id, String nickname, String avatar, AgeBand ageBand, DateTime createdAt, ProfileSettings settings
});


$ProfileSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class _$ChildProfileCopyWithImpl<$Res>
    implements $ChildProfileCopyWith<$Res> {
  _$ChildProfileCopyWithImpl(this._self, this._then);

  final ChildProfile _self;
  final $Res Function(ChildProfile) _then;

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nickname = null,Object? avatar = null,Object? ageBand = null,Object? createdAt = null,Object? settings = null,}) {
  return _then(ChildProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,avatar: null == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String,ageBand: null == ageBand ? _self.ageBand : ageBand // ignore: cast_nullable_to_non_nullable
as AgeBand,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ProfileSettings,
  ));
}
/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSettingsCopyWith<$Res> get settings {
  
  return $ProfileSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChildProfile].
extension ChildProfilePatterns on ChildProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChildProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChildProfile value)  $default,){
final _that = this;
switch (_that) {
case _ChildProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChildProfile value)?  $default,){
final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String nickname,  String avatar,  AgeBand ageBand,  DateTime createdAt,  ProfileSettings settings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
return $default(_that.id,_that.nickname,_that.avatar,_that.ageBand,_that.createdAt,_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String nickname,  String avatar,  AgeBand ageBand,  DateTime createdAt,  ProfileSettings settings)  $default,) {final _that = this;
switch (_that) {
case _ChildProfile():
return $default(_that.id,_that.nickname,_that.avatar,_that.ageBand,_that.createdAt,_that.settings);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String nickname,  String avatar,  AgeBand ageBand,  DateTime createdAt,  ProfileSettings settings)?  $default,) {final _that = this;
switch (_that) {
case _ChildProfile() when $default != null:
return $default(_that.id,_that.nickname,_that.avatar,_that.ageBand,_that.createdAt,_that.settings);case _:
  return null;

}
}

}

/// @nodoc


class _ChildProfile implements ChildProfile {
  const _ChildProfile({required this.id, required this.nickname, required this.avatar, required this.ageBand, required this.createdAt, this.settings = const ProfileSettings()});
  

@override final  String id;
@override final  String nickname;
@override final  String avatar;
@override final  AgeBand ageBand;
@override final  DateTime createdAt;
@override@JsonKey() final  ProfileSettings settings;

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChildProfileCopyWith<_ChildProfile> get copyWith => __$ChildProfileCopyWithImpl<_ChildProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChildProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.nickname, nickname) || other.nickname == nickname)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.ageBand, ageBand) || other.ageBand == ageBand)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.settings, settings) || other.settings == settings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,nickname,avatar,ageBand,createdAt,settings);
}

@override
String toString() {
    return 'ChildProfile(id: $id, nickname: $nickname, avatar: $avatar, ageBand: $ageBand, createdAt: $createdAt, settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$ChildProfileCopyWith<$Res> implements $ChildProfileCopyWith<$Res> {
  factory _$ChildProfileCopyWith(_ChildProfile value, $Res Function(_ChildProfile) _then) = __$ChildProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String nickname, String avatar, AgeBand ageBand, DateTime createdAt, ProfileSettings settings
});


@override $ProfileSettingsCopyWith<$Res> get settings;

}
/// @nodoc
class __$ChildProfileCopyWithImpl<$Res>
    implements _$ChildProfileCopyWith<$Res> {
  __$ChildProfileCopyWithImpl(this._self, this._then);

  final _ChildProfile _self;
  final $Res Function(_ChildProfile) _then;

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nickname = null,Object? avatar = null,Object? ageBand = null,Object? createdAt = null,Object? settings = null,}) {
  return _then(_ChildProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nickname: null == nickname ? _self.nickname : nickname // ignore: cast_nullable_to_non_nullable
as String,avatar: null == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String,ageBand: null == ageBand ? _self.ageBand : ageBand // ignore: cast_nullable_to_non_nullable
as AgeBand,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,settings: null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as ProfileSettings,
  ));
}

/// Create a copy of ChildProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileSettingsCopyWith<$Res> get settings {
  
  return $ProfileSettingsCopyWith<$Res>(_self.settings, (value) {
    return _then(_self.copyWith(settings: value));
  });
}
}

/// @nodoc
mixin _$ActivityResult {

 String get id; String get profileId; ActivityType get activity; int get stars; int get durationSec; DateTime get playedAt; String? get cardId; StepType? get step; String? get gameId; double? get accuracy;
/// Create a copy of ActivityResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityResultCopyWith<ActivityResult> get copyWith => _$ActivityResultCopyWithImpl<ActivityResult>(this as ActivityResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ActivityResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityResult&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.durationSec, _this.durationSec) || other.durationSec == _this.durationSec)&&(identical(other.playedAt, _this.playedAt) || other.playedAt == _this.playedAt)&&(identical(other.cardId, _this.cardId) || other.cardId == _this.cardId)&&(identical(other.step, _this.step) || other.step == _this.step)&&(identical(other.gameId, _this.gameId) || other.gameId == _this.gameId)&&(identical(other.accuracy, _this.accuracy) || other.accuracy == _this.accuracy));
}


@override
int get hashCode {
  final _this = this as ActivityResult;
  return Object.hash(runtimeType,_this.id,_this.profileId,_this.activity,_this.stars,_this.durationSec,_this.playedAt,_this.cardId,_this.step,_this.gameId,_this.accuracy);
}

@override
String toString() {
  final _this = this as ActivityResult;
  return 'ActivityResult(id: ${_this.id}, profileId: ${_this.profileId}, activity: ${_this.activity}, stars: ${_this.stars}, durationSec: ${_this.durationSec}, playedAt: ${_this.playedAt}, cardId: ${_this.cardId}, step: ${_this.step}, gameId: ${_this.gameId}, accuracy: ${_this.accuracy})';
}


}

/// @nodoc
abstract mixin class $ActivityResultCopyWith<$Res>  {
  factory $ActivityResultCopyWith(ActivityResult value, $Res Function(ActivityResult) _then) = _$ActivityResultCopyWithImpl;
@useResult
$Res call({
 String id, String profileId, ActivityType activity, int stars, int durationSec, DateTime playedAt, String? cardId, StepType? step, String? gameId, double? accuracy
});




}
/// @nodoc
class _$ActivityResultCopyWithImpl<$Res>
    implements $ActivityResultCopyWith<$Res> {
  _$ActivityResultCopyWithImpl(this._self, this._then);

  final ActivityResult _self;
  final $Res Function(ActivityResult) _then;

/// Create a copy of ActivityResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? activity = null,Object? stars = null,Object? durationSec = null,Object? playedAt = null,Object? cardId = freezed,Object? step = freezed,Object? gameId = freezed,Object? accuracy = freezed,}) {
  return _then(ActivityResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as ActivityType,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,durationSec: null == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,cardId: freezed == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as String?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as StepType?,gameId: freezed == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String?,accuracy: freezed == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityResult].
extension ActivityResultPatterns on ActivityResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityResult value)  $default,){
final _that = this;
switch (_that) {
case _ActivityResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityResult value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String profileId,  ActivityType activity,  int stars,  int durationSec,  DateTime playedAt,  String? cardId,  StepType? step,  String? gameId,  double? accuracy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityResult() when $default != null:
return $default(_that.id,_that.profileId,_that.activity,_that.stars,_that.durationSec,_that.playedAt,_that.cardId,_that.step,_that.gameId,_that.accuracy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String profileId,  ActivityType activity,  int stars,  int durationSec,  DateTime playedAt,  String? cardId,  StepType? step,  String? gameId,  double? accuracy)  $default,) {final _that = this;
switch (_that) {
case _ActivityResult():
return $default(_that.id,_that.profileId,_that.activity,_that.stars,_that.durationSec,_that.playedAt,_that.cardId,_that.step,_that.gameId,_that.accuracy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String profileId,  ActivityType activity,  int stars,  int durationSec,  DateTime playedAt,  String? cardId,  StepType? step,  String? gameId,  double? accuracy)?  $default,) {final _that = this;
switch (_that) {
case _ActivityResult() when $default != null:
return $default(_that.id,_that.profileId,_that.activity,_that.stars,_that.durationSec,_that.playedAt,_that.cardId,_that.step,_that.gameId,_that.accuracy);case _:
  return null;

}
}

}

/// @nodoc


class _ActivityResult implements ActivityResult {
  const _ActivityResult({required this.id, required this.profileId, required this.activity, required this.stars, required this.durationSec, required this.playedAt, this.cardId, this.step, this.gameId, this.accuracy});
  

@override final  String id;
@override final  String profileId;
@override final  ActivityType activity;
@override final  int stars;
@override final  int durationSec;
@override final  DateTime playedAt;
@override final  String? cardId;
@override final  StepType? step;
@override final  String? gameId;
@override final  double? accuracy;

/// Create a copy of ActivityResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityResultCopyWith<_ActivityResult> get copyWith => __$ActivityResultCopyWithImpl<_ActivityResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityResult&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.durationSec, durationSec) || other.durationSec == durationSec)&&(identical(other.playedAt, playedAt) || other.playedAt == playedAt)&&(identical(other.cardId, cardId) || other.cardId == cardId)&&(identical(other.step, step) || other.step == step)&&(identical(other.gameId, gameId) || other.gameId == gameId)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,profileId,activity,stars,durationSec,playedAt,cardId,step,gameId,accuracy);
}

@override
String toString() {
    return 'ActivityResult(id: $id, profileId: $profileId, activity: $activity, stars: $stars, durationSec: $durationSec, playedAt: $playedAt, cardId: $cardId, step: $step, gameId: $gameId, accuracy: $accuracy)';
}


}

/// @nodoc
abstract mixin class _$ActivityResultCopyWith<$Res> implements $ActivityResultCopyWith<$Res> {
  factory _$ActivityResultCopyWith(_ActivityResult value, $Res Function(_ActivityResult) _then) = __$ActivityResultCopyWithImpl;
@override @useResult
$Res call({
 String id, String profileId, ActivityType activity, int stars, int durationSec, DateTime playedAt, String? cardId, StepType? step, String? gameId, double? accuracy
});




}
/// @nodoc
class __$ActivityResultCopyWithImpl<$Res>
    implements _$ActivityResultCopyWith<$Res> {
  __$ActivityResultCopyWithImpl(this._self, this._then);

  final _ActivityResult _self;
  final $Res Function(_ActivityResult) _then;

/// Create a copy of ActivityResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? activity = null,Object? stars = null,Object? durationSec = null,Object? playedAt = null,Object? cardId = freezed,Object? step = freezed,Object? gameId = freezed,Object? accuracy = freezed,}) {
  return _then(_ActivityResult(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as ActivityType,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,durationSec: null == durationSec ? _self.durationSec : durationSec // ignore: cast_nullable_to_non_nullable
as int,playedAt: null == playedAt ? _self.playedAt : playedAt // ignore: cast_nullable_to_non_nullable
as DateTime,cardId: freezed == cardId ? _self.cardId : cardId // ignore: cast_nullable_to_non_nullable
as String?,step: freezed == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as StepType?,gameId: freezed == gameId ? _self.gameId : gameId // ignore: cast_nullable_to_non_nullable
as String?,accuracy: freezed == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$RewardState {

 String get profileId; int get totalStars; int get spendableStars; Set<String> get stickers; Set<String> get wardrobe; String? get equippedHat; DateTime? get lastDailyGift;
/// Create a copy of RewardState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RewardStateCopyWith<RewardState> get copyWith => _$RewardStateCopyWithImpl<RewardState>(this as RewardState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RewardState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RewardState&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.totalStars, _this.totalStars) || other.totalStars == _this.totalStars)&&(identical(other.spendableStars, _this.spendableStars) || other.spendableStars == _this.spendableStars)&&const DeepCollectionEquality().equals(other.stickers, _this.stickers)&&const DeepCollectionEquality().equals(other.wardrobe, _this.wardrobe)&&(identical(other.equippedHat, _this.equippedHat) || other.equippedHat == _this.equippedHat)&&(identical(other.lastDailyGift, _this.lastDailyGift) || other.lastDailyGift == _this.lastDailyGift));
}


@override
int get hashCode {
  final _this = this as RewardState;
  return Object.hash(runtimeType,_this.profileId,_this.totalStars,_this.spendableStars,const DeepCollectionEquality().hash(_this.stickers),const DeepCollectionEquality().hash(_this.wardrobe),_this.equippedHat,_this.lastDailyGift);
}

@override
String toString() {
  final _this = this as RewardState;
  return 'RewardState(profileId: ${_this.profileId}, totalStars: ${_this.totalStars}, spendableStars: ${_this.spendableStars}, stickers: ${_this.stickers}, wardrobe: ${_this.wardrobe}, equippedHat: ${_this.equippedHat}, lastDailyGift: ${_this.lastDailyGift})';
}


}

/// @nodoc
abstract mixin class $RewardStateCopyWith<$Res>  {
  factory $RewardStateCopyWith(RewardState value, $Res Function(RewardState) _then) = _$RewardStateCopyWithImpl;
@useResult
$Res call({
 String profileId, int totalStars, int spendableStars, Set<String> stickers, Set<String> wardrobe, String? equippedHat, DateTime? lastDailyGift
});




}
/// @nodoc
class _$RewardStateCopyWithImpl<$Res>
    implements $RewardStateCopyWith<$Res> {
  _$RewardStateCopyWithImpl(this._self, this._then);

  final RewardState _self;
  final $Res Function(RewardState) _then;

/// Create a copy of RewardState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = null,Object? totalStars = null,Object? spendableStars = null,Object? stickers = null,Object? wardrobe = null,Object? equippedHat = freezed,Object? lastDailyGift = freezed,}) {
  return _then(RewardState(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,totalStars: null == totalStars ? _self.totalStars : totalStars // ignore: cast_nullable_to_non_nullable
as int,spendableStars: null == spendableStars ? _self.spendableStars : spendableStars // ignore: cast_nullable_to_non_nullable
as int,stickers: null == stickers ? _self.stickers : stickers // ignore: cast_nullable_to_non_nullable
as Set<String>,wardrobe: null == wardrobe ? _self.wardrobe : wardrobe // ignore: cast_nullable_to_non_nullable
as Set<String>,equippedHat: freezed == equippedHat ? _self.equippedHat : equippedHat // ignore: cast_nullable_to_non_nullable
as String?,lastDailyGift: freezed == lastDailyGift ? _self.lastDailyGift : lastDailyGift // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [RewardState].
extension RewardStatePatterns on RewardState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RewardState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RewardState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RewardState value)  $default,){
final _that = this;
switch (_that) {
case _RewardState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RewardState value)?  $default,){
final _that = this;
switch (_that) {
case _RewardState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String profileId,  int totalStars,  int spendableStars,  Set<String> stickers,  Set<String> wardrobe,  String? equippedHat,  DateTime? lastDailyGift)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RewardState() when $default != null:
return $default(_that.profileId,_that.totalStars,_that.spendableStars,_that.stickers,_that.wardrobe,_that.equippedHat,_that.lastDailyGift);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String profileId,  int totalStars,  int spendableStars,  Set<String> stickers,  Set<String> wardrobe,  String? equippedHat,  DateTime? lastDailyGift)  $default,) {final _that = this;
switch (_that) {
case _RewardState():
return $default(_that.profileId,_that.totalStars,_that.spendableStars,_that.stickers,_that.wardrobe,_that.equippedHat,_that.lastDailyGift);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String profileId,  int totalStars,  int spendableStars,  Set<String> stickers,  Set<String> wardrobe,  String? equippedHat,  DateTime? lastDailyGift)?  $default,) {final _that = this;
switch (_that) {
case _RewardState() when $default != null:
return $default(_that.profileId,_that.totalStars,_that.spendableStars,_that.stickers,_that.wardrobe,_that.equippedHat,_that.lastDailyGift);case _:
  return null;

}
}

}

/// @nodoc


class _RewardState implements RewardState {
  const _RewardState({required this.profileId, required this.totalStars, required this.spendableStars,  Set<String> stickers = const {},  Set<String> wardrobe = const {}, this.equippedHat, this.lastDailyGift}): _stickers = stickers,_wardrobe = wardrobe;
  

@override final  String profileId;
@override final  int totalStars;
@override final  int spendableStars;
 final  Set<String> _stickers;
@override@JsonKey() Set<String> get stickers {
  if (_stickers is EqualUnmodifiableSetView) return _stickers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_stickers);
}

 final  Set<String> _wardrobe;
@override@JsonKey() Set<String> get wardrobe {
  if (_wardrobe is EqualUnmodifiableSetView) return _wardrobe;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_wardrobe);
}

@override final  String? equippedHat;
@override final  DateTime? lastDailyGift;

/// Create a copy of RewardState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RewardStateCopyWith<_RewardState> get copyWith => __$RewardStateCopyWithImpl<_RewardState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RewardState&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.totalStars, totalStars) || other.totalStars == totalStars)&&(identical(other.spendableStars, spendableStars) || other.spendableStars == spendableStars)&&const DeepCollectionEquality().equals(other.stickers, _stickers)&&const DeepCollectionEquality().equals(other.wardrobe, _wardrobe)&&(identical(other.equippedHat, equippedHat) || other.equippedHat == equippedHat)&&(identical(other.lastDailyGift, lastDailyGift) || other.lastDailyGift == lastDailyGift));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profileId,totalStars,spendableStars,const DeepCollectionEquality().hash(_stickers),const DeepCollectionEquality().hash(_wardrobe),equippedHat,lastDailyGift);
}

@override
String toString() {
    return 'RewardState(profileId: $profileId, totalStars: $totalStars, spendableStars: $spendableStars, stickers: $stickers, wardrobe: $wardrobe, equippedHat: $equippedHat, lastDailyGift: $lastDailyGift)';
}


}

/// @nodoc
abstract mixin class _$RewardStateCopyWith<$Res> implements $RewardStateCopyWith<$Res> {
  factory _$RewardStateCopyWith(_RewardState value, $Res Function(_RewardState) _then) = __$RewardStateCopyWithImpl;
@override @useResult
$Res call({
 String profileId, int totalStars, int spendableStars, Set<String> stickers, Set<String> wardrobe, String? equippedHat, DateTime? lastDailyGift
});




}
/// @nodoc
class __$RewardStateCopyWithImpl<$Res>
    implements _$RewardStateCopyWith<$Res> {
  __$RewardStateCopyWithImpl(this._self, this._then);

  final _RewardState _self;
  final $Res Function(_RewardState) _then;

/// Create a copy of RewardState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = null,Object? totalStars = null,Object? spendableStars = null,Object? stickers = null,Object? wardrobe = null,Object? equippedHat = freezed,Object? lastDailyGift = freezed,}) {
  return _then(_RewardState(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,totalStars: null == totalStars ? _self.totalStars : totalStars // ignore: cast_nullable_to_non_nullable
as int,spendableStars: null == spendableStars ? _self.spendableStars : spendableStars // ignore: cast_nullable_to_non_nullable
as int,stickers: null == stickers ? _self._stickers : stickers // ignore: cast_nullable_to_non_nullable
as Set<String>,wardrobe: null == wardrobe ? _self._wardrobe : wardrobe // ignore: cast_nullable_to_non_nullable
as Set<String>,equippedHat: freezed == equippedHat ? _self.equippedHat : equippedHat // ignore: cast_nullable_to_non_nullable
as String?,lastDailyGift: freezed == lastDailyGift ? _self.lastDailyGift : lastDailyGift // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$Artwork {

 String get id; String get profileId; String get kind; String get dataJson; Uint8List get thumbPng; DateTime get createdAt; DateTime get updatedAt; String? get pageId;
/// Create a copy of Artwork
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ArtworkCopyWith<Artwork> get copyWith => _$ArtworkCopyWithImpl<Artwork>(this as Artwork, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Artwork;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Artwork&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.dataJson, _this.dataJson) || other.dataJson == _this.dataJson)&&const DeepCollectionEquality().equals(other.thumbPng, _this.thumbPng)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.pageId, _this.pageId) || other.pageId == _this.pageId));
}


@override
int get hashCode {
  final _this = this as Artwork;
  return Object.hash(runtimeType,_this.id,_this.profileId,_this.kind,_this.dataJson,const DeepCollectionEquality().hash(_this.thumbPng),_this.createdAt,_this.updatedAt,_this.pageId);
}

@override
String toString() {
  final _this = this as Artwork;
  return 'Artwork(id: ${_this.id}, profileId: ${_this.profileId}, kind: ${_this.kind}, dataJson: ${_this.dataJson}, thumbPng: ${_this.thumbPng}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, pageId: ${_this.pageId})';
}


}

/// @nodoc
abstract mixin class $ArtworkCopyWith<$Res>  {
  factory $ArtworkCopyWith(Artwork value, $Res Function(Artwork) _then) = _$ArtworkCopyWithImpl;
@useResult
$Res call({
 String id, String profileId, String kind, String dataJson, Uint8List thumbPng, DateTime createdAt, DateTime updatedAt, String? pageId
});




}
/// @nodoc
class _$ArtworkCopyWithImpl<$Res>
    implements $ArtworkCopyWith<$Res> {
  _$ArtworkCopyWithImpl(this._self, this._then);

  final Artwork _self;
  final $Res Function(Artwork) _then;

/// Create a copy of Artwork
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? kind = null,Object? dataJson = null,Object? thumbPng = null,Object? createdAt = null,Object? updatedAt = null,Object? pageId = freezed,}) {
  return _then(Artwork(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,dataJson: null == dataJson ? _self.dataJson : dataJson // ignore: cast_nullable_to_non_nullable
as String,thumbPng: null == thumbPng ? _self.thumbPng : thumbPng // ignore: cast_nullable_to_non_nullable
as Uint8List,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pageId: freezed == pageId ? _self.pageId : pageId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Artwork].
extension ArtworkPatterns on Artwork {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Artwork value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Artwork() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Artwork value)  $default,){
final _that = this;
switch (_that) {
case _Artwork():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Artwork value)?  $default,){
final _that = this;
switch (_that) {
case _Artwork() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String profileId,  String kind,  String dataJson,  Uint8List thumbPng,  DateTime createdAt,  DateTime updatedAt,  String? pageId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Artwork() when $default != null:
return $default(_that.id,_that.profileId,_that.kind,_that.dataJson,_that.thumbPng,_that.createdAt,_that.updatedAt,_that.pageId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String profileId,  String kind,  String dataJson,  Uint8List thumbPng,  DateTime createdAt,  DateTime updatedAt,  String? pageId)  $default,) {final _that = this;
switch (_that) {
case _Artwork():
return $default(_that.id,_that.profileId,_that.kind,_that.dataJson,_that.thumbPng,_that.createdAt,_that.updatedAt,_that.pageId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String profileId,  String kind,  String dataJson,  Uint8List thumbPng,  DateTime createdAt,  DateTime updatedAt,  String? pageId)?  $default,) {final _that = this;
switch (_that) {
case _Artwork() when $default != null:
return $default(_that.id,_that.profileId,_that.kind,_that.dataJson,_that.thumbPng,_that.createdAt,_that.updatedAt,_that.pageId);case _:
  return null;

}
}

}

/// @nodoc


class _Artwork implements Artwork {
  const _Artwork({required this.id, required this.profileId, required this.kind, required this.dataJson, required this.thumbPng, required this.createdAt, required this.updatedAt, this.pageId});
  

@override final  String id;
@override final  String profileId;
@override final  String kind;
@override final  String dataJson;
@override final  Uint8List thumbPng;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? pageId;

/// Create a copy of Artwork
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ArtworkCopyWith<_Artwork> get copyWith => __$ArtworkCopyWithImpl<_Artwork>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Artwork&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.dataJson, dataJson) || other.dataJson == dataJson)&&const DeepCollectionEquality().equals(other.thumbPng, thumbPng)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pageId, pageId) || other.pageId == pageId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,profileId,kind,dataJson,const DeepCollectionEquality().hash(thumbPng),createdAt,updatedAt,pageId);
}

@override
String toString() {
    return 'Artwork(id: $id, profileId: $profileId, kind: $kind, dataJson: $dataJson, thumbPng: $thumbPng, createdAt: $createdAt, updatedAt: $updatedAt, pageId: $pageId)';
}


}

/// @nodoc
abstract mixin class _$ArtworkCopyWith<$Res> implements $ArtworkCopyWith<$Res> {
  factory _$ArtworkCopyWith(_Artwork value, $Res Function(_Artwork) _then) = __$ArtworkCopyWithImpl;
@override @useResult
$Res call({
 String id, String profileId, String kind, String dataJson, Uint8List thumbPng, DateTime createdAt, DateTime updatedAt, String? pageId
});




}
/// @nodoc
class __$ArtworkCopyWithImpl<$Res>
    implements _$ArtworkCopyWith<$Res> {
  __$ArtworkCopyWithImpl(this._self, this._then);

  final _Artwork _self;
  final $Res Function(_Artwork) _then;

/// Create a copy of Artwork
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? kind = null,Object? dataJson = null,Object? thumbPng = null,Object? createdAt = null,Object? updatedAt = null,Object? pageId = freezed,}) {
  return _then(_Artwork(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,dataJson: null == dataJson ? _self.dataJson : dataJson // ignore: cast_nullable_to_non_nullable
as String,thumbPng: null == thumbPng ? _self.thumbPng : thumbPng // ignore: cast_nullable_to_non_nullable
as Uint8List,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,pageId: freezed == pageId ? _self.pageId : pageId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
