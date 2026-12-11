// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'drawing_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DrawingViewState {

 bool get ready; BrushType get brush; int get color; int get sizeIndex; String get shape; bool get mirror; String get background; bool get canUndo; bool get canRedo; bool get isEmpty; bool get replaying;/// Canvas width / height of the drawing (ADR-066).
 double get aspect;
/// Create a copy of DrawingViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DrawingViewStateCopyWith<DrawingViewState> get copyWith => _$DrawingViewStateCopyWithImpl<DrawingViewState>(this as DrawingViewState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DrawingViewState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DrawingViewState&&(identical(other.ready, _this.ready) || other.ready == _this.ready)&&(identical(other.brush, _this.brush) || other.brush == _this.brush)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.sizeIndex, _this.sizeIndex) || other.sizeIndex == _this.sizeIndex)&&(identical(other.shape, _this.shape) || other.shape == _this.shape)&&(identical(other.mirror, _this.mirror) || other.mirror == _this.mirror)&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.canUndo, _this.canUndo) || other.canUndo == _this.canUndo)&&(identical(other.canRedo, _this.canRedo) || other.canRedo == _this.canRedo)&&(identical(other.isEmpty, _this.isEmpty) || other.isEmpty == _this.isEmpty)&&(identical(other.replaying, _this.replaying) || other.replaying == _this.replaying)&&(identical(other.aspect, _this.aspect) || other.aspect == _this.aspect));
}


@override
int get hashCode {
  final _this = this as DrawingViewState;
  return Object.hash(runtimeType,_this.ready,_this.brush,_this.color,_this.sizeIndex,_this.shape,_this.mirror,_this.background,_this.canUndo,_this.canRedo,_this.isEmpty,_this.replaying,_this.aspect);
}

@override
String toString() {
  final _this = this as DrawingViewState;
  return 'DrawingViewState(ready: ${_this.ready}, brush: ${_this.brush}, color: ${_this.color}, sizeIndex: ${_this.sizeIndex}, shape: ${_this.shape}, mirror: ${_this.mirror}, background: ${_this.background}, canUndo: ${_this.canUndo}, canRedo: ${_this.canRedo}, isEmpty: ${_this.isEmpty}, replaying: ${_this.replaying}, aspect: ${_this.aspect})';
}


}

/// @nodoc
abstract mixin class $DrawingViewStateCopyWith<$Res>  {
  factory $DrawingViewStateCopyWith(DrawingViewState value, $Res Function(DrawingViewState) _then) = _$DrawingViewStateCopyWithImpl;
@useResult
$Res call({
 bool ready, BrushType brush, int color, int sizeIndex, String shape, bool mirror, String background, bool canUndo, bool canRedo, bool isEmpty, bool replaying, double aspect
});




}
/// @nodoc
class _$DrawingViewStateCopyWithImpl<$Res>
    implements $DrawingViewStateCopyWith<$Res> {
  _$DrawingViewStateCopyWithImpl(this._self, this._then);

  final DrawingViewState _self;
  final $Res Function(DrawingViewState) _then;

/// Create a copy of DrawingViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ready = null,Object? brush = null,Object? color = null,Object? sizeIndex = null,Object? shape = null,Object? mirror = null,Object? background = null,Object? canUndo = null,Object? canRedo = null,Object? isEmpty = null,Object? replaying = null,Object? aspect = null,}) {
  return _then(DrawingViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,brush: null == brush ? _self.brush : brush // ignore: cast_nullable_to_non_nullable
as BrushType,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,sizeIndex: null == sizeIndex ? _self.sizeIndex : sizeIndex // ignore: cast_nullable_to_non_nullable
as int,shape: null == shape ? _self.shape : shape // ignore: cast_nullable_to_non_nullable
as String,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,canRedo: null == canRedo ? _self.canRedo : canRedo // ignore: cast_nullable_to_non_nullable
as bool,isEmpty: null == isEmpty ? _self.isEmpty : isEmpty // ignore: cast_nullable_to_non_nullable
as bool,replaying: null == replaying ? _self.replaying : replaying // ignore: cast_nullable_to_non_nullable
as bool,aspect: null == aspect ? _self.aspect : aspect // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [DrawingViewState].
extension DrawingViewStatePatterns on DrawingViewState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DrawingViewState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DrawingViewState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DrawingViewState value)  $default,){
final _that = this;
switch (_that) {
case _DrawingViewState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DrawingViewState value)?  $default,){
final _that = this;
switch (_that) {
case _DrawingViewState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool ready,  BrushType brush,  int color,  int sizeIndex,  String shape,  bool mirror,  String background,  bool canUndo,  bool canRedo,  bool isEmpty,  bool replaying,  double aspect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DrawingViewState() when $default != null:
return $default(_that.ready,_that.brush,_that.color,_that.sizeIndex,_that.shape,_that.mirror,_that.background,_that.canUndo,_that.canRedo,_that.isEmpty,_that.replaying,_that.aspect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool ready,  BrushType brush,  int color,  int sizeIndex,  String shape,  bool mirror,  String background,  bool canUndo,  bool canRedo,  bool isEmpty,  bool replaying,  double aspect)  $default,) {final _that = this;
switch (_that) {
case _DrawingViewState():
return $default(_that.ready,_that.brush,_that.color,_that.sizeIndex,_that.shape,_that.mirror,_that.background,_that.canUndo,_that.canRedo,_that.isEmpty,_that.replaying,_that.aspect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool ready,  BrushType brush,  int color,  int sizeIndex,  String shape,  bool mirror,  String background,  bool canUndo,  bool canRedo,  bool isEmpty,  bool replaying,  double aspect)?  $default,) {final _that = this;
switch (_that) {
case _DrawingViewState() when $default != null:
return $default(_that.ready,_that.brush,_that.color,_that.sizeIndex,_that.shape,_that.mirror,_that.background,_that.canUndo,_that.canRedo,_that.isEmpty,_that.replaying,_that.aspect);case _:
  return null;

}
}

}

/// @nodoc


class _DrawingViewState implements DrawingViewState {
  const _DrawingViewState({this.ready = false, this.brush = BrushType.crayon, this.color = 0xFFE53935, this.sizeIndex = 1, this.shape = 'star', this.mirror = false, this.background = 'white', this.canUndo = false, this.canRedo = false, this.isEmpty = false, this.replaying = false, this.aspect = 1.0});
  

@override@JsonKey() final  bool ready;
@override@JsonKey() final  BrushType brush;
@override@JsonKey() final  int color;
@override@JsonKey() final  int sizeIndex;
@override@JsonKey() final  String shape;
@override@JsonKey() final  bool mirror;
@override@JsonKey() final  String background;
@override@JsonKey() final  bool canUndo;
@override@JsonKey() final  bool canRedo;
@override@JsonKey() final  bool isEmpty;
@override@JsonKey() final  bool replaying;
/// Canvas width / height of the drawing (ADR-066).
@override@JsonKey() final  double aspect;

/// Create a copy of DrawingViewState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DrawingViewStateCopyWith<_DrawingViewState> get copyWith => __$DrawingViewStateCopyWithImpl<_DrawingViewState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DrawingViewState&&(identical(other.ready, ready) || other.ready == ready)&&(identical(other.brush, brush) || other.brush == brush)&&(identical(other.color, color) || other.color == color)&&(identical(other.sizeIndex, sizeIndex) || other.sizeIndex == sizeIndex)&&(identical(other.shape, shape) || other.shape == shape)&&(identical(other.mirror, mirror) || other.mirror == mirror)&&(identical(other.background, background) || other.background == background)&&(identical(other.canUndo, canUndo) || other.canUndo == canUndo)&&(identical(other.canRedo, canRedo) || other.canRedo == canRedo)&&(identical(other.isEmpty, isEmpty) || other.isEmpty == isEmpty)&&(identical(other.replaying, replaying) || other.replaying == replaying)&&(identical(other.aspect, aspect) || other.aspect == aspect));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ready,brush,color,sizeIndex,shape,mirror,background,canUndo,canRedo,isEmpty,replaying,aspect);
}

@override
String toString() {
    return 'DrawingViewState(ready: $ready, brush: $brush, color: $color, sizeIndex: $sizeIndex, shape: $shape, mirror: $mirror, background: $background, canUndo: $canUndo, canRedo: $canRedo, isEmpty: $isEmpty, replaying: $replaying, aspect: $aspect)';
}


}

