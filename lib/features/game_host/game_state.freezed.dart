// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'game_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GameViewState {

 bool get ready; int get round; int get rounds; bool get done; int get stars;
/// Create a copy of GameViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GameViewStateCopyWith<GameViewState> get copyWith => _$GameViewStateCopyWithImpl<GameViewState>(this as GameViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as GameViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GameViewState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.rounds, _this.rounds) || other.rounds == _this.rounds)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.stars, _this.stars) || other.stars == _this.stars));
}


@override
int get hashCode {
  final _this = this as GameViewState;
  return Object.hash(runtimeType,_this.ready,_this.round,_this.rounds,_this.done,_this.stars);
}

@override
String toString() {
  final _this = this as GameViewState;
  return 'GameViewState(ready: ${_this.ready}, round: ${_this.round}, rounds: ${_this.rounds}, done: ${_this.done}, stars: ${_this.stars})';
}


}

/// @nodoc
abstract mixin class $GameViewStateCopyWith<$Res>  {
  factory $GameViewStateCopyWith(GameViewState value, $Res Function(GameViewState) _then) = _$GameViewStateCopyWithImpl;
@useResult
$Res call({
 bool ready, int round, int rounds, bool done, int stars
});




}
/// @nodoc
class _$GameViewStateCopyWithImpl<$Res>
    implements $GameViewStateCopyWith<$Res> {
  _$GameViewStateCopyWithImpl(this._self, this._then);

  final GameViewState _self;
  final $Res Function(GameViewState) _then;

/// Create a copy of GameViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? round = null,Object? rounds = null,Object? done = null,Object? stars = null,}) {
  return _then(GameViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GameViewState].
extension GameViewStatePatterns on GameViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GameViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GameViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GameViewState value)  $default,){
final _that = this;
switch (_that) {
case _GameViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GameViewState value)?  $default,){
final _that = this;
switch (_that) {
case _GameViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  int round,  int rounds,  bool done,  int stars)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GameViewState() when $default != null:
return $default(_that.ready,_that.round,_that.rounds,_that.done,_that.stars);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  int round,  int rounds,  bool done,  int stars)  $default,) {final _that = this;
switch (_that) {
case _GameViewState():
return $default(_that.ready,_that.round,_that.rounds,_that.done,_that.stars);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  int round,  int rounds,  bool done,  int stars)?  $default,) {final _that = this;
switch (_that) {
case _GameViewState() when $default != null:
return $default(_that.ready,_that.round,_that.rounds,_that.done,_that.stars);case _:
  return null;

}
}

}

/// @nodoc


class _GameViewState implements GameViewState {
  const _GameViewState({this.ready = false, this.round = 0, this.rounds = 3, this.done = false, this.stars = 0});
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  int round;
@override@JsonKey() final  int rounds;
@override@JsonKey() final  bool done;
@override@JsonKey() final  int stars;

/// Create a copy of GameViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GameViewStateCopyWith<_GameViewState> get copyWith => __$GameViewStateCopyWithImpl<_GameViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GameViewState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.round, round) || other.round == round)&&(identical(other.rounds, rounds) || other.rounds == rounds)&&(identical(other.done, done) || other.done == done)&&(identical(other.stars, stars) || other.stars == stars));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,round,rounds,done,stars);
}

@override
String toString() {
    return 'GameViewState(ready: $ready, round: $round, rounds: $rounds, done: $done, stars: $stars)';
}


}

/// @nodoc
abstract mixin class _$GameViewStateCopyWith<$Res> implements $GameViewStateCopyWith<$Res> {
  factory _$GameViewStateCopyWith(_GameViewState value, $Res Function(_GameViewState) _then) = __$GameViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, int round, int rounds, bool done, int stars
});




}
/// @nodoc
class __$GameViewStateCopyWithImpl<$Res>
    implements _$GameViewStateCopyWith<$Res> {
  __$GameViewStateCopyWithImpl(this._self, this._then);

  final _GameViewState _self;
  final $Res Function(_GameViewState) _then;

/// Create a copy of GameViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? round = null,Object? rounds = null,Object? done = null,Object? stars = null,}) {
  return _then(_GameViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as int,rounds: null == rounds ? _self.rounds : rounds // ignore: cast_nullable_to_non_nullable
as int,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as bool,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
