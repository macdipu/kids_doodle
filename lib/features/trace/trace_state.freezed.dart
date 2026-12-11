// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trace_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TraceViewState {

 bool get ready; TraceStatus get status; int get activeStroke; TraceCue get cue; int get cueSeq; bool get hintActive; int get stars; int get accuracy; int get letterIndex; int get letterCount; BrushType get ink; bool get inkPickerOpen; bool get memoryIntro; bool get memoryHint;
/// Create a copy of TraceViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TraceViewStateCopyWith<TraceViewState> get copyWith => _$TraceViewStateCopyWithImpl<TraceViewState>(this as TraceViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TraceViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TraceViewState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.activeStroke, _this.activeStroke) || other.activeStroke == _this.activeStroke)&&(identical(other.cue, _this.cue) || other.cue == _this.cue)&&(identical(other.cueSeq, _this.cueSeq) || other.cueSeq == _this.cueSeq)&&(identical(other.hintActive, _this.hintActive) || other.hintActive == _this.hintActive)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.accuracy, _this.accuracy) || other.accuracy == _this.accuracy)&&(identical(other.letterIndex, _this.letterIndex) || other.letterIndex == _this.letterIndex)&&(identical(other.letterCount, _this.letterCount) || other.letterCount == _this.letterCount)&&(identical(other.ink, _this.ink) || other.ink == _this.ink)&&(identical(other.inkPickerOpen, _this.inkPickerOpen) || other.inkPickerOpen == _this.inkPickerOpen)&&(identical(other.memoryIntro, _this.memoryIntro) || other.memoryIntro == _this.memoryIntro)&&(identical(other.memoryHint, _this.memoryHint) || other.memoryHint == _this.memoryHint));
}


@override
int get hashCode {
  final _this = this as TraceViewState;
  return Object.hash(runtimeType,_this.ready,_this.status,_this.activeStroke,_this.cue,_this.cueSeq,_this.hintActive,_this.stars,_this.accuracy,_this.letterIndex,_this.letterCount,_this.ink,_this.inkPickerOpen,_this.memoryIntro,_this.memoryHint);
}

@override
String toString() {
  final _this = this as TraceViewState;
  return 'TraceViewState(ready: ${_this.ready}, status: ${_this.status}, activeStroke: ${_this.activeStroke}, cue: ${_this.cue}, cueSeq: ${_this.cueSeq}, hintActive: ${_this.hintActive}, stars: ${_this.stars}, accuracy: ${_this.accuracy}, letterIndex: ${_this.letterIndex}, letterCount: ${_this.letterCount}, ink: ${_this.ink}, inkPickerOpen: ${_this.inkPickerOpen}, memoryIntro: ${_this.memoryIntro}, memoryHint: ${_this.memoryHint})';
}


}