/// @nodoc
abstract mixin class _$DrawingViewStateCopyWith<$Res> implements $DrawingViewStateCopyWith<$Res> {
  factory _$DrawingViewStateCopyWith(_DrawingViewState value, $Res Function(_DrawingViewState) _then) = __$DrawingViewStateCopyWithImpl;
@override @useResult
$Res call({
 bool ready, BrushType brush, int color, int sizeIndex, String shape, bool mirror, String background, bool canUndo, bool canRedo, bool isEmpty, bool replaying, double aspect
});




}
/// @nodoc
class __$DrawingViewStateCopyWithImpl<$Res>
    implements _$DrawingViewStateCopyWith<$Res> {
  __$DrawingViewStateCopyWithImpl(this._self, this._then);

  final _DrawingViewState _self;
  final $Res Function(_DrawingViewState) _then;

/// Create a copy of DrawingViewState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ready = null,Object? brush = null,Object? color = null,Object? sizeIndex = null,Object? shape = null,Object? mirror = null,Object? background = null,Object? canUndo = null,Object? canRedo = null,Object? isEmpty = null,Object? replaying = null,Object? aspect = null,}) {
  return _then(_DrawingViewState(
ready: null == ready ? _self.ready : ready // ignore: cast_nullable_to_non_nullable
as bool,brush: null == brush ? _self.brush : brush // ignore: cast_nullable_to_non_nullable
as BrushType,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,sizeIndex: null == sizeIndex ? _self.sizeIndex : sizeIndex // ignore: cast_nullable_to_non_nullable
as int,shape: null == shape ? _self.shape : shape // ignore: cast_nullable_to_non_nullable
as String,mirror: null == mirror ? _self.mirror : mirror // ignore: cast_nullable_to_non_nullable
as bool,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as String,canUndo: null == canUndo ? _self.canUndo : canUndo // ignore: cast_nullable_to_non_nullable
as bool,canRedo: null == canRedo ? _self.canRedo : canRedo // ignore: cast_nullable_to_non_nullable
as bool,isEmpty: null == isEmpty ? _self.isEmpty : isEmpty // ignore: cast_nullable_to_non_nullable
as bool,replaying: null == replaying ? _self.replaying : replaying // ignore: cast_nullable_to_non_nullable
as bool,aspect: null == aspect ? _self.aspect : aspect // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