/// @nodoc
abstract mixin class $TraceViewStateCopyWith<$Res>  {
  factory $TraceViewStateCopyWith(TraceViewState value, $Res Function(TraceViewState) _then) = _$TraceViewStateCopyWithImpl;
@useResult
$Res call({
 bool ready, TraceStatus status, int activeStroke, TraceCue cue, int cueSeq, bool hintActive, int stars, int accuracy, int letterIndex, int letterCount, BrushType ink, bool inkPickerOpen, bool memoryIntro, bool memoryHint
});




}
/// @nodoc
class _$TraceViewStateCopyWithImpl<$Res>
    implements $TraceViewStateCopyWith<$Res> {
  _$TraceViewStateCopyWithImpl(this._self, this._then);

  final TraceViewState _self;
  final $Res Function(TraceViewState) _then;

/// Create a copy of TraceViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? status = null,Object? activeStroke = null,Object? cue = null,Object? cueSeq = null,Object? hintActive = null,Object? stars = null,Object? accuracy = null,Object? letterIndex = null,Object? letterCount = null,Object? ink = null,Object? inkPickerOpen = null,Object? memoryIntro = null,Object? memoryHint = null,}) {
  return _then(TraceViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TraceStatus,activeStroke: null == activeStroke ? _self.activeStroke : activeStroke // ignore: cast_nullable_to_non_nullable
as int,cue: null == cue ? _self.cue : cue // ignore: cast_nullable_to_non_nullable
as TraceCue,cueSeq: null == cueSeq ? _self.cueSeq : cueSeq // ignore: cast_nullable_to_non_nullable
as int,hintActive: null == hintActive ? _self.hintActive : hintActive // ignore: cast_nullable_to_non_nullable
as bool,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as int,letterIndex: null == letterIndex ? _self.letterIndex : letterIndex // ignore: cast_nullable_to_non_nullable
as int,letterCount: null == letterCount ? _self.letterCount : letterCount // ignore: cast_nullable_to_non_nullable
as int,ink: null == ink ? _self.ink : ink // ignore: cast_nullable_to_non_nullable
as BrushType,inkPickerOpen: null == inkPickerOpen ? _self.inkPickerOpen : inkPickerOpen // ignore: cast_nullable_to_non_nullable
as bool,memoryIntro: null == memoryIntro ? _self.memoryIntro : memoryIntro // ignore: cast_nullable_to_non_nullable
as bool,memoryHint: null == memoryHint ? _self.memoryHint : memoryHint // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TraceViewState].
extension TraceViewStatePatterns on TraceViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TraceViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TraceViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TraceViewState value)  $default,){
final _that = this;
switch (_that) {
case _TraceViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TraceViewState value)?  $default,){
final _that = this;
switch (_that) {
case _TraceViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  TraceStatus status,  int activeStroke,  TraceCue cue,  int cueSeq,  bool hintActive,  int stars,  int accuracy,  int letterIndex,  int letterCount,  BrushType ink,  bool inkPickerOpen,  bool memoryIntro,  bool memoryHint)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TraceViewState() when $default != null:
return $default(_that.ready,_that.status,_that.activeStroke,_that.cue,_that.cueSeq,_that.hintActive,_that.stars,_that.accuracy,_that.letterIndex,_that.letterCount,_that.ink,_that.inkPickerOpen,_that.memoryIntro,_that.memoryHint);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  TraceStatus status,  int activeStroke,  TraceCue cue,  int cueSeq,  bool hintActive,  int stars,  int accuracy,  int letterIndex,  int letterCount,  BrushType ink,  bool inkPickerOpen,  bool memoryIntro,  bool memoryHint)  $default,) {final _that = this;
switch (_that) {
case _TraceViewState():
return $default(_that.ready,_that.status,_that.activeStroke,_that.cue,_that.cueSeq,_that.hintActive,_that.stars,_that.accuracy,_that.letterIndex,_that.letterCount,_that.ink,_that.inkPickerOpen,_that.memoryIntro,_that.memoryHint);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  TraceStatus status,  int activeStroke,  TraceCue cue,  int cueSeq,  bool hintActive,  int stars,  int accuracy,  int letterIndex,  int letterCount,  BrushType ink,  bool inkPickerOpen,  bool memoryIntro,  bool memoryHint)?  $default,) {final _that = this;
switch (_that) {
case _TraceViewState() when $default != null:
return $default(_that.ready,_that.status,_that.activeStroke,_that.cue,_that.cueSeq,_that.hintActive,_that.stars,_that.accuracy,_that.letterIndex,_that.letterCount,_that.ink,_that.inkPickerOpen,_that.memoryIntro,_that.memoryHint);case _:
  return null;

}
}

}

/// @nodoc


class _TraceViewState implements TraceViewState {
  const _TraceViewState({this.ready = false, this.status = TraceStatus.idle, this.activeStroke = 0, this.cue = TraceCue.none, this.cueSeq = 0, this.hintActive = false, this.stars = 0, this.accuracy = 0, this.letterIndex = 0, this.letterCount = 1, this.ink = BrushType.crayon, this.inkPickerOpen = false, this.memoryIntro = false, this.memoryHint = false});
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  TraceStatus status;
@override@JsonKey() final  int activeStroke;
@override@JsonKey() final  TraceCue cue;
@override@JsonKey() final  int cueSeq;
@override@JsonKey() final  bool hintActive;
@override@JsonKey() final  int stars;
@override@JsonKey() final  int accuracy;
@override@JsonKey() final  int letterIndex;
@override@JsonKey() final  int letterCount;
@override@JsonKey() final  BrushType ink;
@override@JsonKey() final  bool inkPickerOpen;
@override@JsonKey() final  bool memoryIntro;
@override@JsonKey() final  bool memoryHint;

/// Create a copy of TraceViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TraceViewStateCopyWith<_TraceViewState> get copyWith => __$TraceViewStateCopyWithImpl<_TraceViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TraceViewState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.status, status) || other.status == status)&&(identical(other.activeStroke, activeStroke) || other.activeStroke == activeStroke)&&(identical(other.cue, cue) || other.cue == cue)&&(identical(other.cueSeq, cueSeq) || other.cueSeq == cueSeq)&&(identical(other.hintActive, hintActive) || other.hintActive == hintActive)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.accuracy, accuracy) || other.accuracy == accuracy)&&(identical(other.letterIndex, letterIndex) || other.letterIndex == letterIndex)&&(identical(other.letterCount, letterCount) || other.letterCount == letterCount)&&(identical(other.ink, ink) || other.ink == ink)&&(identical(other.inkPickerOpen, inkPickerOpen) || other.inkPickerOpen == inkPickerOpen)&&(identical(other.memoryIntro, memoryIntro) || other.memoryIntro == memoryIntro)&&(identical(other.memoryHint, memoryHint) || other.memoryHint == memoryHint));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,status,activeStroke,cue,cueSeq,hintActive,stars,accuracy,letterIndex,letterCount,ink,inkPickerOpen,memoryIntro,memoryHint);
}

@override
String toString() {
    return 'TraceViewState(ready: $ready, status: $status, activeStroke: $activeStroke, cue: $cue, cueSeq: $cueSeq, hintActive: $hintActive, stars: $stars, accuracy: $accuracy, letterIndex: $letterIndex, letterCount: $letterCount, ink: $ink, inkPickerOpen: $inkPickerOpen, memoryIntro: $memoryIntro, memoryHint: $memoryHint)';
}


}

/// @nodoc
abstract mixin class _$TraceViewStateCopyWith<$Res> implements $TraceViewStateCopyWith<$Res> {
  factory _$TraceViewStateCopyWith(_TraceViewState value, $Res Function(_TraceViewState) _then) = __$TraceViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, TraceStatus status, int activeStroke, TraceCue cue, int cueSeq, bool hintActive, int stars, int accuracy, int letterIndex, int letterCount, BrushType ink, bool inkPickerOpen, bool memoryIntro, bool memoryHint
});




}
/// @nodoc
class __$TraceViewStateCopyWithImpl<$Res>
    implements _$TraceViewStateCopyWith<$Res> {
  __$TraceViewStateCopyWithImpl(this._self, this._then);

  final _TraceViewState _self;
  final $Res Function(_TraceViewState) _then;

/// Create a copy of TraceViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? status = null,Object? activeStroke = null,Object? cue = null,Object? cueSeq = null,Object? hintActive = null,Object? stars = null,Object? accuracy = null,Object? letterIndex = null,Object? letterCount = null,Object? ink = null,Object? inkPickerOpen = null,Object? memoryIntro = null,Object? memoryHint = null,}) {
  return _then(_TraceViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TraceStatus,activeStroke: null == activeStroke ? _self.activeStroke : activeStroke // ignore: cast_nullable_to_non_nullable
as int,cue: null == cue ? _self.cue : cue // ignore: cast_nullable_to_non_nullable
as TraceCue,cueSeq: null == cueSeq ? _self.cueSeq : cueSeq // ignore: cast_nullable_to_non_nullable
as int,hintActive: null == hintActive ? _self.hintActive : hintActive // ignore: cast_nullable_to_non_nullable
as bool,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,accuracy: null == accuracy ? _self.accuracy : accuracy // ignore: cast_nullable_to_non_nullable
as int,letterIndex: null == letterIndex ? _self.letterIndex : letterIndex // ignore: cast_nullable_to_non_nullable
as int,letterCount: null == letterCount ? _self.letterCount : letterCount // ignore: cast_nullable_to_non_nullable
as int,ink: null == ink ? _self.ink : ink // ignore: cast_nullable_to_non_nullable
as BrushType,inkPickerOpen: null == inkPickerOpen ? _self.inkPickerOpen : inkPickerOpen // ignore: cast_nullable_to_non_nullable
as bool,memoryIntro: null == memoryIntro ? _self.memoryIntro : memoryIntro // ignore: cast_nullable_to_non_nullable
as bool,memoryHint: null == memoryHint ? _self.memoryHint : memoryHint // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
